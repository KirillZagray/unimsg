require('dotenv').config();
const express = require('express');
const { Pool } = require('pg');
const jwt = require('jsonwebtoken');
const cors = require('cors');

const app = express();
app.use(express.json());
app.use(cors());

// Database
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

// Auth Routes
app.post('/auth/send-code', async (req, res) => {
  const { phone } = req.body;
  const code = Math.floor(1000 + Math.random() * 9000).toString();
  
  try {
    await pool.query(
      'INSERT INTO auth_codes (phone, code, expires_at) VALUES ($1, $2, NOW() + interval \'5 minutes\')',
      [phone, code]
    );
    
    // TODO: Send SMS via provider
    console.log(`SMS to ${phone}: ${code}`);
    
    res.json({ ok: true });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

app.post('/auth/verify', async (req, res) => {
  const { phone, code } = req.body;
  
  try {
    const result = await pool.query(
      'SELECT * FROM auth_codes WHERE phone = $1 AND code = $2 AND expires_at > NOW() ORDER BY created_at DESC LIMIT 1',
      [phone, code]
    );
    
    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Неверный код' });
    }
    
    // Create or get user
    let user = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
    if (user.rows.length === 0) {
      user = await pool.query(
        'INSERT INTO users (phone) VALUES ($1) RETURNING *',
        [phone]
      );
    }
    
    const token = jwt.sign({ user_id: user.rows[0].id }, process.env.JWT_SECRET);
    res.json({ token });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Chats
app.get('/api/chats', requireAuth, async (req, res) => {
  const { messenger } = req.query;
  
  try {
    const result = await pool.query(
      'SELECT * FROM chats WHERE user_id = $1 AND messenger = $2 ORDER BY updated_at DESC',
      [req.user.user_id, messenger]
    );
    res.json(result.rows);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Messages
app.get('/api/messages/:chatId', requireAuth, async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT * FROM messages WHERE chat_id = $1 ORDER BY created_at DESC LIMIT 50',
      [req.params.chatId]
    );
    res.json(result.rows);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Send message
app.post('/api/send', requireAuth, async (req, res) => {
  const { messenger, chat_id, text } = req.body;
  
  try {
    const proxyUrl = getProxyUrl(messenger);
    
    // Get external chat ID
    const chatResult = await pool.query(
      'SELECT external_chat_id FROM chats WHERE id = $1 AND user_id = $2',
      [chat_id, req.user.user_id]
    );
    
    if (chatResult.rows.length === 0) {
      return res.status(404).json({ error: 'Чат не найден' });
    }
    
    const externalChatId = chatResult.rows[0].external_chat_id;
    
    // Send via proxy
    await axios.post(`${proxyUrl}/send`, {
      chat_id: externalChatId,
      text: text,
    });
    
    // Save to DB
    await pool.query(
      'INSERT INTO messages (user_id, chat_id, messenger, text, is_incoming) VALUES ($1, $2, $3, $4, false)',
      [req.user.user_id, chat_id, messenger, text]
    );
    
    res.json({ ok: true });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Webhooks from proxies
app.post('/webhooks/telegram', async (req, res) => {
  try {
    const update = req.body;
    if (update.message) {
      await handleIncomingMessage('telegram', update);
    }
    res.json({ ok: true });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

app.post('/webhooks/max', async (req, res) => {
  try {
    await handleIncomingMessage('max', req.body);
    res.json({ ok: true });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

async function handleIncomingMessage(messenger, data) {
  const { chat_id, text, from } = extractMessageData(messenger, data);
  
  // Find user by external chat ID
  const userResult = await pool.query(
    'SELECT user_id FROM chats WHERE external_chat_id = $1 AND messenger = $2',
    [chat_id, messenger]
  );
  
  if (userResult.rows.length === 0) return;
  
  const user_id = userResult.rows[0].user_id;
  
  // Create or get chat
  let chat = await pool.query(
    'SELECT id FROM chats WHERE user_id = $1 AND messenger = $2 AND external_chat_id = $3',
    [user_id, messenger, chat_id]
  );
  
  if (chat.rows.length === 0) {
    chat = await pool.query(
      'INSERT INTO chats (user_id, messenger, external_chat_id, name) VALUES ($1, $2, $3, $4) RETURNING id',
      [user_id, messenger, chat_id, from || 'Unknown']
    );
  }
  
  const chatId = chat.rows[0].id;
  
  // Save message
  await pool.query(
    'INSERT INTO messages (user_id, chat_id, messenger, text, sender_name, is_incoming) VALUES ($1, $2, $3, $4, $5, true)',
    [user_id, chatId, messenger, text, from]
  );
  
  // Update chat
  await pool.query(
    'UPDATE chats SET last_message = $1, updated_at = NOW() WHERE id = $2',
    [text, chatId]
  );
}

function extractMessageData(messenger, data) {
  if (messenger === 'telegram') {
    return {
      chat_id: data.message?.chat?.id?.toString(),
      text: data.message?.text,
      from: data.message?.from?.first_name || data.message?.from?.username
    };
  }
  if (messenger === 'max') {
    return {
      chat_id: data.message?.chat_id?.toString(),
      text: data.message?.text,
      from: data.message?.from?.name
    };
  }
  return { chat_id: '', text: '', from: '' };
}

function getProxyUrl(messenger) {
  const proxies = {
    telegram: process.env.PROXY_TG_URL,
    whatsapp: process.env.PROXY_WA_URL,
    max: process.env.PROXY_MAX_URL
  };
  return proxies[messenger];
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

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`API running on port ${PORT}`));
