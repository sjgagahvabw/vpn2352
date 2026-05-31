#!/bin/bash

# Скрипт для удаления пользователя

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Этот скрипт должен быть запущен с правами root${NC}" 
   exit 1
fi

CONFIG_FILE="/usr/local/etc/xray/config.json"

echo -e "${GREEN}Список пользователей:${NC}"
echo ""

# Показать всех пользователей
jq -r '.inbounds[0].settings.clients[] | .id' $CONFIG_FILE | nl

echo ""
read -p "Введите UUID для удаления: " UUID_TO_DELETE

# Резервная копия
cp $CONFIG_FILE ${CONFIG_FILE}.backup

# Удаление из VLESS
jq "(.inbounds[0].settings.clients) |= map(select(.id != \"$UUID_TO_DELETE\"))" $CONFIG_FILE > ${CONFIG_FILE}.tmp
mv ${CONFIG_FILE}.tmp $CONFIG_FILE

# Удаление из VMess
jq "(.inbounds[1].settings.clients) |= map(select(.id != \"$UUID_TO_DELETE\"))" $CONFIG_FILE > ${CONFIG_FILE}.tmp
mv ${CONFIG_FILE}.tmp $CONFIG_FILE

# Перезапуск Xray
systemctl restart xray

echo ""
echo -e "${GREEN}Пользователь удален!${NC}"
echo -e "${YELLOW}Резервная копия сохранена: ${CONFIG_FILE}.backup${NC}"
