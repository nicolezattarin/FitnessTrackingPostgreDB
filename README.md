# 🏋️‍♀️ Fitness Tracking App – PostgreSQL Schema

A normalized, production-ready PostgreSQL schema for a B2C fitness platform connecting trainers and clients.

## Features
- Role-based users (trainer/client/admin)
- Trainer–client session tracking
- Workout and exercise templates
- Client progress logs
- Integrated payments system

## ER Diagram
![ER Diagram](./diagrams/er_diagram.png)

## Quick Setup
```bash
psql -U postgres -f schema/fitness_tracker_schema.sql
```

## Entity-Relationship schema


```mermaid
erDiagram
    USERS {
        SERIAL user_id PK
        VARCHAR full_name
        VARCHAR email UNIQUE
        TEXT password_hash
        ENUM role
        VARCHAR gender
        DATE date_of_birth
        TIMESTAMP created_at
    }
    TRAINERS {
        INT trainer_id PK
        TEXT bio
        INT experience_years
        VARCHAR specialization
        NUMERIC hourly_rate
    }
    CLIENTS {
        INT client_id PK
        VARCHAR goal
        INT height_cm
        INT weight_kg
        DATE membership_start
    }
    SESSIONS {
        SERIAL session_id PK
        INT trainer_id FK
        INT client_id FK
        TIMESTAMP session_date
        INT duration_minutes
        ENUM status
        TEXT notes
        INT rating
    }
    WORKOUTS {
        SERIAL workout_id PK
        INT created_by FK
        VARCHAR title
        TEXT description
        ENUM difficulty
        INT duration_minutes
    }
    EXERCISES {
        SERIAL exercise_id PK
        VARCHAR name
        VARCHAR muscle_group
        VARCHAR equipment
        TEXT instructions
    }
    WORKOUT_EXERCISES {
        INT workout_id PK FK
        INT exercise_id PK FK
        INT sets
        INT reps
        INT rest_seconds
    }
    PROGRESS_LOGS {
        SERIAL log_id PK
        INT client_id FK
        DATE date
        NUMERIC weight_kg
        NUMERIC body_fat_percent
        TEXT notes
    }
    PAYMENTS {
        SERIAL payment_id PK
        INT session_id FK
        INT client_id FK
        NUMERIC amount
        TIMESTAMP payment_date
        ENUM status
    }

    USERS ||--|| TRAINERS : "1:1"
    USERS ||--|| CLIENTS : "1:1"
    TRAINERS ||--o{ SESSIONS : "1:N"
    CLIENTS ||--o{ SESSIONS : "1:N"
    WORKOUTS ||--o{ WORKOUT_EXERCISES : "1:N"
    EXERCISES ||--o{ WORKOUT_EXERCISES : "1:N"
    CLIENTS ||--o{ PROGRESS_LOGS : "1:N"
    SESSIONS ||--|| PAYMENTS : "1:1"
```

### Users Table 
All system users, with a role-based model for trainers, clients, and admins.

| Column        | Type                             | Constraints               | Description            |
| ------------- | -------------------------------- | ------------------------- | ---------------------- |
| user_id       | SERIAL                           | PK                        | Unique user identifier |
| full_name     | VARCHAR(100)                     | NOT NULL                  | User’s full name       |
| email         | VARCHAR(100)                     | UNIQUE NOT NULL           | Login email            |
| password_hash | TEXT                             | NOT NULL                  | Hashed password        |
| role          | ENUM('trainer','client','admin') | NOT NULL                  | User role              |
| gender        | VARCHAR(10)                      | NULL                      | Gender                 |
| date_of_birth | DATE                             | NULL                      | Optional birthdate     |
| created_at    | TIMESTAMP                        | DEFAULT CURRENT_TIMESTAMP | Account creation time  |

### Trainers Table
Details specific to users with the trainer role.

| Column           | Type         | Constraints                   | Description         |
| ---------------- | ------------ | ----------------------------- | ------------------- |
| trainer_id       | INT          | PK, FK → users.user_id        | Trainer reference   |
| bio              | TEXT         | NULL                          | Trainer biography   |
| experience_years | INT          | CHECK (experience_years >= 0) | Experience in years |
| specialization   | VARCHAR(100) | NULL                          | e.g. Strength, Yoga |
| hourly_rate      | NUMERIC(6,2) | NULL                          | Hourly charge       |


### Clients Table
Details specific to users with the client role.

| Column           | Type         | Constraints            | Description      |
| ---------------- | ------------ | ---------------------- | ---------------- |
| client_id        | INT          | PK, FK → users.user_id | Client reference |
| goal             | VARCHAR(100) | NULL                   | Fitness goal     |
| height_cm        | INT          | NULL                   | Height           |
| weight_kg        | INT          | NULL                   | Weight           |
| membership_start | DATE         | DEFAULT CURRENT_DATE   | Join date        |


