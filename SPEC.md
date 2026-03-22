# UniMsg — Универсальный мессенджер

## Продукт

Мобильное приложение для iPhone, объединяющее Telegram, WhatsApp и MAX в одном интерфейсе с таб-баром переключения.

## Стек

### Мобильное приложение
- **Flutter** (Flutter 3.x) — единый код для iOS/Android
- Provider / Riverpod — управление состоянием
- Dio — HTTP клиент

### Серверная часть
- **Node.js + Express** — API сервер
- **PostgreSQL** — база данных
- **PM2** — процесс-менеджер

### Прокси-серверы
- Node.js прокси для каждого мессенджера
- Отдельные VDS с разными IP

---

## Архитектура

```
┌─────────────────────────────────────────────────────────┐
│                     iPhone App                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │  [💬 TG] [📱 WA] [💬 MAX]  │  @user            │   │
│  ├─────────────────────────────────────────────────┤   │
│  │                                                  │   │
│  │          Список чатов (общий)                    │   │
│  │                                                  │   │
│  └─────────────────────────────────────────────────┘   │
└────────────────────────┬────────────────────────────────┘
                         │ HTTPS
        ┌────────────────┼────────────────┐
        ▼                ▼                ▼
┌───────────────┐ ┌───────────────┐ ┌───────────────┐
│ Proxy TG      │ │ Proxy WA       │ │ Proxy MAX     │
│ (VDS 1)       │ │ (VDS 2)        │ │ (VDS 3)        │
│ 1.2.3.4       │ │ 5.6.7.8        │ │ 9.10.11.12    │
└───────┬───────┘ └───────┬───────┘ └───────┬───────┘
        │                │                 │
        ▼                ▼                 ▼
   Telegram API     WhatsApp API      MAX API
   (blocked?)      (Meta)           (РФ)
```

---

## Список покупок

### 1. Серверы (VDS)

| Назначение | Конфиг | Цена/мес | Провайдер |
|------------|--------|----------|-----------|
| API Server | 2 CPU, 4GB RAM, 50GB SSD | 700₽ | Hetzner / DigitalOcean |
| Proxy Telegram | 1 CPU, 1GB RAM (нужен IP без блокировки) | 300₽ | Зарубежный VDS |
| Proxy WhatsApp | 1 CPU, 1GB RAM | 300₽ | Любой |
| Proxy MAX | 1 CPU, 1GB RAM | 300₽ | Российский |

**Итого:** ~1600₽/мес

### 2. Домен
- unimsg.ru или аналог — ~200₽/год

### 3. SSL сертификат
- Let's Encrypt — бесплатно

---

## Установка на сервер

### API Server (основной)

```bash
# Подготовка
apt update && apt install -y nodejs npm postgresql

# Создание пользователя
adduser unimsg
usermod -aG sudo unimsg

# Создание директорий
mkdir -p /var/www/unimsg-api
mkdir -p /var/www/unimsg-proxy-{tg,wa,max}

# Клонирование (когда будет код)
git clone https://github.com/your-repo/unimsg-api.git /var/www/unimsg-api
cd /var/www/unimsg-api
npm install
npm run build

# Запуск с PM2
pm2 start npm --name unimsg-api -- start
pm2 save
```

### Прокси для Telegram (зарубежный VDS)

```bash
# Только прокси для TG
apt install -y nodejs npm
mkdir -p /var/www/tg-proxy
cd /var/www/tg-proxy
npm install express axios cors dotenv

# Конфиг
echo 'TG_BOT_TOKEN=your_bot_token' > .env
node proxy.js &

# Nginx для SSL
apt install -y nginx certbot
certbot --nginx -d tg.unimsg.ru
```

### Прокси для WhatsApp

```bash
# WhatsApp Business API требует одобрения Meta
# Пока используем Twilio WhatsApp API
# или неофициальный WA Web (меньше лимитов)
```

---

## Код приложения

