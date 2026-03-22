# UniMsg - Unified Messenger

Все мессенджеры в одном приложении: Telegram, WhatsApp, MAX.

## Структура

```
unimsg/
├── app/              # Flutter приложение
├── server/           # Node.js API сервер
├── proxy-tg/        # Прокси для Telegram
├── proxy-wa/        # Прокси для WhatsApp
└── proxy-max/        # Прокси для MAX
```

## Быстрый старт

### 1. Серверы

Требуется 4 VDS сервера:
- API Server (основной)
- Proxy Telegram (зарубежный IP)
- Proxy WhatsApp
- Proxy MAX

### 2. Установка

```bash
# Клонировать репозиторий
git clone https://github.com/your-repo/unimsg.git
cd unimsg

# Настроить переменные окружения
cp server/.env.example server/.env
cp proxy-tg/.env.example proxy-tg/.env
# ... аналогично для других прокси

# Запустить сервер
cd server && npm install && npm start

# Запустить прокси (на отдельных серверах)
cd proxy-tg && npm install && npm start
```

### 3. Flutter приложение

```bash
cd app
flutter pub get
flutter build ios
```

## Требования

- Node.js 18+
- PostgreSQL
- Flutter 3.x

## License

MIT
