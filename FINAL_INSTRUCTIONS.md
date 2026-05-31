# 🎯 Финальные инструкции по запуску

## ✅ Проект полностью готов!

Все файлы созданы и закоммичены в Git. Теперь выполните следующие шаги:

---

## 📤 Шаг 1: Загрузка на GitHub

### 1.1 Создайте репозиторий

1. Откройте https://github.com/new
2. Заполните:
   - **Repository name:** `anti-tspu-vpn`
   - **Description:** `VPN solution for bypassing TSPU/DPI blocks in Russia using Xray Reality protocol`
   - **Visibility:** Public (или Private, если хотите)
3. **НЕ** добавляйте README, .gitignore или лицензию
4. Нажмите **Create repository**

### 1.2 Загрузите код

```bash
cd "/Users/artemmalov/животина"

# Добавьте remote (замените YOUR_USERNAME на ваш GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/anti-tspu-vpn.git

# Загрузите код
git branch -M main
git push -u origin main
```

### 1.3 Обновите ссылки в документации

```bash
# Замените YOUR_USERNAME на ваш реальный GitHub username
USERNAME="ваш-github-username"

sed -i '' "s/YOUR_USERNAME/$USERNAME/g" README.md
sed -i '' "s/YOUR_USERNAME/$USERNAME/g" QUICKSTART.md
sed -i '' "s/YOUR_USERNAME/$USERNAME/g" QUICKSTART.ru.md

# Закоммитьте изменения
git add README.md QUICKSTART.md QUICKSTART.ru.md
git commit -m "Update GitHub username in documentation"
git push
```

---

## 🖥️ Шаг 2: Получите VPS сервер

### Рекомендуемые провайдеры:

**Hetzner** (рекомендуется для России)
- Сайт: https://www.hetzner.com/cloud
- Цена: от €4.5/месяц
- Локация: Германия, Финляндия
- Отличная скорость в Россию

**DigitalOcean**
- Сайт: https://www.digitalocean.com
- Цена: от $6/месяц
- Бонус: $200 для новых пользователей
- Локация: по всему миру

**Vultr**
- Сайт: https://www.vultr.com
- Цена: от $6/месяц
- Почасовая оплата
- Локация: по всему миру

### Минимальные требования:
- **OS:** Ubuntu 22.04 LTS
- **RAM:** 1 GB (рекомендуется 2 GB)
- **CPU:** 1 ядро
- **Диск:** 20 GB
- **Трафик:** 500 GB/месяц

---

## 🌐 Шаг 3: Настройте домен

### Ваши домены уже есть:
- `dabvahkjsbvca.mooo.com`
- `russiaspb222.chickenkiller.com`

### Настройка:

1. Войдите на сайт, где зарегистрирован домен (noip.com или afraid.org)
2. Найдите настройки DNS
3. Создайте/обновите **A-запись**:
   - **Host:** @ (или оставьте пустым)
   - **Type:** A
   - **Value:** IP адрес вашего VPS
   - **TTL:** 300 (5 минут)
4. Сохраните изменения
5. Подождите 5-10 минут

### Проверка:
```bash
ping dabvahkjsbvca.mooo.com
# Должен показать IP вашего VPS
```

---

## 🚀 Шаг 4: Установите VPN на сервер

### 4.1 Подключитесь к серверу

```bash
# Замените YOUR_SERVER_IP на IP вашего VPS
ssh root@YOUR_SERVER_IP
```

Введите пароль из письма от провайдера VPS.

### 4.2 Запустите установку

```bash
# Скачайте скрипт (замените YOUR_USERNAME на ваш GitHub username)
wget https://raw.githubusercontent.com/YOUR_USERNAME/anti-tspu-vpn/main/install.sh

# Сделайте исполняемым
chmod +x install.sh

# Запустите установку
./install.sh
```

### 4.3 Введите данные

Скрипт спросит:

1. **Домен:** `dabvahkjsbvca.mooo.com` (или другой)
2. **Email:** ваш email (для SSL сертификата)
3. **Порт:** нажмите Enter (оставить 443)
4. **Сайт для маскировки:**
   - `1` - Microsoft (рекомендуется)
   - `2` - Yandex
   - `3` - VK
   - `4` - Sberbank

### 4.4 Дождитесь завершения

