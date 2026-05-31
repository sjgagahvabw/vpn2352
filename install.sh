#!/bin/bash

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  Установка Anti-TSPU VPN${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Проверка root
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}Этот скрипт должен быть запущен с правами root${NC}" 
   exit 1
fi

# Определение ОС
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo -e "${RED}Не удалось определить ОС${NC}"
    exit 1
fi

# Установка зависимостей
echo -e "${YELLOW}Установка зависимостей...${NC}"
if [[ "$OS" == "ubuntu" ]] || [[ "$OS" == "debian" ]]; then
    apt-get update
    apt-get install -y curl wget unzip nginx certbot python3-certbot-nginx qrencode jq
elif [[ "$OS" == "centos" ]] || [[ "$OS" == "rhel" ]]; then
    yum install -y curl wget unzip nginx certbot python3-certbot-nginx qrencode jq
else
    echo -e "${RED}Неподдерживаемая ОС${NC}"
    exit 1
fi

# Установка Xray-core
echo -e "${YELLOW}Установка Xray-core...${NC}"
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

# Создание директорий
mkdir -p /usr/local/etc/xray
mkdir -p /var/www/html/sub
mkdir -p /root/vpn-config

# Генерация UUID
UUID=$(cat /proc/sys/kernel/random/uuid)
echo "$UUID" > /root/vpn-config/uuid.txt

# Генерация ключей для Reality
echo -e "${YELLOW}Генерация ключей Reality...${NC}"
KEYS=$(/usr/local/bin/xray x25519)
PRIVATE_KEY=$(echo "$KEYS" | grep "Private key:" | awk '{print $3}')
PUBLIC_KEY=$(echo "$KEYS" | grep "Public key:" | awk '{print $3}')

echo "$PRIVATE_KEY" > /root/vpn-config/private_key.txt
echo "$PUBLIC_KEY" > /root/vpn-config/public_key.txt

# Генерация short ID
SHORT_ID=$(openssl rand -hex 8)
echo "$SHORT_ID" > /root/vpn-config/short_id.txt

# Запрос данных от пользователя
echo ""
echo -e "${GREEN}Введите данные для настройки:${NC}"
read -p "Ваш домен (например, dabvahkjsbvca.mooo.com): " DOMAIN
read -p "Email для SSL сертификата: " EMAIL
read -p "Порт для VPN (по умолчанию 443): " PORT
PORT=${PORT:-443}

# Выбор сайта для маскировки
echo ""
echo -e "${YELLOW}Выберите сайт для маскировки Reality:${NC}"
echo "1) www.microsoft.com"
echo "2) www.yandex.ru"
echo "3) www.vk.com"
echo "4) www.sberbank.ru"
read -p "Выбор (1-4): " MASK_CHOICE

case $MASK_CHOICE in
    1) DEST="www.microsoft.com:443";;
    2) DEST="www.yandex.ru:443";;
    3) DEST="www.vk.com:443";;
    4) DEST="www.sberbank.ru:443";;
    *) DEST="www.microsoft.com:443";;
esac

# Сохранение конфигурации
cat > /root/vpn-config/config.txt <<EOF
DOMAIN=$DOMAIN
EMAIL=$EMAIL
PORT=$PORT
UUID=$UUID
PRIVATE_KEY=$PRIVATE_KEY
PUBLIC_KEY=$PUBLIC_KEY
SHORT_ID=$SHORT_ID
DEST=$DEST
EOF

# Получение SSL сертификата
echo -e "${YELLOW}Получение SSL сертификата...${NC}"
systemctl stop nginx
certbot certonly --standalone -d $DOMAIN --email $EMAIL --agree-tos --non-interactive
systemctl start nginx

# Создание конфигурации Xray
cat > /usr/local/etc/xray/config.json <<EOF
{
  "log": {
    "loglevel": "warning"
  },
  "inbounds": [
    {
      "port": $PORT,
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "$UUID",
            "flow": "xtls-rprx-vision"
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "show": false,
          "dest": "$DEST",
          "xver": 0,
          "serverNames": [
            "$(echo $DEST | cut -d: -f1)"
          ],
          "privateKey": "$PRIVATE_KEY",
          "shortIds": [
            "$SHORT_ID"
          ]
        }
      },
      "sniffing": {
        "enabled": true,
        "destOverride": [
          "http",
          "tls"
        ]
      }
    },
    {
      "port": 8443,
      "protocol": "vmess",
      "settings": {
        "clients": [
          {
            "id": "$UUID",
            "alterId": 0
          }
        ]
      },
      "streamSettings": {
        "network": "ws",
        "security": "tls",
        "tlsSettings": {
          "certificates": [
            {
              "certificateFile": "/etc/letsencrypt/live/$DOMAIN/fullchain.pem",
              "keyFile": "/etc/letsencrypt/live/$DOMAIN/privkey.pem"
            }
          ]
        },
        "wsSettings": {
          "path": "/vmessws"
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "settings": {
        "domainStrategy": "UseIP"
      },
      "tag": "direct"
    },
    {
      "protocol": "blackhole",
      "tag": "block"
    }
  ],
  "routing": {
    "rules": [
      {
        "type": "field",
        "ip": [
          "geoip:private"
        ],
        "outboundTag": "block"
      }
    ]
  }
}
EOF

