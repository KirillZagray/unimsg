require('dotenv').config();
const express = require('express');
const axios = require('axios');

const app = express();
app.use(express.json());

const WA_API = 'https://graph.facebook.com/v18.0';
const PHONE_ID = process.env.WA_PHONE_ID;
const ACCESS_TOKEN = process.env.WA_ACCESS_TOKEN;
const MAIN_API = process.env.MAIN_API_URL;

// Send message
app.post('/send', async (req, res) => {
  try {
    const { chat_id, text } = req.body;
    
    const response = await axios.post(
      `${WA_API}/${PHONE_ID}/messages`,
      {
        messaging_product: 'whatsapp',
        to: chat_id,
        type: 'text',
        text: { body: text }
      },
      {
        headers: {
          'Authorization': `Bearer ${ACCESS_TOKEN}`,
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
  const { entry } = req.body;
  
  if (entry && entry[0]?.changes) {
    const changes = entry[0].changes;
    for (const change of changes) {
      if (change.value?.messages) {
        for (const msg of change.value.messages) {
          try {
            await axios.post(MAIN_API + '/webhooks/whatsapp', {
              from: msg.from,
              text: msg.text?.body,
              timestamp: msg.timestamp
            });
          } catch (e) {
            console.error('Webhook error:', e.message);
          }
        }
      }
    }
  }
  
  res.json({ status: 'ok' });
});

// Verify webhook
app.get('/webhook', (req, res) => {
  const mode = req.query['hub.mode'];
  const token = req.query['hub.verify_token'];
  const challenge = req.query['hub.challenge'];
  
  if (mode === 'subscribe' && token === process.env.WEBHOOK_VERIFY_TOKEN) {
    res.send(challenge);
  } else {
    res.sendStatus(403);
  }
});

const PORT = process.env.PORT || 3002;
app.listen(PORT, () => `Proxy WA running on :${PORT}`);