Установка займёт 3-5 минут. После завершения скрипт покажет:
- ✅ Ссылку VLESS Reality
- ✅ Ссылку VMess WebSocket
- ✅ Ссылку на подписку
- ✅ Расположение QR-кодов

**Скопируйте эти ссылки!**

---

## 📱 Шаг 5: Подключите устройства

### Android

1. Установите **v2rayNG**:
   - Google Play: https://play.google.com/store/apps/details?id=com.v2ray.ang
   - GitHub: https://github.com/2dust/v2rayNG/releases

2. Откройте приложение
3. Нажмите `+` → `Импортировать из буфера обмена`
4. Вставьте VLESS ссылку
5. Нажмите на сервер для подключения
6. Разрешите создание VPN

### iOS

1. Купите **Shadowrocket** ($2.99) в App Store
2. Откройте приложение
3. Нажмите `+` → Type → Subscribe
4. Вставьте ссылку на подписку
5. Обновите подписку
6. Включите VPN

### Windows

1. Скачайте **v2rayN**: https://github.com/2dust/v2rayN/releases
2. Распакуйте `v2rayN-With-Core.zip`
3. Запустите `v2rayN.exe`
4. `Серверы` → `Импорт из буфера обмена`
5. Вставьте VLESS ссылку
6. Нажмите Enter для подключения

### macOS

1. Скачайте **V2rayU**: https://github.com/yanue/V2rayU/releases
2. Установите приложение
3. `Servers` → `Import from Pasteboard`
4. Вставьте VLESS ссылку
5. Подключитесь

---

## ✅ Шаг 6: Проверьте работу

Откройте в браузере:

1. **https://2ip.ru** - должен показать IP вашего VPS
2. **https://youtube.com** - должно открываться
3. **https://speedtest.net** - проверьте скорость

Если всё работает - **поздравляем!** 🎉

---

## 🔧 Управление VPN

### Показать ссылки снова

```bash
ssh root@YOUR_SERVER_IP
cat /root/vpn-config/links.txt
```

### Добавить пользователя

```bash
ssh root@YOUR_SERVER_IP
./add-user.sh
```

### Показать статистику

```bash
ssh root@YOUR_SERVER_IP
./status.sh
```

### Обновить Xray

```bash
ssh root@YOUR_SERVER_IP
./update.sh
```

---

## 🛠️ Устранение проблем

### VPN не подключается

1. Проверьте домен:
```bash
ping dabvahkjsbvca.mooo.com
```

2. Проверьте статус на сервере:
```bash
ssh root@YOUR_SERVER_IP
systemctl status xray
```

3. Проверьте логи:
```bash
journalctl -u xray -n 50
```

### Низкая скорость

1. Попробуйте VMess вместо VLESS
2. Смените сайт для маскировки
3. Выберите другой VPS (ближе к России)

### Периодические отключения

1. Включите автопереподключение в клиенте
2. Используйте VMess WebSocket
3. Смените порт на 2053 или 8443

---

## 🔒 Безопасность

### Обязательно:

1. **Смените SSH пароль:**
```bash
passwd
```

2. **Установите fail2ban:**
```bash
apt install fail2ban -y
systemctl enable fail2ban
```

3. **Не делитесь ссылками публично!**

---

## 💰 Стоимость

- **VPS:** $4-12/месяц
- **Домен:** бесплатно
- **SSL:** бесплатно
- **Пользователи:** неограниченно

**Итого:** $4-12/месяц для всей семьи/друзей

---

## 📚 Дополнительная документация

- **Подробная инструкция:** [QUICKSTART.ru.md](QUICKSTART.ru.md)
- **Настройка клиентов:** [CLIENT_CONFIGS.md](CLIENT_CONFIGS.md)
- **Как это работает:** [ARCHITECTURE.md](ARCHITECTURE.md)
- **Полная документация:** [README.md](README.md)

---

## 🎊 Готово!

Теперь у вас есть:
- ✅ VPN-сервер за рубежом
- ✅ Обход всех блокировок ТСПУ
- ✅ Доступ к заблокированным сайтам
- ✅ Защита приватности

**Удачи в борьбе с цензурой! 🚀**

---

**Дата:** 31 мая 2026  
**Версия:** 1.0.0  
**Лицензия:** MIT
