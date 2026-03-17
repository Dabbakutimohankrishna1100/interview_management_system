# InterviewOS — Full Stack Interview Management System

## Project Structure

```
ims/
├── database/
│   └── schema.sql          ← PostgreSQL schema + seed data
├── backend/
│   ├── server.js           ← Express app entry point
│   ├── db.js               ← PostgreSQL connection pool
│   ├── package.json
│   ├── .env.example        ← Copy to .env and fill in values
│   ├── middleware/
│   │   └── auth.js         ← JWT auth middleware
│   └── routes/
│       ├── auth.js         ← Login / Register
│       ├── employees.js    ← Employee CRUD
│       ├── interviews.js   ← Full interview wizard endpoint
│       └── others.js       ← Scores, Feedback, Interviewers, Notifications, Media, Analytics
└── frontend/
    └── index.html          ← Complete SPA (no framework, no build step)
```

---

## Setup in 5 Steps

### Step 1 — Install PostgreSQL
Download from https://postgresql.org/download
Default user: `postgres`, choose a password you'll remember.

### Step 2 — Create the Database
```bash
psql -U postgres
CREATE DATABASE interviewos;
\q
```

Then run the schema:
```bash
psql -U postgres -d interviewos -f database/schema.sql
```

### Step 3 — Configure Backend
```bash
cd backend
cp .env.example .env
```

Edit `.env`:
```
DB_HOST=localhost
DB_PORT=5432
DB_NAME=interviewos
DB_USER=postgres
DB_PASSWORD=your_actual_password
JWT_SECRET=any_long_random_string_here
PORT=5000
FRONTEND_URL=http://localhost:5173
```

### Step 4 — Start Backend
```bash
cd backend
npm install
npm run dev
```

You should see:
```
✅ DB connected
🚀 InterviewOS API running on http://localhost:5000
```

Test it: open http://localhost:5000/api/health

### Step 5 — Open Frontend
Open `frontend/index.html` directly in Chrome, OR serve it:
```bash
cd frontend
npx serve .
# Open http://localhost:3000
```

Login with: `admin@interviewos.app` / `admin123`

---

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | /api/auth/login | Login |
| POST | /api/auth/register | Register user |
| GET | /api/employees | List employees |
| POST | /api/employees | Create employee |
| GET | /api/interviews | List interviews |
| POST | /api/interviews | Create full interview (wizard) |
| PUT | /api/interviews/:id | Update/cancel interview |
| GET | /api/interviewers | List interviewers |
| GET | /api/scores?interview_id= | Get scores |
| POST | /api/scores | Submit scores |
| GET | /api/feedback/:id | Get feedback |
| POST | /api/feedback | Submit feedback |
| GET | /api/notifications | Notification log |
| GET | /api/media | All media sessions |
| POST | /api/media/:id/join | Join a session |
| GET | /api/analytics/dashboard | Dashboard stats |
| GET | /api/health | Health check |

---

## Tech Stack

- **Frontend**: Vanilla JS SPA, no framework, no build step
- **Backend**: Node.js + Express
- **Database**: PostgreSQL 15+
- **Auth**: JWT + bcrypt
- **Styling**: CSS variables, DM Sans font
