<p align="center">
  <img src="assets/cover.png" alt="Cover: gym weights next to a database and its tables" width="100%" />
</p>

# Fitness Tracking Database

A PostgreSQL database for a fitness platform that connects trainers and clients. It covers:

- users with different roles: trainers, clients and admins;
- training sessions between trainers and clients;
- templates for workouts and exercises;
- the progress of each client over time;
- payments for the sessions.

## Getting started

You need PostgreSQL 16 or later.

> [!WARNING]
> The first command deletes any existing database named `fitness_tracker`.

**1. Create the database:**

```bash
git clone https://github.com/nicolezattarin/FitnessTrackingPostgreDB.git
cd FitnessTrackingPostgreDB
psql -d postgres -c "DROP DATABASE IF EXISTS fitness_tracker;"
psql -d postgres -c "CREATE DATABASE fitness_tracker;"
psql -d fitness_tracker -f src/fitness_tracker_schema.sql
```

**2. Add the example data (optional):**

```bash
psql -d fitness_tracker -v ON_ERROR_STOP=1 <<EOF
SET search_path TO fitness_tracker_schema;
\i src/sample_data.sql
EOF
```

**3. Open the database and select the schema:**

```bash
psql -d fitness_tracker
```

```sql
SET search_path TO fitness_tracker_schema;
```

You can now try the example queries in [`src/queries.sql`](src/queries.sql). [`SQLCHeatSheet.md`](SQLCHeatSheet.md) is a short guide to SQL.

## Entity-relationship schema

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

### Relationships

| Relationship | Type | Description |
| --- | --- | --- |
| `users` → `trainers` | 1:1 | Each trainer is a user |
| `users` → `clients` | 1:1 | Each client is a user |
| `trainers` ↔ `clients`, through `sessions` | M:N | Trainers have many clients, and clients can have many trainers |
| `trainers` → `workouts` | 1:N | Trainers create workouts |
| `workouts` ↔ `exercises`, through `workout_exercises` | M:N | A workout has many exercises, and an exercise can be in many workouts |
| `clients` → `progress_logs` | 1:N | Each client has many entries |
| `sessions` → `payments` | 1:N | A session can have more than one payment |
| `clients` → `payments` | 1:N | Each client can make many payments |

## Tables

Open a table to see its columns.

<details>
<summary><code>users</code>: All the users of the platform: trainers, clients and admins.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `user_id` | SERIAL | PK | Unique user identifier |
| `full_name` | VARCHAR(100) | NOT NULL | Full name |
| `email` | VARCHAR(100) | NOT NULL, UNIQUE | Login email |
| `password_hash` | TEXT | NOT NULL | Hashed password |
| `role` | ENUM('trainer','client','admin') | NOT NULL | User role |
| `gender` | VARCHAR(10) |  | Gender |
| `date_of_birth` | DATE |  | Optional birthdate |
| `created_at` | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Account creation time |

</details>

<details>
<summary><code>trainers</code>: Details of the users who are trainers.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `trainer_id` | INT | PK, FK → users.user_id | Trainer reference |
| `bio` | TEXT |  | Trainer biography |
| `experience_years` | INT | CHECK (experience_years >= 0) | Experience in years |
| `specialization` | VARCHAR(100) |  | e.g. Strength, Yoga |
| `hourly_rate` | NUMERIC(6,2) |  | Hourly charge |

</details>

<details>
<summary><code>clients</code>: Details of the users who are clients.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `client_id` | INT | PK, FK → users.user_id | Client reference |
| `goal` | VARCHAR(100) |  | Fitness goal |
| `height_cm` | INT |  | Height |
| `weight_kg` | INT |  | Weight |
| `membership_start` | DATE | NOT NULL, DEFAULT CURRENT_DATE | Join date |

</details>

<details>
<summary><code>sessions</code>: Training sessions, both planned and completed.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `session_id` | SERIAL | PK | Session ID |
| `trainer_id` | INT | FK → trainers.trainer_id | Assigned trainer |
| `client_id` | INT | FK → clients.client_id | Attending client |
| `session_date` | TIMESTAMP | NOT NULL | Scheduled datetime |
| `duration_minutes` | INT | NOT NULL, CHECK (duration_minutes > 0) | Duration |
| `status` | ENUM('scheduled','completed','cancelled') | NOT NULL, DEFAULT 'scheduled' | Session state |
| `notes` | TEXT |  | Optional notes |
| `rating` | INT | CHECK (rating BETWEEN 1 AND 5) | Client rating |

</details>

<details>
<summary><code>workouts</code>: Workout templates created by trainers.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `workout_id` | SERIAL | PK | Workout ID |
| `created_by` | INT | FK → trainers.trainer_id | Creator trainer |
| `title` | VARCHAR(100) | NOT NULL | Workout title |
| `description` | TEXT |  | Description |
| `difficulty` | ENUM('beginner','intermediate','advanced') |  | Difficulty level |
| `duration_minutes` | INT |  | Typical length |

</details>

<details>
<summary><code>exercises</code>: Library of exercises.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `exercise_id` | SERIAL | PK | Exercise ID |
| `name` | VARCHAR(100) | NOT NULL | Exercise name |
| `muscle_group` | VARCHAR(50) |  | Target muscle |
| `equipment` | VARCHAR(100) |  | Needed equipment |
| `instructions` | TEXT |  | Exercise details |

</details>

<details>
<summary><code>workout_exercises</code>: Links workouts and exercises (many to many).</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `workout_id` | INT | PK, FK → workouts.workout_id | Workout |
| `exercise_id` | INT | PK, FK → exercises.exercise_id | Exercise |
| `sets` | INT | NOT NULL, CHECK (sets > 0) | Number of sets |
| `reps` | INT | NOT NULL, CHECK (reps > 0) | Number of reps |
| `rest_seconds` | INT | NOT NULL, CHECK (rest_seconds >= 0) | Rest time |

</details>

<details>
<summary><code>progress_logs</code>: Progress of the clients over time.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `log_id` | SERIAL | PK | Log ID |
| `client_id` | INT | NOT NULL, FK → clients.client_id | Client reference |
| `date` | DATE | NOT NULL, DEFAULT CURRENT_DATE | Record date |
| `weight_kg` | NUMERIC(5,2) |  | Current weight |
| `body_fat_percent` | NUMERIC(5,2) |  | Body fat |
| `notes` | TEXT |  | Optional notes |

</details>

<details>
<summary><code>payments</code>: Payments made by the clients.</summary>

| Column | Type | Constraints | Description |
| --- | --- | --- | --- |
| `payment_id` | SERIAL | PK | Payment ID |
| `session_id` | INT | FK → sessions.session_id | Related session |
| `client_id` | INT | FK → clients.client_id | Payer |
| `amount` | NUMERIC(8,2) | NOT NULL, CHECK (amount >= 0) | Amount paid |
| `payment_date` | TIMESTAMP | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Date paid |
| `status` | ENUM('pending','completed','failed') | NOT NULL, DEFAULT 'pending' | Payment status |

</details>

## License

Released under the [MIT License](LICENSE).
