# Клиентские конфигурации

Примеры конфигураций для различных клиентов.

## v2rayNG (Android)

### Импорт через ссылку
1. Скопируйте VLESS или VMess ссылку
2. Откройте v2rayNG
3. Нажмите `+` → `Импортировать из буфера обмена`
4. Выберите сервер и подключитесь

### Импорт через QR-код
1. Откройте v2rayNG
2. Нажмите `+` → `Сканировать QR-код`
3. Отсканируйте QR-код
4. Подключитесь

### Настройка подписки
1. Нажмите `☰` → `Подписки`
2. Нажмите `+`
3. Вставьте URL подписки: `https://ваш-домен:8080/sub/config`
4. Нажмите `✓`
5. Обновите подписку

## Shadowrocket (iOS)

### Импорт через подписку
1. Откройте Shadowrocket
2. Нажмите `+` → `Type` → `Subscribe`
3. URL: `https://ваш-домен:8080/sub/config`
4. Remarks: `Anti-TSPU VPN`
5. Нажмите `Done`
6. Обновите подписку
7. Выберите сервер и подключитесь

### Импорт через ссылку
1. Скопируйте ссылку
2. Откройте Shadowrocket
3. Нажмите `+` → `Type` → `VLESS` или `VMess`
4. Вставьте ссылку
5. Подключитесь

## v2rayN (Windows)

### Импорт через ссылку
1. Скопируйте ссылку
2. Откройте v2rayN
3. `Серверы` → `Импорт из буфера обмена`
4. Выберите сервер
5. Нажмите `Enter` для подключения

### Импорт через подписку
1. `Подписка` → `Настройки подписки`
2. Нажмите `Добавить`
3. Адрес: `https://ваш-домен:8080/sub/config`
4. Примечание: `Anti-TSPU VPN`
5. Нажмите `Подтвердить`
6. `Подписка` → `Обновить подписку`
7. Выберите сервер и подключитесь

### Настройки для обхода блокировок

В v2rayN рекомендуется включить:
- `Параметры` → `Параметры ядра`
- Mux: `Включено` (8 соединений)
- Режим маршрутизации: `Обход LAN и материкового Китая`

## Nekoray (Windows/Linux)

### Импорт через ссылку
1. Откройте Nekoray
2. `Program` → `Add profile from clipboard`
3. Выберите профиль
4. Нажмите `Start`

### Настройки Reality
Если импорт не работает, создайте профиль вручную:

**VLESS Reality:**
```
Type: VLESS
Address: ваш-домен
Port: 443
UUID: ваш-uuid
Flow: xtls-rprx-vision
Network: TCP
Security: Reality
SNI: www.microsoft.com (или другой выбранный сайт)
Public Key: ваш-публичный-ключ
Short ID: ваш-short-id
Fingerprint: chrome
```

## V2rayU (macOS)

### Импорт через ссылку
1. Скопируйте ссылку
2. Откройте V2rayU
3. `Servers` → `Import from Pasteboard`
4. Выберите сервер
5. Подключитесь

### Импорт через подписку
1. `Subscribe` → `Subscribe Setting`
2. Нажмите `+`
3. URL: `https://ваш-домен:8080/sub/config`
4. Remark: `Anti-TSPU VPN`
5. Нажмите `OK`
6. `Subscribe` → `Update Subscribe`
7. Выберите сервер и подключитесь

## v2rayA (Linux)

### Установка
```bash
# Debian/Ubuntu
wget -qO - https://apt.v2raya.org/key/public-key.asc | sudo tee /etc/apt/trusted.gpg.d/v2raya.asc
echo "deb https://apt.v2raya.org/ v2raya main" | sudo tee /etc/apt/sources.list.d/v2raya.list
sudo apt update
sudo apt install v2raya

# Запуск
sudo systemctl start v2raya
sudo systemctl enable v2raya
```

