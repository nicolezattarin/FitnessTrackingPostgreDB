# 📘 SQL Cheat Sheet (PostgreSQL)

A practical SQL cheat sheet tailored for day-to-day querying in PostgreSQL, including examples from the Fitness Tracker database.

---

## 🟦 1. Basic SELECT

```sql
SELECT * FROM table_name;
SELECT column1, column2 FROM table_name;
SELECT DISTINCT column FROM table_name;
```

---

## 🟩 2. Filtering (WHERE Clause)

```sql
SELECT * FROM users WHERE role = 'trainer';
SELECT * FROM sessions WHERE status = 'completed';
SELECT * FROM clients WHERE weight_kg > 80;
```

Operators:

```
=   <>   >   >=   <   <=
AND   OR   NOT
IN   NOT IN
BETWEEN
LIKE   ILIKE
```

---

## 🟧 3. Sorting & Limiting

```sql
SELECT * FROM clients ORDER BY weight_kg DESC;
SELECT * FROM users ORDER BY created_at DESC LIMIT 10;
```

---

## 🟥 4. Aggregations

```sql
SELECT COUNT(*) FROM clients;
SELECT AVG(rating) FROM sessions;
SELECT SUM(amount) FROM payments;
SELECT MAX(weight_kg) FROM progress_logs;
```

Grouping:

```sql
SELECT trainer_id, AVG(rating)
FROM sessions
GROUP BY trainer_id;
```

Filtering groups:

```sql
HAVING AVG(rating) > 4.5;
```

---

## 🟦 5. JOINs

### INNER JOIN

```sql
SELECT s.session_id, u.full_name AS trainer
FROM sessions s
JOIN users u ON u.user_id = s.trainer_id;
```

### LEFT JOIN

```sql
SELECT u.full_name, s.session_id
FROM users u
LEFT JOIN sessions s ON s.client_id = u.user_id;
```

### MANY-TO-MANY (workouts ↔ exercises)

```sql
SELECT w.title, e.name AS exercise
FROM workout_exercises we
JOIN workouts w ON w.workout_id = we.workout_id
JOIN exercises e ON e.exercise_id = we.exercise_id;
```

---

## 🟩 6. INSERT

```sql
INSERT INTO users (full_name, email, password_hash, role)
VALUES ('John Doe', 'john@example.com', 'hash', 'client');
```

Multiple rows:

```sql
INSERT INTO exercises (name, muscle_group)
VALUES 
('Squat', 'Legs'),
('Deadlift', 'Back'),
('Bench Press', 'Chest');
```

---

## 🟨 7. UPDATE

```sql
UPDATE clients
SET goal = 'Gain muscle'
WHERE client_id = 3;
```

---

## 🟫 8. DELETE

```sql
DELETE FROM sessions WHERE status = 'cancelled';
```

⚠ **Warning**: Deletes are permanent.

---

## 🟪 9. Window Functions

### Weight change over time

```sql
SELECT client_id,
       date,
       weight_kg,
       weight_kg - LAG(weight_kg) OVER (PARTITION BY client_id ORDER BY date)
           AS weight_change
FROM progress_logs;
```

### Ranking trainers

```sql
SELECT trainer_id,
       AVG(rating) AS avg_rating,
       RANK() OVER (ORDER BY AVG(rating) DESC) AS rank
FROM sessions
GROUP BY trainer_id;
```

---

## 🟧 10. Subqueries

```sql
SELECT full_name
FROM users
WHERE user_id IN (
    SELECT trainer_id
    FROM trainers
    WHERE experience_years > 5
);
```

---

## 🟥 11. EXISTS / NOT EXISTS

### Clients with no cancelled sessions

```sql
SELECT client_id
FROM clients c
WHERE NOT EXISTS (
    SELECT 1
    FROM sessions s
    WHERE s.client_id = c.client_id
      AND s.status = 'cancelled'
);
```

---

## 🟦 12. CASE Expressions

```sql
SELECT full_name,
       CASE
           WHEN weight_kg < 60 THEN 'Underweight'
           WHEN weight_kg BETWEEN 60 AND 80 THEN 'Normal'
           ELSE 'Overweight'
       END AS category
FROM clients;
```

---

## 🟩 13. Table Management (DDL)

### Create a table

```sql
CREATE TABLE example (
    id SERIAL PRIMARY KEY,
    name TEXT
);
```

### Add a column

```sql
ALTER TABLE users ADD COLUMN phone VARCHAR(20);
```

### Drop a column

```sql
ALTER TABLE users DROP COLUMN phone;
```

---

## 🟧 14. Indexing (Performance)

```sql
CREATE INDEX idx_sessions_date ON sessions(session_date);
CREATE INDEX idx_clients_goal ON clients(goal);
```

---

## 🟫 15. Useful psql Commands

| Command       | Description         |
| ------------- | ------------------- |
| `\dt`         | List tables         |
| `\dn`         | List schemas        |
| `\d table`    | Describe table      |
| `\du`         | List roles          |
| `\l`          | List databases      |
| `\c dbname`   | Connect to database |
| `\i file.sql` | Execute SQL file    |
| `\q`          | Quit psql           |

---
