require('dotenv').config();
const express = require('express');
const axios = require('axios');

const app = express();
app.use(express.json());

const TG_API = 'https://api.telegram.org';
const BOT_TOKEN = process.env.TG_BOT_TOKEN;
const MAIN_API = process.env.MAIN_API_URL;

// Proxy all requests to Telegram API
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
      headers: { 'Content-Type': 'application/json' }
    });
    
    res.json(response.data);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Webhook for incoming messages
app.post('/webhook', async (req, res) => {
  const update = req.body;
  
  if (update.message) {
    try {
      await axios.post(MAIN_API + '/webhooks/telegram', {
        ...update,
        message: {
          ...update.message,
          chat: {
            ...update.message.chat,
            id: update.message.chat.id.toString()
          }
        }
      });
    } catch (e) {
      console.error('Webhook error:', e.message);
    }
  }
  
  res.json({ ok: true });
});

const PORT = process.env.PORT || 3001;
app.listen(PORT, () => `Proxy TG running on :${PORT}`);