### Настройка
1. Откройте http://localhost:2017
2. Создайте аккаунт
3. `Import` → `From Link`
4. Вставьте ссылку или URL подписки
5. Выберите сервер
6. Нажмите `Ready`

## Clash (все платформы)

### Конфигурация для Clash

Создайте файл `config.yaml`:

```yaml
port: 7890
socks-port: 7891
allow-lan: false
mode: Rule
log-level: info
external-controller: 127.0.0.1:9090

proxies:
  - name: "Reality-VPN"
    type: vless
    server: ваш-домен
    port: 443
    uuid: ваш-uuid
    network: tcp
    tls: true
    udp: true
    flow: xtls-rprx-vision
    servername: www.microsoft.com
    reality-opts:
      public-key: ваш-публичный-ключ
      short-id: ваш-short-id
    client-fingerprint: chrome

  - name: "VMess-VPN"
    type: vmess
    server: ваш-домен
    port: 8443
    uuid: ваш-uuid
    alterId: 0
    cipher: auto
    tls: true
    network: ws
    ws-opts:
      path: /vmessws
      headers:
        Host: ваш-домен

proxy-groups:
  - name: "Proxy"
    type: select
    proxies:
      - Reality-VPN
      - VMess-VPN
      - DIRECT

rules:
  - DOMAIN-SUFFIX,google.com,Proxy
  - DOMAIN-SUFFIX,youtube.com,Proxy
  - DOMAIN-SUFFIX,facebook.com,Proxy
  - DOMAIN-SUFFIX,twitter.com,Proxy
  - DOMAIN-KEYWORD,google,Proxy
  - GEOIP,CN,DIRECT
  - MATCH,Proxy
```

## Проверка подключения

После подключения проверьте:

1. **IP адрес:**
   - https://ifconfig.me
   - https://2ip.ru

2. **DNS утечки:**
   - https://dnsleaktest.com
   - https://ipleak.net

3. **Скорость:**
   - https://speedtest.net
   - https://fast.com

## Оптимальные настройки

### Для максимальной скорости
- Используйте **VLESS Reality** с TCP
- Отключите Mux
- Используйте протокол XTLS

### Для максимальной стабильности
- Используйте **VMess WebSocket**
- Включите Mux (4-8 соединений)
- Используйте CDN (Cloudflare)

### Для обхода жестких блокировок
- Используйте **Reality** с маскировкой под Yandex/VK
- Включите фрагментацию пакетов
- Смените порт на нестандартный (например, 2053)

## Устранение проблем

### Не подключается
1. Проверьте правильность ссылки
2. Убедитесь, что сервер работает
3. Попробуйте другой протокол (VMess вместо VLESS)
4. Проверьте время на устройстве (должно совпадать с сервером)

### Медленная скорость
1. Попробуйте другой сервер маскировки
2. Отключите Mux
3. Используйте VLESS вместо VMess
4. Проверьте загрузку сервера

### Периодические отключения
1. Включите автопереподключение в клиенте
2. Используйте VMess WebSocket
3. Добавьте CDN перед сервером
4. Смените порт

## Рекомендации по безопасности

1. **Не используйте бесплатные VPN одновременно** - это может выдать ваш реальный IP
2. **Включите Kill Switch** в клиенте (если доступно)
3. **Используйте DNS через VPN** - настройте в клиенте
4. **Регулярно обновляйте клиент** - новые версии лучше обходят блокировки
5. **Не делитесь ссылками публично** - каждая ссылка уникальна

## Дополнительные клиенты

### Hiddify (Android/iOS/Windows)
- Современный интерфейс
- Поддержка Reality из коробки
- https://github.com/hiddify/hiddify-next

### Matsuri (Android)
- Форк v2rayNG
- Дополнительные функции
- https://github.com/MatsuriDayo/Matsuri

### V2Box (iOS)
- Альтернатива Shadowrocket
- Бесплатный
- https://apps.apple.com/app/v2box/id6446814690