# Настройка Nginx для маскировки
cat > /etc/nginx/sites-available/vpn <<EOF
server {
    listen 80;
    server_name $DOMAIN;
    
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }
    
    location / {
        return 301 https://\$server_name\$request_uri;
    }
}

server {
    listen 8080 ssl http2;
    server_name $DOMAIN;
    
    ssl_certificate /etc/letsencrypt/live/$DOMAIN/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/$DOMAIN/privkey.pem;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    
    root /var/www/html;
    index index.html;
    
    location /sub {
        alias /var/www/html/sub;
        autoindex off;
    }
    
    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

ln -sf /etc/nginx/sites-available/vpn /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# Создание простой HTML страницы для маскировки
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Добро пожаловать</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background: #f5f5f5;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h1 { color: #333; }
        p { color: #666; line-height: 1.6; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Добро пожаловать!</h1>
        <p>Этот сайт находится в разработке.</p>
    </div>
</body>
</html>
EOF

# Генерация ссылок подключения
echo -e "${YELLOW}Генерация ссылок подключения...${NC}"

# VLESS Reality ссылка
VLESS_LINK="vless://${UUID}@${DOMAIN}:${PORT}?encryption=none&flow=xtls-rprx-vision&security=reality&sni=$(echo $DEST | cut -d: -f1)&fp=chrome&pbk=${PUBLIC_KEY}&sid=${SHORT_ID}&type=tcp&headerType=none#Reality-${DOMAIN}"

# VMess WebSocket ссылка
VMESS_JSON=$(cat <<EOF
{
  "v": "2",
  "ps": "VMess-${DOMAIN}",
  "add": "${DOMAIN}",
  "port": "8443",
  "id": "${UUID}",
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

# Создание файла подписки
cat > /var/www/html/sub/config <<EOF
$VLESS_LINK
$VMESS_LINK
EOF

# Сохранение ссылок
cat > /root/vpn-config/links.txt <<EOF
=== VLESS Reality (Рекомендуется) ===
$VLESS_LINK

=== VMess WebSocket + TLS ===
$VMESS_LINK

=== Ссылка на подписку ===
https://${DOMAIN}:8080/sub/config

=== QR-коды сохранены в /root/vpn-config/ ===
EOF

# Генерация QR-кодов
qrencode -t PNG -o /root/vpn-config/vless-qr.png "$VLESS_LINK"
qrencode -t PNG -o /root/vpn-config/vmess-qr.png "$VMESS_LINK"
qrencode -t PNG -o /root/vpn-config/subscription-qr.png "https://${DOMAIN}:8080/sub/config"

# Перезапуск сервисов
echo -e "${YELLOW}Перезапуск сервисов...${NC}"
systemctl restart nginx
systemctl enable xray
systemctl restart xray

# Настройка автообновления сертификата
(crontab -l 2>/dev/null; echo "0 3 * * * certbot renew --quiet && systemctl reload nginx") | crontab -

# Настройка firewall
if command -v ufw &> /dev/null; then
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw allow 8080/tcp
    ufw allow 8443/tcp
    ufw allow $PORT/tcp
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-port=80/tcp
    firewall-cmd --permanent --add-port=443/tcp
    firewall-cmd --permanent --add-port=8080/tcp
    firewall-cmd --permanent --add-port=8443/tcp
    firewall-cmd --permanent --add-port=$PORT/tcp
    firewall-cmd --reload
fi

# Вывод результатов
clear
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  Установка завершена!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo -e "${YELLOW}Ваши данные для подключения:${NC}"
echo ""
echo -e "${GREEN}VLESS Reality (Рекомендуется - лучшая защита от ТСПУ):${NC}"
echo "$VLESS_LINK"
echo ""
echo -e "${GREEN}VMess WebSocket + TLS (Запасной вариант):${NC}"
echo "$VMESS_LINK"
echo ""
echo -e "${GREEN}Ссылка на подписку:${NC}"
echo "https://${DOMAIN}:8080/sub/config"
echo ""
echo -e "${YELLOW}Все данные сохранены в:${NC}"
echo "/root/vpn-config/links.txt"
echo "/root/vpn-config/vless-qr.png"
echo "/root/vpn-config/vmess-qr.png"
echo "/root/vpn-config/subscription-qr.png"
echo ""
echo -e "${YELLOW}Управление сервисом:${NC}"
echo "systemctl status xray    - проверить статус"
echo "systemctl restart xray   - перезапустить"
echo "systemctl stop xray      - остановить"
echo ""
echo -e "${GREEN}Рекомендуемые клиенты:${NC}"
echo "Android: v2rayNG, NekoBox"
echo "iOS: Shadowrocket, Stash"
echo "Windows: v2rayN, Nekoray"
echo "macOS: V2rayU, Qv2ray"
echo "Linux: Qv2ray, v2rayA"
echo ""
echo -e "${RED}ВАЖНО: Сохраните эти данные в безопасном месте!${NC}"
