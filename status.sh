#!/bin/bash

# Скрипт для показа статистики и информации

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Этот скрипт должен быть запущен с правами root${NC}" 
   exit 1
fi

clear
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  Anti-TSPU VPN - Статистика${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Статус сервисов
echo -e "${YELLOW}Статус сервисов:${NC}"
if systemctl is-active --quiet xray; then
    echo -e "Xray: ${GREEN}Работает${NC}"
else
    echo -e "Xray: ${RED}Остановлен${NC}"
fi

if systemctl is-active --quiet nginx; then
    echo -e "Nginx: ${GREEN}Работает${NC}"
else
    echo -e "Nginx: ${RED}Остановлен${NC}"
fi
echo ""

# Информация о системе
echo -e "${YELLOW}Система:${NC}"
echo "CPU: $(grep -c ^processor /proc/cpuinfo) ядер"
echo "RAM: $(free -h | awk '/^Mem:/ {print $3 "/" $2}')"
echo "Диск: $(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 " использовано)"}')"
echo "Uptime: $(uptime -p)"
echo ""

# Сетевая статистика
echo -e "${YELLOW}Сетевая статистика:${NC}"
RX=$(cat /sys/class/net/eth0/statistics/rx_bytes 2>/dev/null || cat /sys/class/net/ens3/statistics/rx_bytes 2>/dev/null || echo 0)
TX=$(cat /sys/class/net/eth0/statistics/tx_bytes 2>/dev/null || cat /sys/class/net/ens3/statistics/tx_bytes 2>/dev/null || echo 0)
echo "Получено: $(numfmt --to=iec-i --suffix=B $RX)"
echo "Отправлено: $(numfmt --to=iec-i --suffix=B $TX)"
echo ""

# Количество пользователей
if [ -f /usr/local/etc/xray/config.json ]; then
    USER_COUNT=$(jq '.inbounds[0].settings.clients | length' /usr/local/etc/xray/config.json)
    echo -e "${YELLOW}Пользователей: ${GREEN}$USER_COUNT${NC}"
    echo ""
fi

# Активные соединения
echo -e "${YELLOW}Активные соединения:${NC}"
if [ -f /root/vpn-config/config.txt ]; then
    source /root/vpn-config/config.txt
    CONNECTIONS=$(netstat -an | grep ":$PORT" | grep ESTABLISHED | wc -l)
    echo "Порт $PORT: $CONNECTIONS подключений"
fi
echo ""

# Последние 10 строк лога
echo -e "${YELLOW}Последние события (Xray):${NC}"
journalctl -u xray -n 10 --no-pager
echo ""

# Информация о сертификате
if [ -f /root/vpn-config/config.txt ]; then
    source /root/vpn-config/config.txt
    if [ -f "/etc/letsencrypt/live/$DOMAIN/cert.pem" ]; then
        CERT_EXPIRY=$(openssl x509 -enddate -noout -in /etc/letsencrypt/live/$DOMAIN/cert.pem | cut -d= -f2)
        echo -e "${YELLOW}SSL сертификат:${NC}"
        echo "Домен: $DOMAIN"
        echo "Истекает: $CERT_EXPIRY"
        echo ""
    fi
fi

# Меню действий
echo -e "${BLUE}Доступные команды:${NC}"
echo "1. Показать все ссылки подключения"
echo "2. Добавить пользователя"
echo "3. Удалить пользователя"
echo "4. Перезапустить сервисы"
echo "5. Показать логи в реальном времени"
echo "6. Выход"
echo ""
read -p "Выберите действие (1-6): " ACTION

case $ACTION in
    1)
        if [ -f /root/vpn-config/links.txt ]; then
            cat /root/vpn-config/links.txt
        else
            echo -e "${RED}Файл с ссылками не найден${NC}"
        fi
        ;;
    2)
        /root/vpn-config/add-user.sh
        ;;
    3)
        /root/vpn-config/remove-user.sh
        ;;
    4)
        echo -e "${YELLOW}Перезапуск сервисов...${NC}"
        systemctl restart xray
        systemctl restart nginx
        echo -e "${GREEN}Готово!${NC}"
        ;;
    5)
        echo -e "${YELLOW}Нажмите Ctrl+C для выхода${NC}"
        journalctl -u xray -f
        ;;
    6)
        exit 0
        ;;
    *)
        echo -e "${RED}Неверный выбор${NC}"
        ;;
esac