### Flutter App (lib/main.dart)

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'providers/auth_provider.dart';
import 'providers/messages_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MessagesProvider()),
      ],
      child: UniMsgApp(),
    ),
  );
}

class UniMsgApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniMsg',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isAuthenticated ? HomeScreen() : LoginScreen();
        },
      ),
    );
  }
}
```

### Экран логина

```dart
// lib/screens/login_screen.dart

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 60),
                Text(
                  'UniMsg',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  'Все мессенджеры в одном приложении',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 60),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Номер телефона',
                    prefixText: '+7 ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 10) {
                      return 'Введите корректный номер';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _sendCode,
                  child: Text('Получить код'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _sendCode() async {
    if (_formKey.currentState!.validate()) {
      final api = Provider.of<ApiService>(context, listen: false);
      await api.sendCode(_phoneController.text);
    }
  }
}
```

### Главный экран с таб-баром

```dart
// lib/screens/home_screen.dart

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _messengers = [
    {'key': 'telegram', 'icon': '💬', 'name': 'Telegram'},
    {'key': 'whatsapp', 'icon': '📱', 'name': 'WhatsApp'},
    {'key': 'max', 'icon': '💬', 'name': 'MAX'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_messengers[_currentIndex]['name']),
        actions: [
          IconButton(icon: Icon(Icons.search), onPressed: () {}),
          IconButton(icon: Icon(Icons.notifications), onPressed: () {}),
        ],
      ),
      body: ChatListView(
        messenger: _messengers[_currentIndex]['key'],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: _messengers.map((m) => 
          BottomNavigationBarItem(
            icon: Text(m['icon']!, style: TextStyle(fontSize: 24)),
            label: m['name'],
          ),
        ).toList(),
      ),
    );
  }
}
```

### Список чатов

```dart
// lib/screens/chat_list_view.dart

class ChatListView extends StatelessWidget {
  final String messenger;
  
  ChatListView({required this.messenger});

  @override
  Widget build(BuildContext context) {
    final messagesProvider = Provider.of<MessagesProvider>(context);
    
    return FutureBuilder(
      future: messagesProvider.loadChats(messenger),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        
        final chats = messagesProvider.chats;
        
        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];
            return ChatListTile(chat: chat);
          },
        );
      },
    );
  }
}

class ChatListTile extends StatelessWidget {
  final Chat chat;
  
  ChatListTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: chat.avatarUrl != null 
          ? NetworkImage(chat.avatarUrl) 
          : null,
        child: chat.avatarUrl == null 
          ? Text(chat.name[0]) 
          : null,
      ),
      title: Text(chat.name),
      subtitle: Text(
        chat.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            chat.time,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (chat.unreadCount > 0)
            Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                chat.unreadCount.toString(),
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(chatId: chat.id),
          ),
        );
      },
    );
  }
}
```

---

## Серверный API

### endpoints.js

```js
const express = require('express');
const { Pool } = require('pg');
const axios = require('axios');
const jwt = require('jsonwebtoken');

const app = express();
app.use(express.json());

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

// === Авторизация ===

// Отправить SMS код
app.post('/auth/send-code', async (req, res) => {
  const { phone } = req.body;
  const code = Math.floor(1000 + Math.random() * 9000).toString();
  
  // Сохранить код
  await pool.query(
    'INSERT INTO auth_codes (phone, code, expires_at) VALUES ($1, $2, NOW() + interval \'5 minutes\')',
    [phone, code]
  );
  
  // Отправить SMS (через провайдера)
  await axios.post('https://sms.ru/sms/send', {
    api_id: process.env.SMS_RU_TOKEN,
    to: phone,
    text: `UniMsg: ${code}`
  });
  
  res.json({ ok: true });
});

