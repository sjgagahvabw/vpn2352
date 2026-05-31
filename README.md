# Anti-TSPU VPN Solution

Решение для обхода блокировок ТСПУ (TSPU) в России с использованием Xray-core и протокола Reality.

## Особенности

✅ **Reality Protocol** - маскировка под легитимный HTTPS-трафик (Microsoft, Yandex, VK, Sberbank)  
✅ **Обход DPI** - глубокая инспекция пакетов не обнаруживает VPN  
✅ **Обход SNI-блокировок** - шифрование Server Name Indication  
✅ **Два протокола** - VLESS Reality + VMess WebSocket (резервный)  
✅ **Автоматическая установка** - один скрипт для полной настройки  
✅ **SSL сертификаты** - автоматическое получение через Let's Encrypt  
✅ **Подписки** - автоматическая генерация ссылок и QR-кодов  
✅ **Высокая скорость** - минимальные потери производительности  

## Как работает защита от ТСПУ

### 1. Reality Protocol
- Маскируется под реальный HTTPS-трафик к известным сайтам
- ТСПУ видит обычное подключение к Microsoft/Yandex/VK/Sberbank
- Невозможно отличить от легитимного трафика без расшифровки

### 2. TLS 1.3 + XTLS
- Современное шифрование
- Минимальные накладные расходы
- Защита от активного зондирования

### 3. WebSocket Fallback
- Резервный канал через WebSocket
- Работает даже при блокировке прямых подключений
- Маскировка под обычный веб-трафик

## Быстрая установка

### Требования
- VPS/сервер за пределами России
- Ubuntu 20.04+ / Debian 10+ / CentOS 7+
- Минимум 512 MB RAM
- Доступ root
- Домен, указывающий на IP сервера

### Ваши домены
```
dabvahkjsbvca.mooo.com
russiaspb222.chickenkiller.com
```

### Установка

```bash
# Скачать скрипт
wget https://raw.githubusercontent.com/YOUR_USERNAME/anti-tspu-vpn/main/install.sh

# Сделать исполняемым
chmod +x install.sh

# Запустить установку
sudo ./install.sh
```

### Что делает скрипт

1. Устанавливает Xray-core последней версии
2. Настраивает Nginx для маскировки
3. Получает SSL сертификат от Let's Encrypt
4. Генерирует UUID и ключи Reality
5. Создает конфигурацию с двумя протоколами
6. Генерирует ссылки подключения и QR-коды
7. Настраивает автообновление сертификатов
8. Открывает необходимые порты в firewall

## Конфигурация

### Выбор сайта для маскировки

При установке вы можете выбрать один из сайтов:

1. **www.microsoft.com** - рекомендуется, стабильный
2. **www.yandex.ru** - российский сервис, хорошая маскировка
3. **www.vk.com** - популярная соцсеть
4. **www.sberbank.ru** - банковский трафик (высокий приоритет)

### Порты

- **443** - VLESS Reality (основной)
- **8443** - VMess WebSocket + TLS (резервный)
- **80** - HTTP (редирект на HTTPS)
- **8080** - Nginx для подписок

## Подключение клиентов

