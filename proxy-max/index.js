require('dotenv').config();
const express = require('express');
const axios = require('axios');

const app = express();
app.use(express.json());

const MAX_API = 'https://platform-api.max.ru';
const BOT_TOKEN = process.env.MAX_BOT_TOKEN;
const MAIN_API = process.env.MAIN_API_URL;

// Send message
app.post('/send', async (req, res) => {
  try {
    const { chat_id, text } = req.body;
    
    const response = await axios.post(
      `${MAX_API}/messages?chat_id=${chat_id}`,
      { text },
      {
        headers: {
          'Authorization': BOT_TOKEN,
          'Content-Type': 'application/json'
        }
      }
    );
    
    res.json(response.data);
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// Webhook for incoming messages
app.post('/webhook', async (req, res) => {
  const update = req.body;
  
  try {
    await axios.post(MAIN_API + '/webhooks/max', update);
  } catch (e) {
    console.error('Webhook error:', e.message);
  }
  
  res.json({ ok: true });
});

const PORT = process.env.PORT || 3003;
app.listen(PORT, () => `Proxy MAX running on :${PORT}`);
