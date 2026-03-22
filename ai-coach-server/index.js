require('dotenv').config();
const express = require('express');
const { Pool } = require('pg');
const axios = require('axios');

const app = express();
app.use(express.json());

// Database
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

// === AUTH ===
app.post('/auth/send-code', async (req, res) => {
  const { phone } = req.body;
  const code = Math.floor(1000 + Math.random() * 9000).toString();
  await pool.query(
    'INSERT INTO auth_codes (phone, code, expires_at) VALUES ($1, $2, NOW() + interval \'5 minutes\')',
    [phone, code]
  );
  console.log(`SMS to ${phone}: ${code}`);
  res.json({ ok: true });
});

app.post('/auth/verify', async (req, res) => {
  const { phone, code } = req.body;
  const result = await pool.query(
    'SELECT * FROM auth_codes WHERE phone = $1 AND code = $2 AND expires_at > NOW() ORDER BY created_at DESC LIMIT 1',
    [phone, code]
  );
  if (result.rows.length === 0) return res.status(401).json({ error: 'Неверный код' });
  
  let user = await pool.query('SELECT * FROM users WHERE phone = $1', [phone]);
  if (user.rows.length === 0) {
    user = await pool.query('INSERT INTO users (phone) VALUES ($1) RETURNING *', [phone]);
  }
  res.json({ user: user.rows[0] });
});

// === USER ===
app.get('/user', async (req, res) => {
  const { user_id } = req.query;
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [user_id]);
  res.json(result.rows[0]);
});

app.put('/user', async (req, res) => {
  const { user_id, name, age, gender, height, weight, goal, activity_level, dietary_restrictions } = req.body;
  await pool.query(
    'UPDATE users SET name = COALESCE($2, name), age = COALESCE($3, age), gender = COALESCE($4, gender), height = COALESCE($5, height), weight = COALESCE($6, weight), goal = COALESCE($7, goal), activity_level = COALESCE($8, activity_level), dietary_restrictions = COALESCE($9, dietary_restrictions) WHERE id = $1',
    [user_id, name, age, gender, height, weight, goal, activity_level, dietary_restrictions]
  );
  res.json({ ok: true });
});

// === AI MEAL PLAN ===
app.post('/ai/meal-plan', async (req, res) => {
  const { user_id, goal, calories, restrictions } = req.body;
  
  const prompt = `
Ты — профессиональный диетолог-нутрициолог.
Составь недельный план питания для пользователя с целью: ${goal}
Калории в день: ${calories || 2000}
Ограничения: ${restrictions || 'нет'}

Составь план на 7 дней. Для каждого дня укажи завтрак, обед, ужин и перекусы.
Каждое блюдо: название, калории, белки, жиры, углеводы.

Ответь ТОЛЬКО валидным JSON без markdown:
{
  "monday": {"breakfast": {"name": "...", "calories": 350, "protein": 12, "fat": 8, "carbs": 55}, "lunch": {...}, "dinner": {...}, "snacks": [...]},
  "tuesday": {...},
  ...
}
`;
  
  try {
    const response = await axios.post(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent',
      { contents: [{ parts: [{ text: prompt }] }] },
      { params: { key: process.env.GEMINI_API_KEY } }
    );
    
    const text = response.data.candidates[0].content.parts[0].text;
    const mealPlan = JSON.parse(text);
    
    await pool.query(
      'INSERT INTO meal_plans (user_id, week_date, meals, total_calories) VALUES ($1, NOW(), $2, $3)',
      [user_id, JSON.stringify(mealPlan), calories || 2000]
    );
    
    res.json({ mealPlan });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// === AI WORKOUT PLAN ===
app.post('/ai/workout-plan', async (req, res) => {
  const { user_id, level, equipment, goal } = req.body;
  
  const prompt = `
Ты — профессиональный фитнес-тренер.
Составь недельную программу тренировок.

Данные:
- Уровень: ${level || 'beginner'}
- Оборудование: ${equipment || 'гантели'}
- Цель: ${goal || 'general fitness'}

Составь план на 7 дней. Для каждого дня укажи название тренировки, упражнения (название, подходы, повторения), продолжительность.

Ответь ТОЛЬКО валидным JSON без markdown:
{
  "monday": {"name": "Верх тела", "exercises": [{"name": "Отжимания", "sets": 3, "reps": 15}], "duration": 45},
  "tuesday": {...},
  ...
}
`;
  
  try {
    const response = await axios.post(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent',
      { contents: [{ parts: [{ text: prompt }] }] },
      { params: { key: process.env.GEMINI_API_KEY } }
    );
    
    const text = response.data.candidates[0].content.parts[0].text;
    const workoutPlan = JSON.parse(text);
    
    await pool.query(
      'INSERT INTO workout_plans (user_id, week_date, workouts, level) VALUES ($1, NOW(), $2, $3)',
      [user_id, JSON.stringify(workoutPlan), level || 'beginner']
    );
    
    res.json({ workoutPlan });
  } catch (e) {
    res.status(500).json({ error: e.message });
  }
});

// === PROGRESS ===
app.get('/progress', async (req, res) => {
  const { user_id } = req.query;
  const result = await pool.query(
    'SELECT * FROM progress WHERE user_id = $1 ORDER BY date DESC LIMIT 30',
    [user_id]
  );
  res.json(result.rows);
});

app.post('/progress', async (req, res) => {
  const { user_id, weight, waist, hips, chest } = req.body;
  await pool.query(
    'INSERT INTO progress (user_id, date, weight, waist, hips, chest) VALUES ($1, NOW(), $2, $3, $4, $5)',
    [user_id, weight, waist, hips, chest]
  );
  res.json({ ok: true });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`AI Coach API running on port ${PORT}`));
