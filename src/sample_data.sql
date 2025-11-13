-- ==========================================
-- SAMPLE DATA FOR FITNESS TRACKING APP
-- ==========================================

-- ---------- USERS ----------
INSERT INTO users (full_name, email, password_hash, role, gender, date_of_birth)
VALUES
('Alice Roberts',  'alice@example.com',  'hash1', 'trainer', 'female', '1990-05-12'),
('John Carter',    'john@example.com',   'hash2', 'trainer', 'male',   '1986-11-03'),
('Emily Brown',    'emily@example.com',  'hash3', 'client',  'female', '1995-08-19'),
('Michael Smith',  'michael@example.com','hash4', 'client',  'male',   '1992-02-10'),
('Admin User',     'admin@example.com',  'hash5', 'admin',   NULL,    NULL);

-- ---------- TRAINERS ----------
INSERT INTO trainers (trainer_id, bio, experience_years, specialization, hourly_rate)
VALUES
(1, 'Strength coach with 8 years experience', 8, 'Strength Training', 45.00),
(2, 'Cardio & HIIT expert', 5, 'HIIT', 40.00);

-- ---------- CLIENTS ----------
INSERT INTO clients (client_id, goal, height_cm, weight_kg)
VALUES
(3, 'Lose weight', 165, 72),
(4, 'Build muscle', 180, 82);

-- ---------- EXERCISES ----------
INSERT INTO exercises (name, muscle_group, equipment, instructions)
VALUES
('Push-Up', 'Chest', 'None', 'Keep your back straight and lower your body.'),
('Squat', 'Legs', 'None', 'Keep feet shoulder-width apart, bend knees.'),
('Deadlift', 'Back', 'Barbell', 'Lift with your legs, not your back.'),
('Plank', 'Core', 'None', 'Maintain a straight line from head to feet.'),
('Bench Press', 'Chest', 'Barbell', 'Lower bar to chest and push upward.');

-- ---------- WORKOUTS ----------
INSERT INTO workouts (created_by, title, description, difficulty, duration_minutes)
VALUES
(1, 'Full Body Strength', 'Complete strength routine', 'intermediate', 50),
(2, 'HIIT Fat Burn', 'High intensity intervals', 'beginner', 30);

-- ---------- WORKOUT_EXERCISES ----------
INSERT INTO workout_exercises (workout_id, exercise_id, sets, reps, rest_seconds)
VALUES
(1, 1, 4, 12, 60),  -- Full Body: Push-ups
(1, 2, 4, 10, 90),  -- Full Body: Squats
(1, 3, 3, 8, 120),  -- Full Body: Deadlifts
(2, 4, 5, 45, 30),  -- HIIT: Plank
(2, 1, 5, 20, 20);  -- HIIT: Push-ups

-- ---------- SESSIONS ----------
INSERT INTO sessions (trainer_id, client_id, session_date, duration_minutes, status, notes, rating)
VALUES
(1, 3, '2025-01-15 10:00:00', 60, 'completed', 'Great improvement', 5),
(1, 4, '2025-01-16 14:00:00', 60, 'completed', 'Good posture work', 4),
(2, 3, '2025-01-18 09:00:00', 45, 'scheduled', NULL, NULL);

-- ---------- PROGRESS_LOGS ----------
INSERT INTO progress_logs (client_id, date, weight_kg, body_fat_percent, notes)
VALUES
(3, '2025-01-01', 72, 28.5, 'Starting point'),
(3, '2025-01-15', 70.8, 27.9, 'Lost some weight'),
(4, '2025-01-01', 82, 22.1, 'Initial assessment'),
(4, '2025-01-16', 83, 21.8, 'Gained muscle mass');

-- ---------- PAYMENTS ----------
INSERT INTO payments (session_id, client_id, amount, status)
VALUES
(1, 3, 45.00, 'completed'),
(2, 4, 45.00, 'completed'),
(3, 3, 40.00, 'pending');
