#!/bin/bash

# Скрипт для автоматической загрузки и установки VPN на сервер

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

clear
echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                                                                              ║${NC}"
echo -e "${GREEN}║              🚀 Автоматическая установка Anti-TSPU VPN 🚀                   ║${NC}"
echo -e "${GREEN}║                                                                              ║${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Проверка наличия необходимых команд
for cmd in ssh scp; do
    if ! command -v $cmd &> /dev/null; then
        echo -e "${RED}Ошибка: $cmd не установлен${NC}"
        exit 1
    fi
done

# Запрос данных от пользователя
echo -e "${YELLOW}Введите данные для подключения к серверу:${NC}"
echo ""
read -p "IP адрес сервера: " SERVER_IP
read -p "SSH пользователь (по умолчанию root): " SSH_USER
SSH_USER=${SSH_USER:-root}
read -p "SSH порт (по умолчанию 22): " SSH_PORT
SSH_PORT=${SSH_PORT:-22}

echo ""
echo -e "${YELLOW}Введите данные для VPN:${NC}"
echo ""
read -p "Ваш домен (например, dabvahkjsbvca.mooo.com): " DOMAIN
read -p "Email для SSL сертификата: " EMAIL

echo ""
echo -e "${YELLOW}Выберите сайт для маскировки:${NC}"
echo "1) Microsoft (рекомендуется)"
echo "2) Yandex"
echo "3) VK"
echo "4) Sberbank"
read -p "Выбор (1-4): " MASK_CHOICE

case $MASK_CHOICE in
    1) MASK_SITE="Microsoft";;
    2) MASK_SITE="Yandex";;
    3) MASK_SITE="VK";;
    4) MASK_SITE="Sberbank";;
    *) MASK_SITE="Microsoft";;
esac

# Подтверждение
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Проверьте введённые данные:${NC}"
echo ""
echo "Сервер:        $SSH_USER@$SERVER_IP:$SSH_PORT"
echo "Домен:         $DOMAIN"
echo "Email:         $EMAIL"
echo "Маскировка:    $MASK_SITE"
echo ""
read -p "Всё верно? (y/n): " CONFIRM

if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo -e "${RED}Установка отменена${NC}"
    exit 0
fi

# Проверка подключения к серверу
echo ""
echo -e "${YELLOW}Проверка подключения к серверу...${NC}"
if ! ssh -p $SSH_PORT -o ConnectTimeout=10 -o StrictHostKeyChecking=no $SSH_USER@$SERVER_IP "echo 'OK'" &> /dev/null; then
    echo -e "${RED}Ошибка: Не удалось подключиться к серверу${NC}"
    echo -e "${YELLOW}Проверьте:${NC}"
    echo "  • IP адрес сервера"
    echo "  • SSH пользователь и пароль"
    echo "  • SSH порт"
    echo "  • Firewall на сервере"
    exit 1
fi
echo -e "${GREEN}✓ Подключение успешно${NC}"

# Копирование install.sh на сервер
echo ""
echo -e "${YELLOW}Копирование скрипта установки на сервер...${NC}"
if ! scp -P $SSH_PORT -o StrictHostKeyChecking=no install.sh $SSH_USER@$SERVER_IP:/root/; then
    echo -e "${RED}Ошибка: Не удалось скопировать файл${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Скрипт скопирован${NC}"

# Создание скрипта автоматической установки
echo ""
echo -e "${YELLOW}Создание скрипта автоматической установки...${NC}"

cat > /tmp/auto_install.sh << EOF
#!/bin/bash
cd /root
chmod +x install.sh

# Автоматический ввод данных
echo "$DOMAIN" > /tmp/vpn_domain
echo "$EMAIL" > /tmp/vpn_email
echo "443" > /tmp/vpn_port
echo "$MASK_CHOICE" > /tmp/vpn_mask

# Запуск установки с автоматическим вводом
./install.sh < /dev/stdin << ANSWERS
$DOMAIN
$EMAIL
443
$MASK_CHOICE
ANSWERS

# Сохранение результатов
if [ -f /root/vpn-config/links.txt ]; then
    cat /root/vpn-config/links.txt
    echo ""
    echo "═══════════════════════════════════════════════════════════════════════════════"
    echo "✅ Установка завершена успешно!"
    echo "═══════════════════════════════════════════════════════════════════════════════"
else
    echo "❌ Ошибка установки. Проверьте логи: journalctl -u xray -n 50"
fi
EOF

# Копирование и запуск скрипта автоматической установки
if ! scp -P $SSH_PORT -o StrictHostKeyChecking=no /tmp/auto_install.sh $SSH_USER@$SERVER_IP:/root/; then
    echo -e "${RED}Ошибка: Не удалось скопировать скрипт автоматической установки${NC}"
    exit 1
fi

# Запуск установки на сервере
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}Запуск установки на сервере...${NC}"
echo -e "${GREEN}Это займёт 3-5 минут. Пожалуйста, подождите...${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo ""

ssh -p $SSH_PORT -o StrictHostKeyChecking=no $SSH_USER@$SERVER_IP "bash /root/auto_install.sh"

# Сохранение ссылок локально
echo ""
echo -e "${YELLOW}Сохранение ссылок подключения...${NC}"
mkdir -p ./vpn-links
scp -P $SSH_PORT -o StrictHostKeyChecking=no $SSH_USER@$SERVER_IP:/root/vpn-config/links.txt ./vpn-links/links-$DOMAIN.txt 2>/dev/null
scp -P $SSH_PORT -o StrictHostKeyChecking=no $SSH_USER@$SERVER_IP:/root/vpn-config/*.png ./vpn-links/ 2>/dev/null

if [ -f ./vpn-links/links-$DOMAIN.txt ]; then
    echo -e "${GREEN}✓ Ссылки сохранены в ./vpn-links/links-$DOMAIN.txt${NC}"
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}🎉 УСТАНОВКА ЗАВЕРШЕНА УСПЕШНО! 🎉${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${YELLOW}Ваши ссылки для подключения:${NC}"
    echo ""
    cat ./vpn-links/links-$DOMAIN.txt
    echo ""
    echo -e "${YELLOW}QR-коды сохранены в: ./vpn-links/${NC}"
    echo ""
    echo -e "${GREEN}Следующие шаги:${NC}"
    echo "1. Скопируйте VLESS ссылку"
    echo "2. Установите клиент на устройство:"
    echo "   • Android: v2rayNG"
    echo "   • iOS: Shadowrocket"
    echo "   • Windows: v2rayN"
    echo "   • macOS: V2rayU"
    echo "3. Импортируйте ссылку в клиент"
    echo "4. Подключитесь и проверьте на https://2ip.ru"
    echo ""
else
    echo -e "${RED}Не удалось получить ссылки с сервера${NC}"
    echo -e "${YELLOW}Подключитесь к серверу вручную:${NC}"
    echo "ssh -p $SSH_PORT $SSH_USER@$SERVER_IP"
    echo "cat /root/vpn-config/links.txt"
fi

# Очистка временных файлов
rm -f /tmp/auto_install.sh

echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}Готово! Удачи в борьбе с цензурой! 🚀${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════════════════════${NC}"
