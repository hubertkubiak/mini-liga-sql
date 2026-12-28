-- Mini League — tasks (03_queries.sql)
-- Run on a database built from 01_schema.sql and 02_seed.sql.
-- Note: tasks 22–24 modify data — to get back to the initial state,
-- delete liga.db and rebuild the database from files 01 and 02.

PRAGMA foreign_keys = ON;

-- =====================================================================
-- Stage 1 — Structure
-- =====================================================================

-- Task 1: tables with primary and foreign keys — see 01_schema.sql.

-- Task 2: a player with a club_id that does not exist (there is no club 99).
INSERT INTO players (first_name, last_name, position, birth_year, shirt_number, club_id)
VALUES ('Jan', 'Testowy', 'POM', 2000, 99, 99);
-- Result: error "FOREIGN KEY constraint failed" — the row was NOT inserted.
-- Takeaway: the foreign key makes sure every player belongs to an existing
-- club. This only works after PRAGMA foreign_keys = ON; without it SQLite
-- would silently accept such a row.

-- =====================================================================
-- Stage 2 — Inserting data
-- =====================================================================

-- Task 3: seed data — see 02_seed.sql.

-- Task 4: the full contents of every table.
SELECT * FROM clubs;
SELECT * FROM players;
SELECT * FROM matches;
SELECT * FROM goals;

-- =====================================================================
-- Stage 3 — Simple queries (one table)
-- =====================================================================

-- Task 5: all players sorted alphabetically by last name.
SELECT last_name, first_name, position
FROM players
ORDER BY last_name, first_name;

-- Task 6: forwards only (NAP).
SELECT first_name, last_name
FROM players
WHERE position = 'NAP';

-- Task 7: players born after 2000, youngest first.
SELECT first_name, last_name, birth_year
FROM players
WHERE birth_year > 2000
ORDER BY birth_year DESC;

-- Task 8: last name starts with "K".
SELECT first_name, last_name
FROM players
WHERE last_name LIKE 'K%';

-- Task 9: players without a shirt number.
SELECT first_name, last_name
FROM players
WHERE shirt_number IS NULL;

-- Task 10: the three oldest players.
SELECT first_name, last_name, birth_year
FROM players
ORDER BY birth_year
LIMIT 3;

-- Task 11: all matches of matchday 1.
SELECT *
FROM matches
WHERE round = 1;

-- Tasks 11a–11e (filling the gaps in the spec's scope: AND, OR, IN,
-- IS NOT NULL, NOT LIKE).

-- Task 11a (AND): forwards born after 2000 — both conditions at once.
SELECT first_name, last_name, birth_year
FROM players
WHERE position = 'NAP' AND birth_year > 2000;
-- Expected result: Kaczmarek, Dudek, Sobczak, Kurek (Pawlak was born in 1996).

-- Task 11b (OR): goalkeepers or defenders — either condition is enough.
SELECT first_name, last_name, position
FROM players
WHERE position = 'BR' OR position = 'OBR';
-- Expected result: 8 players (4 goalkeepers and 4 defenders).

-- Task 11c (AND and OR together): defenders or midfielders born before 2000.
SELECT first_name, last_name, position, birth_year
FROM players
WHERE (position = 'OBR' OR position = 'POM') AND birth_year < 2000;
-- Expected result: Nowicki, Malinowski, Kozłowski, Baran.
-- Without parentheses the result is DIFFERENT, because AND binds tighter than OR:
SELECT first_name, last_name, position, birth_year
FROM players
WHERE position = 'OBR' OR position = 'POM' AND birth_year < 2000;
-- This means: position = 'OBR' OR (position = 'POM' AND birth_year < 2000),
-- so Górski (OBR, 2001) sneaks in. Takeaway: when mixing AND with OR,
-- always use parentheses.

-- Task 11d (IN / NOT IN): the same as 11b, shorter — a list of values.
SELECT first_name, last_name, position
FROM players
WHERE position IN ('BR', 'OBR');
-- And the other way round: everyone except goalkeepers and defenders (10 players).
SELECT first_name, last_name, position
FROM players
WHERE position NOT IN ('BR', 'OBR');