// Проверить код
app.post('/auth/verify', async (req, res) => {
  const { phone, code } = req.body;
  
  const result = await pool.query(
    'SELECT * FROM auth_codes WHERE phone = $1 AND code = $2 AND expires_at > NOW()',
    [phone, code]
  );
  
  if (result.rows.length === 0) {
    return res.status(401).json({ error: 'Неверный код' });
  }
  
  // Создать пользователя если нет
  let user = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
  if (user.rows.length === 0) {
    user = await pool.query(
      'INSERT INTO users (phone) VALUES ($1) RETURNING *',
      [phone]
    );
  }
  
  // JWT токен
  const token = jwt.sign({ user_id: user.rows[0].id }, process.env.JWT_SECRET);
  
  res.json({ token });
});

// === Мессенджеры ===

// Получить чаты
app.get('/api/chats', requireAuth, async (req, res) => {
  const { messenger } = req.query;
  
  const result = await pool.query(
    'SELECT * FROM chats WHERE user_id = $1 AND messenger = $2 ORDER BY updated_at DESC',
    [req.user.id, messenger]
  );
  
  res.json(result.rows);
});

// Получить сообщения
app.get('/api/messages/:chatId', requireAuth, async (req, res) => {
  const result = await pool.query(
    'SELECT * FROM messages WHERE chat_id = $1 ORDER BY created_at DESC LIMIT 50',
    [req.params.chatId]
  );
  
  res.json(result.rows);
});

// Отправить сообщение через прокси
app.post('/api/send', requireAuth, async (req, res) => {
  const { messenger, chat_id, text } = req.body;
  
  // Найти прокси для мессенджера
  const proxyUrl = getProxyUrl(messenger);
  
  // Отправить через прокси
  const response = await axios.post(`${proxyUrl}/send`, {
    chat_id,
    text
  });
  
  // Сохранить в БД
  await pool.query(
    'INSERT INTO messages (user_id, messenger, chat_id, text, is_incoming) VALUES ($1, $2, $3, $4, false)',
    [req.user.id, messenger, chat_id, text]
  );
  
  res.json(response.data);
});

// === Webhooks от прокси ===

app.post('/webhooks/telegram', async (req, res) => {
  const update = req.body;
  // Обработать входящее сообщение
  await handleIncomingMessage('telegram', update);
  res.json({ ok: true });
});

app.post('/webhooks/max', async (req, res) => {
  await handleIncomingMessage('max', req.body);
  res.json({ ok: true });
});

async function handleIncomingMessage(messenger, data) {
  // Извлечь данные сообщения
  const { chat_id, text, from } = extractMessageData(messenger, data);
  
  // Сохранить
  await pool.query(
    'INSERT INTO messages (user_id, messenger, chat_id, text, sender_name, is_incoming) VALUES ($1, $2, $3, $4, $5, true)',
    [data.user_id, messenger, chat_id, text, from]
  );
  
  // Обновить чат
  await pool.query(
    'UPDATE chats SET last_message = $1, updated_at = NOW() WHERE messenger = $2 AND external_chat_id = $3',
    [text, messenger, chat_id]
  );
}

function getProxyUrl(messenger) {
  const proxies = {
    telegram: process.env.PROXY_TG_URL,
    whatsapp: process.env.PROXY_WA_URL,
    max: process.env.PROXY_MAX_URL
  };
  return proxies[messenger];
}

function extractMessageData(messenger, data) {
  // Парсить данные в зависимости от мессенджера
  if (messenger === 'telegram') {
    return {
      chat_id: data.message?.chat?.id,
      text: data.message?.text,
      from: data.message?.from?.first_name
    };
  }
  // ... аналогично для других
}

function requireAuth(req, res, next) {
  const token = req.headers.authorization?.replace('Bearer ', '');
  if (!token) return res.status(401).json({ error: 'Нет токена' });
  
  try {
    req.user = jwt.verify(token, process.env.JWT_SECRET);
    next();
  } catch (e) {
    res.status(401).json({ error: 'Неверный токен' });
  }
}

