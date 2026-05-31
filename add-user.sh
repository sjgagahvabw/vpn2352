#!/bin/bash

# Скрипт для добавления нового пользователя

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Этот скрипт должен быть запущен с правами root${NC}" 
   exit 1
fi

# Загрузка конфигурации
if [ ! -f /root/vpn-config/config.txt ]; then
    echo -e "${RED}Конфигурация не найдена. Сначала запустите install.sh${NC}"
    exit 1
fi

source /root/vpn-config/config.txt

# Генерация нового UUID
NEW_UUID=$(cat /proc/sys/kernel/random/uuid)

echo -e "${GREEN}Добавление нового пользователя${NC}"
echo -e "${YELLOW}UUID: $NEW_UUID${NC}"
read -p "Имя пользователя (для идентификации): " USERNAME

# Добавление в конфигурацию Xray
CONFIG_FILE="/usr/local/etc/xray/config.json"

# Резервная копия
cp $CONFIG_FILE ${CONFIG_FILE}.backup

# Добавление клиента в VLESS
jq ".inbounds[0].settings.clients += [{\"id\": \"$NEW_UUID\", \"flow\": \"xtls-rprx-vision\"}]" $CONFIG_FILE > ${CONFIG_FILE}.tmp
mv ${CONFIG_FILE}.tmp $CONFIG_FILE

# Добавление клиента в VMess
jq ".inbounds[1].settings.clients += [{\"id\": \"$NEW_UUID\", \"alterId\": 0}]" $CONFIG_FILE > ${CONFIG_FILE}.tmp
mv ${CONFIG_FILE}.tmp $CONFIG_FILE

# Генерация ссылок
VLESS_LINK="vless://${NEW_UUID}@${DOMAIN}:${PORT}?encryption=none&flow=xtls-rprx-vision&security=reality&sni=$(echo $DEST | cut -d: -f1)&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=tcp&headerType=none#Reality-${USERNAME}"

VMESS_JSON=$(cat <<EOF
{
  "v": "2",
  "ps": "VMess-${USERNAME}",
  "add": "${DOMAIN}",
  "port": "8443",
  "id": "${NEW_UUID}",
  "aid": "0",
  "net": "ws",
  "type": "none",
  "host": "${DOMAIN}",
  "path": "/vmessws",
  "tls": "tls",
  "sni": "${DOMAIN}"
}
EOF
)
VMESS_LINK="vmess://$(echo -n "$VMESS_JSON" | base64 -w 0)"

# Сохранение данных пользователя
USER_DIR="/root/vpn-config/users/${USERNAME}"
mkdir -p $USER_DIR

cat > ${USER_DIR}/links.txt <<EOF
Пользователь: $USERNAME
UUID: $NEW_UUID
Создан: $(date)

=== VLESS Reality ===
$VLESS_LINK

=== VMess WebSocket + TLS ===
$VMESS_LINK
EOF

# Генерация QR-кодов
qrencode -t PNG -o ${USER_DIR}/vless-qr.png "$VLESS_LINK"
qrencode -t PNG -o ${USER_DIR}/vmess-qr.png "$VMESS_LINK"

# Добавление в подписку
echo "$VLESS_LINK" >> /var/www/html/sub/config
echo "$VMESS_LINK" >> /var/www/html/sub/config

# Создание персональной подписки
cat > /var/www/html/sub/${USERNAME} <<EOF
$VLESS_LINK
$VMESS_LINK
EOF

# Перезапуск Xray
systemctl restart xray

echo ""
echo -e "${GREEN}Пользователь успешно добавлен!${NC}"
echo ""
echo -e "${YELLOW}Данные сохранены в: ${USER_DIR}${NC}"
echo ""
echo -e "${GREEN}VLESS Reality:${NC}"
echo "$VLESS_LINK"
echo ""
echo -e "${GREEN}VMess WebSocket:${NC}"
echo "$VMESS_LINK"
echo ""
echo -e "${GREEN}Персональная подписка:${NC}"
echo "https://${DOMAIN}:8080/sub/${USERNAME}"
echo ""
