# AI Coach — Спецификация

## 1. Концепция

Приложение "2 в 1": AI-диетолог + AI-тренер. Пользователь вводит данные о себе, AI генерирует план питания и тренировок.

## 2. Функции

### Регистрация
- Вход по номеру телефона (SMS код)
- Анкета: имя, возраст, пол, рост, вес, цели

### AI Диетолог
- Генерация плана питания на неделю
- Учёт калорий, БЖУ
- Предпочтения (веган, без лактозы и т.д.)
- Список продуктов

### AI Тренер
- Генерация программы тренировок
- Уровень (начинающий/средний/продвинутый)
- Оборудование (гантели, турник, зал)
- Видео-ссылки на упражнения

### Трекинг
- Ежедневный ввод веса
- Замеры (талия, бёдра, грудь)
- Фото прогресс

## 3. База данных (SQL)

```sql
-- Пользователи
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    phone VARCHAR(20) UNIQUE,
    name VARCHAR(100),
    age INTEGER,
    gender VARCHAR(10),
    height INTEGER,
    weight DECIMAL(5,2),
    goal VARCHAR(20), -- 'lose_weight', 'gain_muscle', 'maintain'
    activity_level VARCHAR(20), -- 'low', 'medium', 'high'
    dietary_restrictions TEXT[],
    created_at TIMESTAMP DEFAULT NOW()
);

-- Планы питания
CREATE TABLE meal_plans (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    week_date DATE,
    meals JSONB, -- {breakfast: [], lunch: [], dinner: [], snack: []}
    total_calories INTEGER,
    proteins INTEGER,
    fats INTEGER,
    carbohydrates INTEGER,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Планы тренировок
CREATE TABLE workout_plans (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    week_date DATE,
    workouts JSONB, -- {day1: {exercises: [], duration: 45}}
    level VARCHAR(20),
    created_at TIMESTAMP DEFAULT NOW()
);

-- Прогресс
CREATE TABLE progress (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    date DATE,
    weight DECIMAL(5,2),
    waist DECIMAL(5,2),
    hips DECIMAL(5,2),
    chest DECIMAL(5,2),
    created_at TIMESTAMP DEFAULT NOW()
);
```

## 4. AI Промпт для Gemini

### Диетолог
```
Ты — профессиональный диетолог-нутрициолог.
Составь недельный план питания для пользователя:

Данные пользователя:
- Цель: {goal}
- Калории в день: {calories}
- Предпочтения: {restrictions}

Составь план на 7 дней (понедельник-воскресенье):
Для каждого дня укажи:
- Завтрак (блюдо, калории, БЖУ)
- Обед 
- Ужин
- Перекусы

Ответь в JSON формате:
{
  "monday": {"breakfast": {...}, "lunch": {...}, "dinner": {...}, "snacks": [...]},
  ...
}
```

### Тренер
```
Ты — профессиональный фитнес-тренер.
Составь недельную программу тренировок:

Данные пользователя:
- Уровень: {level}
- Оборудование: {equipment}
- Цель: {goal}

Составь план на 7 дней (понедельник-воскресенье):
Для каждого дня укажи:
- Название тренировки
- Упражнения (название, подходы, повторения)
- Продолжительность

Ответь в JSON формате.
```

## 5. API Endpoints

```
POST /auth/send-code    # Отправить SMS
POST /auth/verify       # Проверить код
GET  /user              # Профиль
PUT  /user              # Обновить анкету

POST /ai/meal-plan      # Сгенерировать план питания
POST /ai/workout-plan   # Сгенерировать план тренировок

GET  /progress          # История прогресса
POST /progress          # Добавить замер
```

## 6. Стоимость

| Статья | Цена |
|--------|------|
| API Gemini | Бесплатно (1M токенов/день) |
| SMS (Tele2) | ~1₽/SMS |
| Сервер | ~300₽/мес |

**Себестоимость PRO:** 0₽ + SMS
**Наценка:** 299₽ — чистая прибыль!
