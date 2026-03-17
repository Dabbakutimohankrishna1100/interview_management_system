-- ============================================================
--  InterviewOS — PostgreSQL Database Schema v1.0
-- ============================================================

DROP TABLE IF EXISTS media_sessions        CASCADE;
DROP TABLE IF EXISTS notifications         CASCADE;
DROP TABLE IF EXISTS feedback              CASCADE;
DROP TABLE IF EXISTS scores                CASCADE;
DROP TABLE IF EXISTS interview_interviewers CASCADE;
DROP TABLE IF EXISTS interviews            CASCADE;
DROP TABLE IF EXISTS interviewers          CASCADE;
DROP TABLE IF EXISTS employees             CASCADE;
DROP TABLE IF EXISTS users                 CASCADE;
DROP TYPE IF EXISTS interview_type_enum    CASCADE;
DROP TYPE IF EXISTS interview_status_enum  CASCADE;
DROP TYPE IF EXISTS session_status_enum    CASCADE;
DROP TYPE IF EXISTS notif_status_enum      CASCADE;
DROP TYPE IF EXISTS recommendation_enum    CASCADE;

-- ENUMS
CREATE TYPE interview_type_enum   AS ENUM ('RND','Mock','Communication');
CREATE TYPE interview_status_enum AS ENUM ('Scheduled','Completed','Cancelled');
CREATE TYPE session_status_enum   AS ENUM ('Waiting','Live','Ended');
CREATE TYPE notif_status_enum     AS ENUM ('Pending','Sent','Failed');
CREATE TYPE recommendation_enum   AS ENUM ('Strongly Recommend','Recommend','Neutral','Do Not Recommend');

