-- -------------------------------------------------------------
-- BookMyShow Ticketing Platform Database Schema (MySQL Compatible)
-- -------------------------------------------------------------

-- Drop database if exists to ensure clean run
DROP DATABASE IF EXISTS bookmyshow_db;
CREATE DATABASE bookmyshow_db;
USE bookmyshow_db;

-- 1. Theatres Table
CREATE TABLE theatres (
    theatre_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address TEXT NOT NULL
) ENGINE=InnoDB;

-- 2. Movies Table
CREATE TABLE movies (
    movie_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100) NOT NULL,
    duration_minutes INT NOT NULL,
    language VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

-- 3. Screens Table
CREATE TABLE screens (
    screen_id INT AUTO_INCREMENT PRIMARY KEY,
    theatre_id INT NOT NULL,
    screen_number INT NOT NULL,
    total_seats INT NOT NULL,
    FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id) ON DELETE CASCADE,
    UNIQUE KEY unique_theatre_screen (theatre_id, screen_number)
) ENGINE=InnoDB;

-- 4. Shows Table
CREATE TABLE shows (
    show_id INT AUTO_INCREMENT PRIMARY KEY,
    screen_id INT NOT NULL,
    movie_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    FOREIGN KEY (screen_id) REFERENCES screens(screen_id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id) ON DELETE CASCADE,
    UNIQUE KEY unique_screen_datetime (screen_id, show_date, show_time)
) ENGINE=InnoDB;

-- -------------------------------------------------------------
-- Sample Entries (Data Seeding)
-- -------------------------------------------------------------

-- Insert Theatres
INSERT INTO theatres (name, city, address) VALUES
('PVR Directors Cut', 'Bengaluru', 'Ambience Mall, Vasant Kunj'),
('Cinepolis Forum Mall', 'Bengaluru', 'Koramangala 7th Block'),
('Inox Lido Mall', 'Bengaluru', 'Ulsoor');

-- Insert Movies
INSERT INTO movies (title, genre, duration_minutes, language) VALUES
('Inception', 'Sci-Fi/Action', 148, 'English'),
('The Dark Knight', 'Action/Drama', 152, 'English'),
('Kalki 2898 AD', 'Sci-Fi/Mythology', 180, 'Telugu'),
('Jawan', 'Action/Thriller', 169, 'Hindi');

-- Insert Screens
INSERT INTO screens (theatre_id, screen_number, total_seats) VALUES
(1, 1, 150), -- PVR Directors Cut Screen 1
(1, 2, 100), -- PVR Directors Cut Screen 2
(2, 1, 200), -- Cinepolis Screen 1
(2, 2, 250), -- Cinepolis Screen 2
(3, 1, 180); -- Inox Lido Screen 1

-- Insert Shows for a 7-day period (e.g., around 2026-07-04)
INSERT INTO shows (screen_id, movie_id, show_date, show_time) VALUES
-- Shows at PVR Directors Cut (theatre_id = 1) on 2026-07-04
(1, 1, '2026-07-04', '10:00:00'), -- Screen 1: Inception
(1, 2, '2026-07-04', '14:30:00'), -- Screen 1: The Dark Knight
(2, 3, '2026-07-04', '18:00:00'), -- Screen 2: Kalki 2898 AD
(2, 1, '2026-07-04', '21:30:00'), -- Screen 2: Inception

-- Shows at PVR Directors Cut (theatre_id = 1) on 2026-07-05
(1, 1, '2026-07-05', '10:00:00'),
(2, 4, '2026-07-05', '13:00:00'),

-- Shows at Cinepolis Forum Mall (theatre_id = 2) on 2026-07-04
(3, 3, '2026-07-04', '11:00:00'),
(4, 4, '2026-07-04', '15:00:00'),
(4, 2, '2026-07-04', '19:00:00');

-- -------------------------------------------------------------
-- P2 Query: List all shows on a given date at a given theatre
-- with show timings, screen details, and movie titles.
-- -------------------------------------------------------------
-- Example inputs: Date = '2026-07-04', Theatre ID = 1 (PVR Directors Cut)

SELECT 
    t.name AS theatre_name,
    s.screen_number,
    m.title AS movie_title,
    m.language AS movie_language,
    sh.show_date,
    sh.show_time
FROM 
    shows sh
INNER JOIN 
    screens s ON sh.screen_id = s.screen_id
INNER JOIN 
    theatres t ON s.theatre_id = t.theatre_id
INNER JOIN 
    movies m ON sh.movie_id = m.movie_id
WHERE 
    t.theatre_id = 1  -- Given Theatre ID
    AND sh.show_date = '2026-07-04' -- Given Date
ORDER BY 
    sh.show_time ASC;

