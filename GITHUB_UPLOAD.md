# Инструкция по загрузке на GitHub

## Шаг 1: Создайте репозиторий на GitHub

1. Откройте https://github.com/new
2. Название репозитория: `anti-tspu-vpn` (или любое другое)
3. Описание: `VPN solution for bypassing TSPU/DPI blocks in Russia using Xray Reality protocol`
4. Выберите **Public** (или Private, если хотите)
5. **НЕ** добавляйте README, .gitignore или лицензию (они уже есть)
6. Нажмите **Create repository**

## Шаг 2: Загрузите код

GitHub покажет инструкции. Выполните в терминале:

```bash
cd "/Users/artemmalov/животина"

# Добавьте remote
git remote add origin https://github.com/ВАШ_USERNAME/anti-tspu-vpn.git

# Загрузите код
git branch -M main
git push -u origin main
```

Если GitHub попросит авторизацию:
- Используйте Personal Access Token (не пароль)
- Создайте токен: https://github.com/settings/tokens
- Права: `repo` (полный доступ к репозиториям)

## Шаг 3: Обновите ссылки в README

После загрузки замените `YOUR_USERNAME` на ваш GitHub username:

```bash
# В файлах README.md, QUICKSTART.md, QUICKSTART.ru.md
# Замените:
https://raw.githubusercontent.com/YOUR_USERNAME/anti-tspu-vpn/main/install.sh

# На:
https://raw.githubusercontent.com/ваш-username/anti-tspu-vpn/main/install.sh
```

Или выполните автоматически:

```bash
cd "/Users/artemmalov/животина"

# Замените YOUR_USERNAME на ваш username
USERNAME="ваш-github-username"

sed -i '' "s/YOUR_USERNAME/$USERNAME/g" README.md
sed -i '' "s/YOUR_USERNAME/$USERNAME/g" QUICKSTART.md
sed -i '' "s/YOUR_USERNAME/$USERNAME/g" QUICKSTART.ru.md

# Закоммитьте изменения
git add README.md QUICKSTART.md QUICKSTART.ru.md
git commit -m "Update GitHub username in documentation"
git push
```

## Шаг 4: Настройте репозиторий

На странице репозитория:

1. **About** (справа) → ⚙️ Settings:
   - Description: `VPN solution for bypassing TSPU/DPI blocks using Xray Reality protocol`
   - Website: оставьте пустым
   - Topics: `vpn`, `xray`, `reality`, `russia`, `censorship`, `dpi`, `tspu`, `proxy`

2. **Settings** → **General**:
   - Features: включите Issues, Wiki (опционально)

3. **Settings** → **Pages** (опционально):
   - Можно создать GitHub Pages для документации

## Шаг 5: Создайте Release (опционально)

Для удобства пользователей:

1. Перейдите в **Releases** → **Create a new release**
2. Tag: `v1.0.0`
3. Title: `Anti-TSPU VPN v1.0.0 - Initial Release`
4. Description:
```markdown
## 🎉 Первый релиз Anti-TSPU VPN

### Особенности
- ✅ Reality Protocol для обхода DPI
- ✅ Маскировка под российские сервисы
- ✅ Автоматическая установка
- ✅ Два протокола: VLESS + VMess
- ✅ Полная документация на русском

### Быстрая установка
```bash
wget https://raw.githubusercontent.com/ваш-username/anti-tspu-vpn/main/install.sh
chmod +x install.sh
./install.sh
```

### Документация
- [Быстрый старт](QUICKSTART.ru.md)
- [Полная документация](README.md)
- [Настройка клиентов](CLIENT_CONFIGS.md)
- [Архитектура](ARCHITECTURE.md)
```

5. Нажмите **Publish release**

## Шаг 6: Добавьте красивый README

Добавьте badges в начало README.md:

```markdown
# Anti-TSPU VPN Solution

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![GitHub release](https://img.shields.io/github/release/ваш-username/anti-tspu-vpn.svg)](https://github.com/ваш-username/anti-tspu-vpn/releases)
[![GitHub stars](https://img.shields.io/github/stars/ваш-username/anti-tspu-vpn.svg)](https://github.com/ваш-username/anti-tspu-vpn/stargazers)

Решение для обхода блокировок ТСПУ (TSPU) в России с использованием Xray-core и протокола Reality.
```

## Шаг 7: Проверьте работу

Проверьте, что всё работает:

1. Откройте ваш репозиторий на GitHub
2. Проверьте, что все файлы загружены
3. Проверьте, что README отображается корректно
4. Попробуйте скачать install.sh:
```bash
wget https://raw.githubusercontent.com/ваш-username/anti-tspu-vpn/main/install.sh
cat install.sh
```

## Готово! 🎉

Теперь ваш VPN-проект доступен на GitHub!

### Что дальше:

1. **Поделитесь с друзьями** - отправьте им ссылку на репозиторий
2. **Установите на сервер** - следуйте инструкциям в QUICKSTART.ru.md
3. **Следите за обновлениями** - Xray регулярно обновляется
4. **Улучшайте проект** - добавляйте новые функции

### Безопасность:

⚠️ **ВАЖНО:**
- Не коммитьте приватные ключи и UUID
- Не публикуйте IP адреса серверов
- Не делитесь ссылками подключения публично
- Используйте Private репозиторий для конфиденциальных конфигураций

### Поддержка:

Если кто-то найдёт баг или захочет улучшить проект:
- Создайте Issue
- Отправьте Pull Request
- Обсудите в Discussions (если включено)

---

**Ваш репозиторий:** https://github.com/ваш-username/anti-tspu-vpn