-- USERS
CREATE TABLE users (
  user_id    SERIAL      PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(150) NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,
  role       VARCHAR(30)  NOT NULL DEFAULT 'hr_admin',
  created_at TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- EMPLOYEES
CREATE TABLE employees (
  emp_id     VARCHAR(20)  PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  technology VARCHAR(50)  NOT NULL,
  cohort     VARCHAR(30)  NOT NULL,
  email      VARCHAR(150),
  department VARCHAR(100),
  manager    VARCHAR(100),
  experience VARCHAR(30),
  location   VARCHAR(50),
  created_at TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- INTERVIEWERS
CREATE TABLE interviewers (
  interviewer_id SERIAL      PRIMARY KEY,
  name           VARCHAR(100) NOT NULL,
  technology     VARCHAR(50)  NOT NULL,
  email          VARCHAR(150),
  created_at     TIMESTAMP    NOT NULL DEFAULT NOW()
);

-- INTERVIEWS
CREATE TABLE interviews (
  interview_id   SERIAL                NOT NULL,
  emp_id         VARCHAR(20)           NOT NULL REFERENCES employees(emp_id) ON DELETE CASCADE,
  interview_type interview_type_enum   NOT NULL,
  scheduled_date DATE                  NOT NULL,
  time_slot      TIME                  NOT NULL,
  duration_mins  INTEGER               NOT NULL DEFAULT 60,
  mode           VARCHAR(30)           NOT NULL DEFAULT 'Video Call',
  platform       VARCHAR(100),
  priority       VARCHAR(20)           NOT NULL DEFAULT 'Normal',
  status         interview_status_enum NOT NULL DEFAULT 'Scheduled',
  created_by     INTEGER               REFERENCES users(user_id),
  created_at     TIMESTAMP             NOT NULL DEFAULT NOW(),
  PRIMARY KEY (interview_id)
);

-- JUNCTION: interview <-> interviewers
CREATE TABLE interview_interviewers (
  interview_id   INTEGER NOT NULL REFERENCES interviews(interview_id)  ON DELETE CASCADE,
  interviewer_id INTEGER NOT NULL REFERENCES interviewers(interviewer_id) ON DELETE CASCADE,
  PRIMARY KEY (interview_id, interviewer_id)
);

-- SCORES
CREATE TABLE scores (
  score_id     SERIAL               NOT NULL,
  interview_id INTEGER              NOT NULL REFERENCES interviews(interview_id) ON DELETE CASCADE,
  score_type   interview_type_enum  NOT NULL,
  tech_score   DECIMAL(4,1) CHECK (tech_score  BETWEEN 0 AND 10),
  comm_score   DECIMAL(4,1) CHECK (comm_score  BETWEEN 0 AND 10),
  sub_score_1  DECIMAL(4,1) CHECK (sub_score_1 BETWEEN 0 AND 10),
  sub_score_2  DECIMAL(4,1) CHECK (sub_score_2 BETWEEN 0 AND 10),
  sub_score_3  DECIMAL(4,1) CHECK (sub_score_3 BETWEEN 0 AND 10),
  sub_score_4  DECIMAL(4,1) CHECK (sub_score_4 BETWEEN 0 AND 10),
  created_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
  PRIMARY KEY (score_id),
  UNIQUE (interview_id, score_type)
);

-- FEEDBACK
CREATE TABLE feedback (
  feedback_id      SERIAL              NOT NULL,
  interview_id     INTEGER             NOT NULL REFERENCES interviews(interview_id) ON DELETE CASCADE UNIQUE,
  technical_fb     TEXT,
  communication_fb TEXT,
  overall_remarks  TEXT,
  recommendation   recommendation_enum,
  next_round       VARCHAR(50),
  created_at       TIMESTAMP           NOT NULL DEFAULT NOW(),
  PRIMARY KEY (feedback_id)
);

-- NOTIFICATIONS
CREATE TABLE notifications (
  notif_id        SERIAL            NOT NULL,
  interview_id    INTEGER           NOT NULL REFERENCES interviews(interview_id) ON DELETE CASCADE,
  recipient       VARCHAR(100)      NOT NULL,
  recipient_email VARCHAR(150),
  message         TEXT              NOT NULL,
  notif_type      VARCHAR(50)       NOT NULL DEFAULT 'schedule',
  status          notif_status_enum NOT NULL DEFAULT 'Pending',
  sent_at         TIMESTAMP,
  created_at      TIMESTAMP         NOT NULL DEFAULT NOW(),
  PRIMARY KEY (notif_id)
);

-- MEDIA SESSIONS
CREATE TABLE media_sessions (
  session_id        SERIAL             NOT NULL,
  interview_id      INTEGER            NOT NULL REFERENCES interviews(interview_id) ON DELETE CASCADE UNIQUE,
  concurrent_access BOOLEAN            NOT NULL DEFAULT TRUE,
  video_access      VARCHAR(30)        NOT NULL DEFAULT 'All participants',
  recording_enabled BOOLEAN            NOT NULL DEFAULT TRUE,
  screen_share      VARCHAR(30)        NOT NULL DEFAULT 'All can share',
  chat_access       VARCHAR(30)        NOT NULL DEFAULT 'All participants',
  join_limit        INTEGER,
  auto_record       BOOLEAN            NOT NULL DEFAULT TRUE,
  status            session_status_enum NOT NULL DEFAULT 'Waiting',
  participant_count INTEGER            NOT NULL DEFAULT 0,
  started_at        TIMESTAMP,
  ended_at          TIMESTAMP,
  created_at        TIMESTAMP          NOT NULL DEFAULT NOW(),
  PRIMARY KEY (session_id)
);

-- INDEXES
CREATE INDEX idx_interviews_emp_id ON interviews(emp_id);
CREATE INDEX idx_interviews_status ON interviews(status);
CREATE INDEX idx_interviews_type   ON interviews(interview_type);
CREATE INDEX idx_interviews_date   ON interviews(scheduled_date);
CREATE INDEX idx_scores_interview  ON scores(interview_id);
CREATE INDEX idx_notifs_interview  ON notifications(interview_id);

-- ── SEED DATA ────────────────────────────────────────────────

INSERT INTO users (name,email,password,role) VALUES
('Admin User','admin@interviewos.com','$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMaJqzEb9C2Gj0e5zF8N1mP4Ky','hr_admin');

INSERT INTO interviewers (name,technology,email) VALUES
('Rahul Sharma','React',   'rahul@company.com'),
('Priya Nair',  'Python',  'priya@company.com'),
('Amit Desai',  'Node.js', 'amit@company.com'),
('Sneha Kumar', 'Java',    'sneha@company.com'),
('Vikram Rao',  'DevOps',  'vikram@company.com'),
('Divya Menon', 'Flutter', 'divya@company.com'),
('Kiran Sharma','Go',      'kiran@company.com'),
('Anita Rao',   'Angular', 'anita@company.com');

INSERT INTO employees (emp_id,name,technology,cohort,email,department) VALUES
('EMP-101','Arjun Mehta', 'React',   'Batch 2025-A','arjun@co.com', 'Engineering'),
('EMP-102','Sneha Iyer',  'Python',  'Batch 2025-B','sneha@co.com', 'Data Science'),
('EMP-103','Rohan Desai', 'Node.js', 'Batch 2026-A','rohan@co.com', 'Backend'),
('EMP-104','Priya Nair',  'Java',    'Batch 2025-A','priya2@co.com','Engineering'),
('EMP-105','Kavya Rao',   'Flutter', 'Batch 2025-B','kavya@co.com', 'Mobile'),
('EMP-106','Vikram Singh','DevOps',  'Batch 2026-A','vikram2@co.com','Infrastructure'),
('EMP-107','Meera Joshi', 'Angular', 'Batch 2025-A','meera@co.com', 'Frontend');

INSERT INTO interviews (emp_id,interview_type,scheduled_date,time_slot,duration_mins,mode,status) VALUES
('EMP-101','RND',          '2026-03-17','10:00',60,'Video Call','Completed'),
('EMP-102','Mock',         '2026-03-17','12:30',45,'Video Call','Scheduled'),
('EMP-103','Communication','2026-03-18','09:00',60,'In-Person', 'Scheduled'),
('EMP-104','RND',          '2026-03-18','14:00',60,'Video Call','Scheduled'),
('EMP-105','Mock',         '2026-03-19','11:00',45,'Phone',     'Cancelled'),
('EMP-106','RND',          '2026-03-19','15:00',90,'Video Call','Scheduled'),
('EMP-107','Communication','2026-03-20','10:30',60,'Video Call','Completed');

INSERT INTO interview_interviewers VALUES
(1,1),(1,2),(2,3),(3,4),(4,5),(5,1),(6,6),(6,7),(7,8);

INSERT INTO scores (interview_id,score_type,tech_score,comm_score,sub_score_1,sub_score_2,sub_score_3,sub_score_4) VALUES
(1,'RND',           8.5,7.9,8.0,9.0,8.5,8.5),
(1,'Mock',          7.2,6.8,7.0,7.5,7.0,7.2),
(1,'Communication', 8.0,7.5,8.0,7.8,8.2,7.8),
(7,'Communication', 7.5,8.2,7.8,8.0,8.5,8.0);

INSERT INTO feedback (interview_id,technical_fb,communication_fb,recommendation,next_round) VALUES
(1,'Strong React knowledge. Clean code. Solved all problems.','Articulate and confident.','Strongly Recommend','HR Round'),
(7,'Good Angular fundamentals.','Excellent verbal communication.','Recommend','Manager Round');

INSERT INTO notifications (interview_id,recipient,message,notif_type,status,sent_at) VALUES
(1,'Candidate',  'RND interview scheduled for Mar 17 at 10:00 AM', 'schedule','Sent',NOW()-INTERVAL '2 days'),
(1,'Interviewer','You are assigned to interview Arjun Mehta',       'schedule','Sent',NOW()-INTERVAL '2 days'),
(1,'HR Team',    'Result: Arjun Mehta — Passed (Score: 8.2)',       'result',  'Sent',NOW()-INTERVAL '2 days'),
(2,'Candidate',  'Mock interview scheduled for Mar 17 at 12:30 PM', 'schedule','Sent',NOW()-INTERVAL '1 day'),
(3,'Candidate',  'Communication interview scheduled for Mar 18',    'schedule','Pending',NULL);

INSERT INTO media_sessions (interview_id,concurrent_access,status,participant_count) VALUES
(1,TRUE,'Ended',  3),
(2,TRUE,'Waiting',1),
(3,TRUE,'Waiting',0),
(4,TRUE,'Waiting',0);