### Android
**Рекомендуется: v2rayNG**
1. Установить [v2rayNG](https://github.com/2dust/v2rayNG/releases)
2. Нажать `+` → `Импортировать из буфера обмена`
3. Вставить VLESS ссылку
4. Подключиться

**Альтернатива: NekoBox**
- Поддержка Reality из коробки
- Более современный интерфейс

### iOS
**Shadowrocket** (платный, $2.99)
1. Установить из App Store
2. Нажать `+` → `Type` → `Subscribe`
3. Вставить ссылку на подписку
4. Подключиться

**Stash** (бесплатный)
- Поддержка подписок
- Автообновление конфигураций

### Windows
**v2rayN**
1. Скачать [v2rayN](https://github.com/2dust/v2rayN/releases)
2. Распаковать архив
3. Запустить v2rayN.exe
4. Серверы → Импорт из буфера обмена
5. Подключиться

**Nekoray**
- Современный интерфейс
- Поддержка Reality

### macOS
**V2rayU**
1. Скачать [V2rayU](https://github.com/yanue/V2rayU/releases)
2. Установить приложение
3. Импортировать ссылку
4. Подключиться

### Linux
**v2rayA** (веб-интерфейс)
```bash
# Установка
wget -qO - https://apt.v2raya.org/key/public-key.asc | sudo tee /etc/apt/trusted.gpg.d/v2raya.asc
echo "deb https://apt.v2raya.org/ v2raya main" | sudo tee /etc/apt/sources.list.d/v2raya.list
sudo apt update
sudo apt install v2raya

# Запуск
sudo systemctl start v2raya
sudo systemctl enable v2raya

# Открыть http://localhost:2017
```

## Управление сервером

### Проверка статуса
```bash
systemctl status xray
systemctl status nginx
```

### Перезапуск
```bash
systemctl restart xray
systemctl restart nginx
```

### Просмотр логов
```bash
journalctl -u xray -f
tail -f /var/log/nginx/error.log
```

### Добавление пользователей

Отредактируйте `/usr/local/etc/xray/config.json` и добавьте новый UUID в массив `clients`:

```json
{
  "id": "новый-uuid-здесь",
  "flow": "xtls-rprx-vision"
}
```

Сгенерировать UUID:
```bash
cat /proc/sys/kernel/random/uuid
```

### Обновление Xray
```bash
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
systemctl restart xray
```

## Файлы конфигурации

```
/usr/local/etc/xray/config.json          - Конфигурация Xray
/etc/nginx/sites-available/vpn           - Конфигурация Nginx
/root/vpn-config/links.txt               - Ссылки подключения
/root/vpn-config/uuid.txt                - UUID клиента
/root/vpn-config/private_key.txt         - Приватный ключ Reality
/root/vpn-config/public_key.txt          - Публичный ключ Reality
/root/vpn-config/short_id.txt            - Short ID для Reality
/root/vpn-config/*.png                   - QR-коды
/var/www/html/sub/config                 - Файл подписки
```

## Устранение неполадок

### VPN не подключается

1. Проверьте статус сервиса:
```bash
systemctl status xray
```

2. Проверьте логи:
```bash
journalctl -u xray -n 50
```

3. Проверьте открытые порты:
```bash
netstat -tulpn | grep xray
```

4. Проверьте firewall:
```bash
# Ubuntu/Debian
ufw status

# CentOS/RHEL
firewall-cmd --list-all
```

### Низкая скорость

1. Попробуйте другой сайт для маскировки
2. Используйте VMess вместо VLESS
3. Проверьте загрузку сервера:
```bash
htop
```

### Периодические отключения

1. Проверьте стабильность сервера
2. Смените порт (не используйте стандартный 443)
3. Добавьте CDN (Cloudflare) перед сервером

## Дополнительная защита

### 1. Использование CDN (Cloudflare)

Добавьте домен в Cloudflare и включите проксирование для дополнительной маскировки IP сервера.

### 2. Смена портов

Измените порты в конфигурации, чтобы избежать сканирования стандартных портов.

### 3. Ограничение доступа

Используйте firewall для ограничения доступа только с определенных IP.

### 4. Мониторинг

Настройте мониторинг доступности сервера:
```bash
# Установка uptimekuma
docker run -d --restart=always -p 3001:3001 -v uptime-kuma:/app/data --name uptime-kuma louislam/uptime-kuma:1
```

## Безопасность

⚠️ **Важные рекомендации:**

1. **Не делитесь ссылками публично** - каждая ссылка уникальна
2. **Регулярно обновляйте систему**:
```bash
apt update && apt upgrade -y
```
3. **Используйте сильные пароли** для SSH
4. **Настройте SSH ключи** вместо паролей
5. **Включите fail2ban** для защиты от брутфорса:
```bash
apt install fail2ban -y
systemctl enable fail2ban
```

## Производительность

### Рекомендуемые характеристики VPS

| Пользователей | CPU | RAM | Диск | Трафик |
|---------------|-----|-----|------|--------|
| 1-5           | 1   | 512MB | 10GB | 500GB |
| 5-20          | 2   | 1GB | 20GB | 1TB |
| 20-50         | 4   | 2GB | 30GB | 2TB |

### Оптимизация

Для улучшения производительности добавьте в `/etc/sysctl.conf`:

```bash
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
```

Применить:
```bash
sysctl -p
```

## Обновления

Скрипт автоматически настраивает:
- Автообновление SSL сертификатов (каждую ночь в 3:00)
- Автоматический перезапуск Nginx после обновления сертификата

Для обновления Xray вручную:
```bash
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install
systemctl restart xray
```

## Удаление

```bash
# Остановить сервисы
systemctl stop xray
systemctl stop nginx

# Удалить Xray
bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ remove

# Удалить конфигурации
rm -rf /usr/local/etc/xray
rm -rf /root/vpn-config
rm -f /etc/nginx/sites-available/vpn
rm -f /etc/nginx/sites-enabled/vpn

# Удалить сертификаты
certbot delete --cert-name ваш-домен.com
```

## Поддержка

Если у вас возникли проблемы:

1. Проверьте раздел "Устранение неполадок"
2. Изучите логи сервера
3. Создайте Issue в репозитории

## Лицензия

MIT License - используйте свободно для личных целей.

## Отказ от ответственности

Этот проект предназначен только для личного использования и обхода цензуры. Автор не несет ответственности за использование в незаконных целях.

---

**Создано:** 2026-05-31  
**Версия:** 1.0.0  
**Протокол:** Xray-core + Reality + VLESS + VMess
