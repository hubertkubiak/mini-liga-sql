-- Mini League — seed data (Stage 2, task 3)
-- Run: sqlite3 liga.db ".read 02_seed.sql"
-- Clubs and players are fictional (Polish names on purpose).

PRAGMA foreign_keys = ON;

-- 4 clubs
INSERT INTO clubs (id, name, city) VALUES
    (1, 'Orły Zalesie',   'Zalesie'),
    (2, 'Sokół Brzozów',  'Brzozów'),
    (3, 'Grom Kamionka',  'Kamionka'),
    (4, 'Iskra Dąbrowa',  'Dąbrowa');

-- 4–5 players per club; three of them have no shirt number (NULL)
INSERT INTO players (id, first_name, last_name, position, birth_year, shirt_number, club_id) VALUES
    -- Orły Zalesie
    ( 1, 'Tomasz',    'Kowalczyk',  'BR',  1995,    1, 1),
    ( 2, 'Marek',     'Nowicki',    'OBR', 1998,    4, 1),
    ( 3, 'Paweł',     'Zieliński',  'POM', 2001,    8, 1),
    ( 4, 'Kamil',     'Kaczmarek',  'NAP', 2003,    9, 1),
    ( 5, 'Adam',      'Lis',        'POM', 2004, NULL, 1),
    -- Sokół Brzozów
    ( 6, 'Jakub',     'Wrona',      'BR',  1993,   12, 2),
    ( 7, 'Piotr',     'Malinowski', 'OBR', 1999,    5, 2),
    ( 8, 'Michał',    'Krawczyk',   'POM', 2000,   10, 2),
    ( 9, 'Szymon',    'Dudek',      'NAP', 2002,   11, 2),
    -- Grom Kamionka
    (10, 'Łukasz',    'Wójcik',     'BR',  1990,    1, 3),
    (11, 'Bartosz',   'Kozłowski',  'OBR', 1997,    3, 3),
    (12, 'Dawid',     'Mazur',      'POM', 2005, NULL, 3),
    (13, 'Krzysztof', 'Pawlak',     'NAP', 1996,    7, 3),
    (14, 'Filip',     'Sobczak',    'NAP', 2002,   19, 3),
    -- Iskra Dąbrowa
    (15, 'Rafał',     'Jankowski',  'BR',  1992,   33, 4),
    (16, 'Mateusz',   'Górski',     'OBR', 2001,    2, 4),
    (17, 'Grzegorz',  'Baran',      'POM', 1994,    6, 4),
    (18, 'Oskar',     'Kurek',      'NAP', 2003, NULL, 4);

-- 2 matchdays with 2 matches each; every club plays on every matchday
INSERT INTO matches (id, round, played_on, home_club_id, away_club_id) VALUES
    (1, 1, '2026-03-07', 1, 2),   -- Orły – Sokół   3:1
    (2, 1, '2026-03-08', 3, 4),   -- Grom – Iskra   2:2
    (3, 2, '2026-03-14', 1, 3),   -- Orły – Grom    1:2
    (4, 2, '2026-03-15', 4, 2);   -- Iskra – Sokół  0:0 (no goals)

-- 11 goals: Kaczmarek 3, Pawlak 2, Kurek 2; many players without a goal
INSERT INTO goals (id, match_id, player_id, minute) VALUES
    -- match 1: Orły – Sokół 3:1
    ( 1, 1,  4, 12),
    ( 2, 1,  9, 34),
    ( 3, 1,  4, 55),
    ( 4, 1,  3, 70),
    -- match 2: Grom – Iskra 2:2
    ( 5, 2, 13,  5),
    ( 6, 2, 18, 23),
    ( 7, 2, 14, 61),
    ( 8, 2, 18, 88),
    -- match 3: Orły – Grom 1:2
    ( 9, 3, 13, 40),
    (10, 3, 11, 77),
    (11, 3,  4, 90);
    -- match 4: Iskra – Sokół 0:0 — no rows
