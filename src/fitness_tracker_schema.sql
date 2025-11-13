-- ================================
-- Fitness Tracking App Schema
-- PostgreSQL 16+
-- ================================

-- IMPORTANT:
-- Do NOT drop/create the database here.
-- Run these manually in psql:
--   DROP DATABASE IF EXISTS fitness_tracker;
--   CREATE DATABASE fitness_tracker;

-- After connecting to fitness_tracker, run THIS file.

-- Drop schema if it exists
DROP SCHEMA IF EXISTS fitness_tracker_schema CASCADE;

-- Create schema
CREATE SCHEMA fitness_tracker_schema;

-- Set default schema for all operations
SET search_path TO fitness_tracker_schema;

/**************************************************************************
    * ENUM TYPES
**************************************************************************/

CREATE TYPE user_role AS ENUM ('trainer', 'client', 'admin');
CREATE TYPE session_status AS ENUM ('scheduled', 'completed', 'cancelled');
CREATE TYPE workout_difficulty AS ENUM ('beginner', 'intermediate', 'advanced');
CREATE TYPE payment_status AS ENUM ('pending', 'completed', 'failed');


/**************************************************************************
                            TABLES DEFINITION
**************************************************************************/

-- ---------- USERS ----------
CREATE TABLE users (
    user_id         SERIAL PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,
    role            user_role NOT NULL,
    gender          VARCHAR(10),
    date_of_birth   DATE,
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------- TRAINERS ----------
CREATE TABLE trainers (
    trainer_id          INT PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
    bio                 TEXT,
    experience_years    INT CHECK (experience_years >= 0),
    specialization      VARCHAR(100),
    hourly_rate         NUMERIC(6,2)
);

-- ---------- CLIENTS ----------
CREATE TABLE clients (
    client_id           INT PRIMARY KEY REFERENCES users(user_id) ON DELETE CASCADE,
    goal                VARCHAR(100),
    height_cm           INT,
    weight_kg           INT,
    membership_start    DATE NOT NULL DEFAULT CURRENT_DATE
);

-- ---------- SESSIONS ----------
CREATE TABLE sessions (
    session_id          SERIAL PRIMARY KEY,
    trainer_id          INT REFERENCES trainers(trainer_id) ON DELETE SET NULL,
    client_id           INT REFERENCES clients(client_id) ON DELETE SET NULL,
    session_date        TIMESTAMP NOT NULL,
    duration_minutes    INT NOT NULL CHECK (duration_minutes > 0),
    status              session_status NOT NULL DEFAULT 'scheduled',
    notes               TEXT,
    rating              INT CHECK (rating BETWEEN 1 AND 5)
);

-- ---------- WORKOUTS ----------
CREATE TABLE workouts (
    workout_id          SERIAL PRIMARY KEY,
    created_by          INT REFERENCES trainers(trainer_id) ON DELETE SET NULL,
    title               VARCHAR(100) NOT NULL,
    description         TEXT,
    difficulty          workout_difficulty,
    duration_minutes    INT
);

-- ---------- EXERCISES ----------
CREATE TABLE exercises (
    exercise_id         SERIAL PRIMARY KEY,
    name                VARCHAR(100) NOT NULL,
    muscle_group        VARCHAR(50),
    equipment           VARCHAR(100),
    instructions        TEXT
);

-- ---------- WORKOUT_EXERCISES (M:N) ----------
CREATE TABLE workout_exercises (
    workout_id      INT NOT NULL REFERENCES workouts(workout_id) ON DELETE CASCADE,
    exercise_id     INT NOT NULL REFERENCES exercises(exercise_id) ON DELETE CASCADE,
    sets            INT NOT NULL CHECK (sets > 0),
    reps            INT NOT NULL CHECK (reps > 0),
    rest_seconds    INT NOT NULL CHECK (rest_seconds >= 0),
    PRIMARY KEY (workout_id, exercise_id)
);

-- ---------- PROGRESS_LOGS ----------
CREATE TABLE progress_logs (
    log_id          SERIAL PRIMARY KEY,
    client_id       INT NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    date            DATE NOT NULL DEFAULT CURRENT_DATE,
    weight_kg       NUMERIC(5,2),
    body_fat_percent NUMERIC(5,2),
    notes           TEXT
);

-- ---------- PAYMENTS ----------
CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    session_id      INT REFERENCES sessions(session_id) ON DELETE SET NULL,
    client_id       INT REFERENCES clients(client_id) ON DELETE SET NULL,
    amount          NUMERIC(8,2) NOT NULL CHECK (amount >= 0),
    payment_date    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status          payment_status NOT NULL DEFAULT 'pending'
);

-- ---------- INDEXES ----------
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_sessions_trainer_id ON sessions(trainer_id);
CREATE INDEX idx_sessions_client_id ON sessions(client_id);
CREATE INDEX idx_sessions_session_date ON sessions(session_date);
CREATE INDEX idx_progress_logs_client_id ON progress_logs(client_id);
CREATE INDEX idx_payments_client_id ON payments(client_id);
CREATE INDEX idx_payments_status ON payments(status);
