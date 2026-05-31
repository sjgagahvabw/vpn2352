# Быстрый старт

## Для пользователя (клиента)

Если вам дали ссылку на VPN:

1. **Android**: Установите [v2rayNG](https://github.com/2dust/v2rayNG/releases)
   - Откройте приложение → `+` → `Импортировать из буфера обмена`
   - Вставьте ссылку → Подключитесь

2. **iOS**: Установите Shadowrocket ($2.99)
   - Откройте приложение → `+` → Вставьте ссылку → Подключитесь

3. **Windows**: Скачайте [v2rayN](https://github.com/2dust/v2rayN/releases)
   - Распакуйте → Запустите → `Серверы` → `Импорт из буфера обмена`

4. **macOS**: Скачайте [V2rayU](https://github.com/yanue/V2rayU/releases)
   - Установите → `Servers` → `Import from Pasteboard`

## Для администратора (установка сервера)

### Требования
- VPS за пределами России (рекомендуется: Hetzner, DigitalOcean, Vultr)
- Ubuntu 20.04+ / Debian 10+
- Минимум 512 MB RAM
- Домен (бесплатный: noip.com, duckdns.org, afraid.org)

### Установка за 5 минут

```bash
# 1. Подключитесь к серверу по SSH
ssh root@ваш-сервер-ip

# 2. Скачайте и запустите установщик
wget https://raw.githubusercontent.com/YOUR_USERNAME/anti-tspu-vpn/main/install.sh
chmod +x install.sh
./install.sh
```

### Что нужно будет ввести:
1. Ваш домен (например: `dabvahkjsbvca.mooo.com`)
2. Email для SSL сертификата
3. Порт (оставьте 443 по умолчанию)
4. Выберите сайт для маскировки (рекомендуется: Microsoft)

### После установки

Скрипт выдаст:
- ✅ Ссылку VLESS Reality (основная)
- ✅ Ссылку VMess WebSocket (резервная)
- ✅ Ссылку на подписку
- ✅ QR-коды для быстрого подключения

Все данные сохранены в `/root/vpn-config/links.txt`

### Управление

```bash
# Показать статус и ссылки
./status.sh

# Добавить пользователя
./add-user.sh

# Удалить пользователя
./remove-user.sh

# Обновить Xray
./update.sh
```

## Проверка работы

После подключения откройте:
- https://2ip.ru - проверьте, что IP изменился
- https://youtube.com - должно открываться
- https://speedtest.net - проверьте скорость

## Если не работает

1. **Проверьте домен**: `ping ваш-домен` должен показывать IP сервера
2. **Проверьте сервер**: `systemctl status xray`
3. **Попробуйте VMess** вместо VLESS
4. **Смените порт** на 2053 или 8443

## Поддержка

- 📖 Полная документация: [README.md](README.md)
- 🔧 Настройка клиентов: [CLIENT_CONFIGS.md](CLIENT_CONFIGS.md)
- ❓ Проблемы: создайте Issue на GitHub

---

**Важно**: Этот VPN использует протокол Reality, который маскируется под обычный HTTPS-трафик к легитимным сайтам. ТСПУ не может его обнаружить без расшифровки всего трафика к Microsoft/Yandex/VK.
