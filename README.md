<p align="center">
  <img src="assets/cover.png" alt="Diagram of nine database tables connected by their foreign keys" width="100%" />
</p>

# Fitness Tracking Database

A normalized, production-ready PostgreSQL schema for a B2C fitness platform connecting trainers and clients.

## Features
- Role-based users (trainer/client/admin)
- Trainer–client session tracking
- Workout and exercise templates
- Client progress logs
- Integrated payments system

## Overview
This database powers a fitness platform that allows:

- Trainers to manage clients
- Clients to book training sessions
- Workouts and exercises to be stored as templates
- Client progress to be logged over time
- Payments to be collected for completed sessions



## Quick Setup

1. Install PostgreSQL (if not already installed).

2. Create a new database:
```bash
psql -d postgres -c "DROP DATABASE IF EXISTS fitness_tracker;"
psql -d postgres -c "CREATE DATABASE fitness_tracker;"
psql -d fitness_tracker -f src/fitness_tracker_schema.sql
```

3. Populate initial data (optional):
```bash
psql -d fitness_tracker -v ON_ERROR_STOP=1 <<EOF
SET search_path TO fitness_tracker_schema;
\i src/sample_data.sql
EOF
```

4. Open a psql session and activate the schema:
```bash
psql -d fitness_tracker
```
```sql
SET search_path TO fitness_tracker_schema;
```

## Queries
Sample queries can be found in the `src/queries.sql` file.



## Entity-Relationship schema


```mermaid
 erDiagram

    USERS {
        int user_id PK
        string full_name
        string email
        string password_hash
        string role
        string gender
        date date_of_birth
        datetime created_at
    }

    TRAINERS {
        int trainer_id PK, FK
        string bio
        int experience_years
        string specialization
        numeric hourly_rate
    }

    CLIENTS {
        int client_id PK, FK
        string goal
        int height_cm
        int weight_kg
        date membership_start
    }

    SESSIONS {
        int session_id PK
        int trainer_id FK
        int client_id FK
        datetime session_date
        int duration_minutes
        string status
        string notes
        int rating
    }

    WORKOUTS {
        int workout_id PK
        int created_by FK
        string title
        string description
        string difficulty
        int duration_minutes
    }

    EXERCISES {
        int exercise_id PK
        string name
        string muscle_group
        string equipment
        string instructions
    }

    WORKOUT_EXERCISES {
        int workout_id PK, FK
        int exercise_id PK, FK
        int sets
        int reps
        int rest_seconds
    }

    PROGRESS_LOGS {
        int log_id PK
        int client_id FK
        date date
        numeric weight_kg
        numeric body_fat_percent
        string notes
    }

    PAYMENTS {
        int payment_id PK
        int session_id FK
        int client_id FK
        numeric amount
        datetime payment_date
        string status
    }

    USERS ||--|| TRAINERS : "is trainer"
    USERS ||--|| CLIENTS : "is client"

    TRAINERS ||--o{ SESSIONS : "conducts"
    CLIENTS ||--o{ SESSIONS : "attends"

    TRAINERS ||--o{ WORKOUTS : "creates"

    WORKOUTS ||--o{ WORKOUT_EXERCISES : "contains"
    EXERCISES ||--o{ WORKOUT_EXERCISES : "used in"

    CLIENTS ||--o{ PROGRESS_LOGS : "has"

    SESSIONS ||--o{ PAYMENTS : "billed"
    CLIENTS ||--o{ PAYMENTS : "pays"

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


