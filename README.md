# BookMyShow Ticketing Platform - Database Design

This document details the database design for a Movie Ticketing Platform (like BookMyShow). The design focuses on showing shows running in a given theatre on selected dates along with their timings, ensuring compliance with **1NF**, **2NF**, **3NF**, and **BCNF** rules.

---

## 1. Entities & Attributes

### 1. `theatres`
Represents the movie theatres/cinemas.
*   `theatre_id` (INT, Primary Key, Auto-increment): Unique identifier for each theatre.
*   `name` (VARCHAR(255), Not Null): The name of the theatre.
*   `city` (VARCHAR(100), Not Null): The city where the theatre is located.
*   `address` (TEXT, Not Null): The physical address of the theatre.

### 2. `movies`
Represents the movies available for booking.
*   `movie_id` (INT, Primary Key, Auto-increment): Unique identifier for each movie.
*   `title` (VARCHAR(255), Not Null): The title of the movie.
*   `genre` (VARCHAR(100), Not Null): The genre of the movie.
*   `duration_minutes` (INT, Not Null): The duration of the movie in minutes.
*   `language` (VARCHAR(50), Not Null): The language of the movie.

### 3. `screens`
Represents individual screens/auditoriums inside a theatre. A theatre can have one or more screens.
*   `screen_id` (INT, Primary Key, Auto-increment): Unique identifier for each screen.
*   `theatre_id` (INT, Foreign Key): Links to `theatres(theatre_id)`.
*   `screen_number` (INT, Not Null): The screen number within the theatre.
*   `total_seats` (INT, Not Null): The seating capacity of the screen.

### 4. `shows`
Represents a specific showtime of a movie scheduled on a screen.
*   `show_id` (INT, Primary Key, Auto-increment): Unique identifier for each show.
*   `screen_id` (INT, Foreign Key): Links to `screens(screen_id)`.
*   `movie_id` (INT, Foreign Key): Links to `movies(movie_id)`.
*   `show_date` (DATE, Not Null): The date of the show.
*   `show_time` (TIME, Not Null): The start time of the show.

---

## 2. Relational Schema Diagram & Constraints
```mermaid
erDiagram
    THEATRES ||--o{ SCREENS : "contains"
    MOVIES ||--o{ SHOWS : "scheduled_for"
    SCREENS ||--o{ SHOWS : "hosts"

    THEATRES {
        int theatre_id PK
        string name
        string city
        string address
    }
    MOVIES {
        int movie_id PK
        string title
        string genre
        int duration_minutes
        string language
    }
    SCREENS {
        int screen_id PK
        int theatre_id FK
        int screen_number
        int total_seats
    }
    SHOWS {
        int show_id PK
        int screen_id FK
        int movie_id FK
        date show_date
        time show_time
    }
```

### Key Unique Constraints
1.  **Screens Unique Constraint:** `(theatre_id, screen_number)` is unique. A theatre cannot have duplicate screen numbers.
2.  **Shows Unique Constraint:** `(screen_id, show_date, show_time)` is unique. A single screen cannot host more than one show at the exact same date and time (prevents scheduling conflicts).

---

## 3. Normalization Analysis

### First Normal Form (1NF)
*   **Rule:** Attributes must be atomic (no multi-valued attributes or repeating groups). Each row/column intersection must contain a single value.
*   **Proof:** All attributes such as `name`, `city`, `title`, `genre`, `show_date`, and `show_time` contain atomic, single values. There are no nested tables or arrays of showtimes in a single row.

### Second Normal Form (2NF)
*   **Rule:** Must be in 1NF, and every non-prime attribute must be fully functionally dependent on the entire primary key (no partial dependencies).
*   **Proof:** 
    *   For `theatres`, `movies`, `screens`, and `shows`, the primary keys are single-attribute surrogate keys (`theatre_id`, `movie_id`, `screen_id`, `show_id`).
    *   Since the primary keys are single attributes, partial dependencies (where an attribute depends on only a part of a composite primary key) are mathematically impossible.

### Third Normal Form (3NF)
*   **Rule:** Must be in 2NF, and no non-prime attribute should be transitively dependent on the primary key (no $A \rightarrow B \rightarrow C$ where $C$ is non-prime).
*   **Proof:**
    *   In `theatres`: `theatre_id` $\rightarrow$ `name`, `city`, `address`. There are no functional dependencies between the non-prime attributes (`name`, `city`, `address`).
    *   In `movies`: `movie_id` $\rightarrow$ `title`, `genre`, `duration_minutes`, `language`. No non-prime attribute determines another non-prime attribute.
    *   In `screens`: `screen_id` $\rightarrow$ `theatre_id`, `screen_number`, `total_seats`. The total seats depend on the screen itself, not transitively through any other attribute.
    *   In `shows`: `show_id` $\rightarrow$ `screen_id`, `movie_id`, `show_date`, `show_time`. The movie scheduled or screen used does not determine the date or time independently; they are independent inputs.

### Boyce-Codd Normal Form (BCNF)
*   **Rule:** For every non-trivial functional dependency $X \rightarrow Y$, the determinant $X$ must be a superkey.
*   **Proof:**
    *   `theatres`: The only FDs are `theatre_id` $\rightarrow$ `{name, city, address}`. `theatre_id` is a superkey (Primary Key).
    *   `movies`: The only FDs are `movie_id` $\rightarrow$ `{title, genre, duration_minutes, language}`. `movie_id` is a superkey (Primary Key).
    *   `screens`: The FDs are:
        *   `screen_id` $\rightarrow$ `{theatre_id, screen_number, total_seats}`
        *   `{theatre_id, screen_number}` $\rightarrow$ `{screen_id, total_seats}`
        Both `screen_id` and `{theatre_id, screen_number}` are candidate keys. Thus, every determinant is a superkey.
    *   `shows`: The FDs are:
        *   `show_id` $\rightarrow$ `{screen_id, movie_id, show_date, show_time}`
        *   `{screen_id, show_date, show_time}` $\rightarrow$ `{show_id, movie_id}`
        Both `show_id` and `{screen_id, show_date, show_time}` are candidate keys. Thus, every determinant is a superkey.

---

## 4. Sample Rows Represented

### Table: `theatres`
| theatre_id | name | city | address |
| :--- | :--- | :--- | :--- |
| 1 | PVR Directors Cut | Bengaluru | Ambience Mall, Vasant Kunj |
| 2 | Cinepolis Forum Mall | Bengaluru | Koramangala 7th Block |

### Table: `movies`
| movie_id | title | genre | duration_minutes | language |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Inception | Sci-Fi/Action | 148 | English |
| 2 | The Dark Knight | Action/Drama | 152 | English |

### Table: `screens`
| screen_id | theatre_id | screen_number | total_seats |
| :--- | :--- | :--- | :--- |
| 1 | 1 | 1 | 150 |
| 2 | 1 | 2 | 100 |

### Table: `shows`
| show_id | screen_id | movie_id | show_date | show_time |
| :--- | :--- | :--- | :--- | :--- |
| 1 | 1 | 1 | 2026-07-04 | 10:00:00 |
| 2 | 1 | 2 | 2026-07-04 | 14:30:00 |
| 3 | 2 | 3 | 2026-07-04 | 18:00:00 |

---

## 5. Execution Instructions
To create the database, insert the sample data, and run the queries, execute the [schema.sql](file:///e:/Relicsa/vinayaka-timbers/bookmyshow-assignment/schema.sql) script in any MySQL environment:

```bash
mysql -u root -p < schema.sql
```