### Sessions Table
Records scheduled and completed training sessions.


| Column           | Type                                      | Constraints                    | Description        |
| ---------------- | ----------------------------------------- | ------------------------------ | ------------------ |
| session_id       | SERIAL                                    | PK                             | Session ID         |
| trainer_id       | INT                                       | FK → trainers.trainer_id       | Assigned trainer   |
| client_id        | INT                                       | FK → clients.client_id         | Attending client   |
| session_date     | TIMESTAMP                                 | NOT NULL                       | Scheduled datetime |
| duration_minutes | INT                                       | CHECK (duration_minutes > 0)   | Duration           |
| status           | ENUM('scheduled','completed','cancelled') | DEFAULT 'scheduled'            | Session state      |
| notes            | TEXT                                      | NULL                           | Optional notes     |
| rating           | INT                                       | CHECK (rating BETWEEN 1 AND 5) | Client rating      |

### Workouts Table
Predefined workout templates authored by trainers.

| Column           | Type                                       | Constraints              | Description      |
| ---------------- | ------------------------------------------ | ------------------------ | ---------------- |
| workout_id       | SERIAL                                     | PK                       | Workout ID       |
| created_by       | INT                                        | FK → trainers.trainer_id | Creator trainer  |
| title            | VARCHAR(100)                               | NOT NULL                 | Workout title    |
| description      | TEXT                                       | NULL                     | Description      |
| difficulty       | ENUM('beginner','intermediate','advanced') | NULL                     | Difficulty level |
| duration_minutes | INT                                        | NULL                     | Typical length   |


### Exercises Table
Exercise library for workouts.

| Column       | Type         | Constraints | Description      |
| ------------ | ------------ | ----------- | ---------------- |
| exercise_id  | SERIAL       | PK          | Exercise ID      |
| name         | VARCHAR(100) | NOT NULL    | Exercise name    |
| muscle_group | VARCHAR(50)  | NULL        | Target muscle    |
| equipment    | VARCHAR(100) | NULL        | Needed equipment |
| instructions | TEXT         | NULL        | Exercise details |

### Workout_Exercises Table
Associative table linking workouts to exercises (many-to-many).

| Column       | Type | Constraints                    | Description    |
| ------------ | ---- | ------------------------------ | -------------- |
| workout_id   | INT  | PK, FK → workouts.workout_id   | Workout        |
| exercise_id  | INT  | PK, FK → exercises.exercise_id | Exercise       |
| sets         | INT  | CHECK (sets > 0)               | Number of sets |
| reps         | INT  | CHECK (reps > 0)               | Number of reps |
| rest_seconds | INT  | CHECK (rest_seconds >= 0)      | Rest time      |


### Progress_Logs Table
Tracks client progress over time.

| Column           | Type         | Constraints            | Description      |
| ---------------- | ------------ | ---------------------- | ---------------- |
| log_id           | SERIAL       | PK                     | Log ID           |
| client_id        | INT          | FK → clients.client_id | Client reference |
| date             | DATE         | DEFAULT CURRENT_DATE   | Record date      |
| weight_kg        | NUMERIC(5,2) | NULL                   | Current weight   |
| body_fat_percent | NUMERIC(5,2) | NULL                   | Body fat         |
| notes            | TEXT         | NULL                   | Optional notes   |

### Payments Table
Records payments made by clients for sessions or memberships.

| Column       | Type                                 | Constraints                  | Description     |
| ------------ | ------------------------------------ | ---------------------------- | --------------- |
| payment_id   | SERIAL                               | PK                           | Payment ID      |
| session_id   | INT                                  | FK → sessions.session_id     | Related session |
| client_id    | INT                                  | FK → clients.client_id       | Payer           |
| amount       | NUMERIC(8,2)                         | NOT NULL CHECK (amount >= 0) | Amount paid     |
| payment_date | TIMESTAMP                            | DEFAULT CURRENT_TIMESTAMP    | Date paid       |
| status       | ENUM('pending','completed','failed') | DEFAULT 'pending'            | Payment status  |


## Relationships
| Relationship                                 | Type | Description                   |
| -------------------------------------------- | ---- | ----------------------------- |
| users → trainers                             | 1:1  | Each trainer is a user        |
| users → clients                              | 1:1  | Each client is a user         |
| trainers ↔ clients (via sessions)            | M:N  | Trainers have many clients    |
| workouts ↔ exercises (via workout_exercises) | M:N  | Many-to-many                  |
| clients → progress_logs                      | 1:N  | Each client logs many entries |
| sessions → payments                          | 1:1  | One payment per session       |