app.listen(3000, () => console.log('API running on :3000'));
```

---

## Прокси для Telegram

```js
// proxy-tg/index.js

require('dotenv').config();
const express = require('express');
const axios = require('axios');
const app = express();

app.use(express.json());

const TG_API = 'https://api.telegram.org';
const BOT_TOKEN = process.env.TG_BOT_TOKEN;

// Проксирует все запросы к Telegram API
app.all('*', async (req, res) => {
  try {
    const method = req.path.startsWith('/bot') 
      ? req.path 
      : '/bot' + BOT_TOKEN + req.path;
    
    const url = TG_API + method;
    
    const response = await axios({
      method: req.method,
      url,
      data: req.body,
      params: req.query,
      headers: {
        'Content-Type': 'application/json'
      }
    });
    
    res.json(response.data);
  } catch (e) {
    res.status(500).json({ 
      error: e.message,
      details: e.response?.data 
    });
  }
});

// Webhook для входящих сообщений
app.post('/webhook', async (req, res) => {
  const update = req.body;
  
  // Переслать на основной API сервер
  await axios.post(process.env.MAIN_API_URL + '/webhooks/telegram', {
    ...update,
    user_id: await getUserIdByChat(update.message?.chat?.id)
  });
  
  res.json({ ok: true });
});

async function getUserIdByChat(chatId) {
  // Найти user_id по chat_id в TG
}

app.listen(3001, () => 'Proxy TG running on :3001');
```

---

## База данных (SQL)

```sql
-- Пользователи
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    phone VARCHAR(20) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Коды авторизации
CREATE TABLE auth_codes (
    id SERIAL PRIMARY KEY,
    phone VARCHAR(20) NOT NULL,
    code VARCHAR(4) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Чаты
CREATE TABLE chats (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    messenger VARCHAR(20) NOT NULL,
    external_chat_id VARCHAR(100) NOT NULL,
    name VARCHAR(255),
    avatar_url TEXT,
    last_message TEXT,
    unread_count INTEGER DEFAULT 0,
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, messenger, external_chat_id)
);

-- Сообщения
CREATE TABLE messages (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    chat_id INTEGER REFERENCES chats(id),
    messenger VARCHAR(20) NOT NULL,
    external_message_id VARCHAR(100),
    text TEXT,
    sender_name VARCHAR(255),
    is_incoming BOOLEAN NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_chats_user ON chats(user_id, updated_at DESC);
CREATE INDEX idx_messages_chat ON messages(chat_id, created_at DESC);
```

---

## Конфигурация .env

```bash
# Основной сервер
DATABASE_URL=postgres://user:pass@localhost:5432/unimsg
JWT_SECRET=your_super_secret_key
SMS_RU_TOKEN=your_smsru_token

# Прокси URL
PROXY_TG_URL=http://1.2.3.4:3001
PROXY_WA_URL=http://5.6.7.8:3002
PROXY_MAX_URL=http://9.10.11.12:3003
MAIN_API_URL=https://api.unimsg.ru

# Telegram
TG_BOT_TOKEN=1234567890:ABCdefGHIjklMNOpqrsTUVwxyz
TG_BOT_SECRET=your_webhook_secret
```

---

## Стоимость запуска

| Статья | Разовая | Ежемесячная |
|--------|---------|-------------|
| 4 VDS сервера | - | ~1600₽ |
| Домен | ~200₽ | - |
| SSL | бесплатно | - |
| **Итого** | **200₽** | **1600₽** |

---

## Как запустить

1. **Арендуй 4 VDS** (Hetzner, DigitalOcean, Timeweb)
2. **Зарегистрируй домен** (unimsg.ru)
3. **Настрой API сервер** — установи Node.js, PostgreSQL, загрузи код
4. **Настрой прокси** — для каждого мессенджера свой VDS
5. **Собери Flutter app** — `flutter build ios`
6. **Загрузи в App Store** — через Xcode

---

Нужно что-то уточнить или детализировать?
