#!/bin/bash

# Скрипт для обновления Xray и конфигурации

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Этот скрипт должен быть запущен с правами root${NC}" 
   exit 1
fi

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  Обновление Anti-TSPU VPN${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Резервная копия конфигурации
echo -e "${YELLOW}Создание резервной копии...${NC}"
BACKUP_DIR="/root/vpn-config/backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p $BACKUP_DIR
cp /usr/local/etc/xray/config.json $BACKUP_DIR/
cp -r /root/vpn-config $BACKUP_DIR/
echo -e "${GREEN}Резервная копия создана: $BACKUP_DIR${NC}"
echo ""

# Обновление Xray
echo -e "${YELLOW}Обновление Xray-core...${NC}"
CURRENT_VERSION=$(/usr/local/bin/xray version | head -n 1 | awk '{print $2}')
echo "Текущая версия: $CURRENT_VERSION"

bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

NEW_VERSION=$(/usr/local/bin/xray version | head -n 1 | awk '{print $2}')
echo "Новая версия: $NEW_VERSION"
echo ""

# Проверка конфигурации
echo -e "${YELLOW}Проверка конфигурации...${NC}"
if /usr/local/bin/xray -test -config /usr/local/etc/xray/config.json; then
    echo -e "${GREEN}Конфигурация корректна${NC}"
else
    echo -e "${RED}Ошибка в конфигурации! Восстановление из резервной копии...${NC}"
    cp $BACKUP_DIR/config.json /usr/local/etc/xray/
    exit 1
fi
echo ""

# Перезапуск сервиса
echo -e "${YELLOW}Перезапуск Xray...${NC}"
systemctl restart xray

if systemctl is-active --quiet xray; then
    echo -e "${GREEN}Xray успешно перезапущен${NC}"
else
    echo -e "${RED}Ошибка при перезапуске! Проверьте логи: journalctl -u xray -n 50${NC}"
    exit 1
fi
echo ""

# Обновление системы
echo -e "${YELLOW}Обновление системы...${NC}"
if [ -f /etc/debian_version ]; then
    apt-get update
    apt-get upgrade -y
elif [ -f /etc/redhat-release ]; then
    yum update -y
fi
echo ""

echo -e "${GREEN}Обновление завершено!${NC}"
echo -e "${YELLOW}Версия Xray: $NEW_VERSION${NC}"
echo -e "${YELLOW}Резервная копия: $BACKUP_DIR${NC}"
