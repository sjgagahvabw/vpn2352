#!/bin/bash

# Скрипт для быстрого деплоя на сервер

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  Быстрый деплой VPN${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

read -p "IP адрес сервера: " SERVER_IP
read -p "SSH пользователь (по умолчанию root): " SSH_USER
SSH_USER=${SSH_USER:-root}

echo ""
echo -e "${YELLOW}Подключение к серверу...${NC}"

# Копирование скрипта установки
scp install.sh ${SSH_USER}@${SERVER_IP}:/root/

# Запуск установки
ssh ${SSH_USER}@${SERVER_IP} "chmod +x /root/install.sh && /root/install.sh"

echo ""
echo -e "${GREEN}Деплой завершён!${NC}"
echo -e "${YELLOW}Подключитесь к серверу для получения ссылок:${NC}"
echo "ssh ${SSH_USER}@${SERVER_IP}"
echo "cat /root/vpn-config/links.txt"