-- Task 11e (IS NOT NULL, NOT LIKE):
-- players who DO have a number (15 players; the opposite of task 9).
-- Note: "shirt_number <> NULL" does not work — NULL can only be
-- compared with IS / IS NOT.
SELECT first_name, last_name, shirt_number
FROM players
WHERE shirt_number IS NOT NULL;
-- last names NOT starting with "K" (13 players; the opposite of task 8).
SELECT first_name, last_name
FROM players
WHERE last_name NOT LIKE 'K%';

-- =====================================================================
-- Stage 4 — Joining tables
-- =====================================================================

-- Task 12: players with the name of their club.
SELECT p.first_name, p.last_name, c.name AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY c.name, p.last_name;

-- Task 13: players of one chosen club, filtering by the club's name.
SELECT p.first_name, p.last_name, p.position
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
WHERE c.name = 'Grom Kamionka';

-- Task 14: list of goals — minute, scorer, scorer's club.
SELECT g.minute, p.last_name AS scorer, c.name AS club
FROM goals g
INNER JOIN players p ON p.id = g.player_id
INNER JOIN clubs c   ON c.id = p.club_id
ORDER BY g.match_id, g.minute;

-- Task 15: matches with the names of both teams (clubs joined twice).
SELECT m.round, m.played_on, home.name AS home_club, away.name AS away_club
FROM matches m
INNER JOIN clubs home ON home.id = m.home_club_id
INNER JOIN clubs away ON away.id = m.away_club_id
ORDER BY m.round, m.played_on;

-- Task 16: players who have not scored a single goal.
SELECT p.first_name, p.last_name
FROM players p
LEFT JOIN goals g ON g.player_id = p.id
WHERE g.id IS NULL;

-- =====================================================================
-- Stage 5 — Statistics
-- =====================================================================

-- Task 17: number of players in each club.
SELECT c.name, COUNT(p.id) AS players_count
FROM clubs c
LEFT JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name;

-- Task 18: top scorers.
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
ORDER BY goals_count DESC, p.last_name;

-- Task 19: number of goals in each match.
-- Naive version — grouping the goals table alone:
SELECT match_id, COUNT(*) AS goals_count
FROM goals
GROUP BY match_id;
-- Takeaway: the 0:0 match (id 4) does NOT appear in the result, because
-- it has no rows in goals at all — there is nothing to group.
-- Fix: start from the matches table and join goals with LEFT JOIN,
-- counting COUNT(g.id) (not COUNT(*)), because COUNT skips NULLs:
SELECT m.id, m.round, m.played_on, COUNT(g.id) AS goals_count
FROM matches m
LEFT JOIN goals g ON g.match_id = m.id
GROUP BY m.id, m.round, m.played_on
ORDER BY m.id;

-- Task 20: players with at least 2 goals.
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
HAVING COUNT(g.id) >= 2
ORDER BY goals_count DESC;

-- Task 21: the earliest and the latest goal in the league.
SELECT MIN(minute) AS earliest_goal, MAX(minute) AS latest_goal
FROM goals;

-- =====================================================================
-- Stage 6 — Changing data
-- =====================================================================

-- Task 22: transfer — Adam Lis (id 5) moves from Orły to Iskra Dąbrowa (id 4).
UPDATE players
SET club_id = 4
WHERE id = 5;
-- Check with the query from task 12:
SELECT p.first_name, p.last_name, c.name AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY c.name, p.last_name;

-- Task 23: a new number for Dawid Mazur (id 12), who did not have one.
UPDATE players
SET shirt_number = 14
WHERE id = 12;
SELECT first_name, last_name, shirt_number
FROM players
WHERE id = 12;

-- Task 24: VAR — Kurek's goal from the 88th minute is disallowed (goals.id = 8).
DELETE FROM goals
WHERE id = 8;
-- Top scorers after the change (query from task 18):
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
ORDER BY goals_count DESC, p.last_name;
-- Kurek now has 1 goal instead of 2 (and drops out of task 20's result).

-- Task 25: trying to delete a club that still has players.
DELETE FROM clubs
WHERE name = 'Grom Kamionka';
-- Result: error "FOREIGN KEY constraint failed" — the club was NOT deleted.
-- Takeaway: rows in players (and in matches) point to this club.
-- Deleting it would leave "orphaned" references, so the foreign key blocks
-- the operation. To delete the club, first delete or move its players
-- (and delete its matches together with their goals).
