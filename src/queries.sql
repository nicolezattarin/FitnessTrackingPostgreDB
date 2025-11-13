-- Queries example for Fitness Tracking App

/**************************************************************************
                            SELECT QUERIES
**************************************************************************/
-- 1. Get all trainers with more than 5 years of experience
SELECT * FROM trainers
WHERE experience_years > 5;
/* 
 trainer_id |                  bio                   | experience_years |  specialization   | hourly_rate 
------------+----------------------------------------+------------------+-------------------+-------------
          1 | Strength coach with 8 years experience |                8 | Strength Training |       45.00
(1 row)
*/

-- 2. Get all clients aiming to 'Build muscle'
SELECT * FROM clients
WHERE goal = 'Build muscle';

/* 
 client_id |     goal     | height_cm | weight_kg | membership_start 
-----------+--------------+-----------+-----------+------------------
         4 | Build muscle |       180 |        82 | 2025-11-13
(1 row)
*/

-- 3. List all workouts created by trainer with ID 1
SELECT * FROM workouts
WHERE created_by = 1;

/* 
 workout_id | created_by |       title        |        description        |  difficulty  | duration_minutes 
------------+------------+--------------------+---------------------------+--------------+------------------
          1 |          1 | Full Body Strength | Complete strength routine | intermediate |               50
(1 row)
*/

/**************************************************************************
                            JOIN QUERIES
**************************************************************************/
--1. Get all exercises in the 'Full Body Strength' workout
SELECT e.*
FROM exercises e
JOIN workout_exercises we ON e.exercise_id = we.exercise_id
JOIN workouts w ON we.workout_id = w.workout_id
WHERE w.title = 'Full Body Strength';

/* 
 exercise_id |   name   | muscle_group | equipment |                 instructions                 
-------------+----------+--------------+-----------+----------------------------------------------
           1 | Push-Up  | Chest        | None      | Keep your back straight and lower your body.
           2 | Squat    | Legs         | None      | Keep feet shoulder-width apart, bend knees.
           3 | Deadlift | Back         | Barbell   | Lift with your legs, not your back.
(3 rows)
*/

--2. Trainer → Sessions → Clients
SELECT t.trainer_id, t.bio, s.session_date, c.client_id, c.goal
FROM trainers t
JOIN sessions s ON t.trainer_id = s.trainer_id
JOIN clients c ON s.client_id = c.client_id
WHERE t.trainer_id = 1;


/* 
 trainer_id |                  bio                   |    session_date     | client_id |     goal     
------------+----------------------------------------+---------------------+-----------+--------------
          1 | Strength coach with 8 years experience | 2025-01-15 10:00:00 |         3 | Lose weight
          1 | Strength coach with 8 years experience | 2025-01-16 14:00:00 |         4 | Build muscle
(2 rows)
*/

/**************************************************************************
                          AGGREGATE QUERIES
**************************************************************************/
-- 1. Average rating of sessions for trainer with ID 1
SELECT AVG(rating) AS average_rating
FROM sessions
WHERE trainer_id = 1 AND rating IS NOT NULL;    
/* 
   average_rating   
--------------------
 4.5000000000000000
(1 row)
*/

-- 2. Total number of clients for each trainer
SELECT t.trainer_id, COUNT(DISTINCT s.client_id) AS total_clients
FROM trainers t
LEFT JOIN sessions s ON t.trainer_id = s.trainer_id
GROUP BY t.trainer_id;
/* 
 trainer_id | total_clients 
------------+---------------
          1 |             2
          2 |             1
(2 rows)
*/

/**************************************************************************
                        Window Functions
**************************************************************************/

-- 1. Rank trainers by number of completed sessions
SELECT t.trainer_id, COUNT(s.session_id) AS completed_sessions,
       RANK() OVER (ORDER BY COUNT(s.session_id) DESC) AS rank
FROM trainers t
LEFT JOIN sessions s ON t.trainer_id = s.trainer_id AND s.status = 'completed'
GROUP BY t.trainer_id;

/* 
 trainer_id | completed_sessions | rank 
------------+--------------------+------
          1 |                  2 |    1
          2 |                  0 |    2
(2 rows)
*/

-- 2. Weight change over time (progress logs)
SELECT client_id, date, weight_kg,
       weight_kg - LAG(weight_kg) OVER (PARTITION BY client_id ORDER BY date) AS weight_change
FROM progress_logs
ORDER BY client_id, date;

/* 
 client_id |    date    | weight_kg | weight_change 
-----------+------------+-----------+---------------
         3 | 2025-01-01 |     72.00 |              
         3 | 2025-01-15 |     70.80 |         -1.20
         4 | 2025-01-01 |     82.00 |              
         4 | 2025-01-16 |     83.00 |          1.00
(4 rows)
*/

