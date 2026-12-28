-- Mini League — bonus tasks (beyond the spec's scope)
-- New elements: BETWEEN, DISTINCT, COUNT(DISTINCT ...), SUM, AVG, ROUND,
-- more LIKE patterns and HAVING together with WHERE.
-- Run on a fresh database built from 01_schema.sql and 02_seed.sql
-- (tasks 22–24 in 03_queries.sql modify data, so the results would differ).

PRAGMA foreign_keys = ON;

-- Task 26 (BETWEEN): goals scored in the first half, i.e. minutes 1–45.
-- BETWEEN includes both ends of the range — the same as
-- minute >= 1 AND minute <= 45.
SELECT g.minute, p.last_name AS scorer
FROM goals g
INNER JOIN players p ON p.id = g.player_id
WHERE g.minute BETWEEN 1 AND 45
ORDER BY g.minute;
-- Expected result: 5 goals (minutes 5, 12, 23, 34, 40).

-- Task 27 (DISTINCT): who has scored at least one goal — each player once.
-- First without DISTINCT: the JOIN returns one row per goal,
-- so Kaczmarek appears 3 times, and Pawlak and Kurek twice each.
SELECT p.first_name, p.last_name
FROM players p
INNER JOIN goals g ON g.player_id = p.id;
-- DISTINCT removes duplicate rows from the result:
SELECT DISTINCT p.first_name, p.last_name
FROM players p
INNER JOIN goals g ON g.player_id = p.id
ORDER BY p.last_name;
-- Expected result: 7 players.

-- Task 28 (COUNT(DISTINCT ...)): how many goals each player scored and in how
-- many different matches. COUNT(g.id) counts goals,
-- COUNT(DISTINCT g.match_id) counts different matches.
SELECT p.last_name,
       COUNT(g.id)                AS goals_count,
       COUNT(DISTINCT g.match_id) AS matches_with_goal
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.last_name
ORDER BY goals_count DESC, p.last_name;
-- Takeaway: Kaczmarek has 3 goals in 2 matches, Kurek 2 goals in 1 match
-- (a brace against Grom), and Pawlak 2 goals in 2 matches.

-- Task 29 (LIKE — more patterns):
-- % means any sequence of characters (including none), _ exactly one character.
-- a) last names ending with "ski":
SELECT last_name
FROM players
WHERE last_name LIKE '%ski';
-- Expected result: Zieliński, Malinowski, Kozłowski, Jankowski, Górski.

-- b) last names whose second letter is "a":
SELECT last_name
FROM players
WHERE last_name LIKE '_a%';
-- Expected result: Kaczmarek, Malinowski, Mazur, Pawlak, Jankowski, Baran.

-- c) letter case: LIKE in SQLite is case-insensitive,
-- but ONLY for ASCII letters (a–z). Polish letters are case-sensitive:
SELECT first_name FROM players WHERE first_name LIKE 'ł%';   -- no results
SELECT first_name FROM players WHERE first_name LIKE 'Ł%';   -- Łukasz
-- Whereas 'k%' and 'K%' give the same result (5 last names, as in task 8).

-- Task 30 (COUNT(*) vs COUNT(column)): how many players each club has
-- and how many of them have a shirt number.
-- COUNT(*) counts rows, COUNT(shirt_number) skips NULL values.
SELECT c.name,
       COUNT(*)              AS players_count,
       COUNT(p.shirt_number) AS with_number
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name;
-- Expected result: Orły 5/4, Sokół 4/4, Grom 5/4, Iskra 4/3.

-- Task 31 (SUM, AVG, ROUND): total and average age of each club's squad.
-- Age is calculated as 2026 - birth_year (the 2026 season).
SELECT c.name,
       COUNT(p.id)                              AS players_count,
       SUM(2026 - p.birth_year)                 AS total_age,
       SUM(2026 - p.birth_year) / COUNT(p.id)   AS avg_age_integer,
       ROUND(AVG(2026 - p.birth_year), 1)       AS avg_age
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name
ORDER BY avg_age;
-- Takeaway: AVG is SUM / COUNT, but watch out for integer division!
-- SUM(...) / COUNT(...) divides an INTEGER by an INTEGER and drops the
-- fractional part (Orły: 129 / 5 = 25, not 25.8). AVG always returns
-- a number with a fractional part. ROUND(x, 1) rounds to 1 decimal place.

-- Task 32 (HAVING): clubs whose players scored at least 3 goals.
SELECT c.name, COUNT(g.id) AS goals_count
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
INNER JOIN goals g   ON g.player_id = p.id
GROUP BY c.id, c.name
HAVING COUNT(g.id) >= 3
ORDER BY goals_count DESC;
-- Expected result: Orły Zalesie 4, Grom Kamionka 4
-- (Iskra has 2 goals, Sokół 1 — they are filtered out by HAVING).

-- Task 33 (WHERE and HAVING together): clubs where the average age
-- of outfield players (excluding goalkeepers) is below 26.
SELECT c.name, ROUND(AVG(2026 - p.birth_year), 1) AS avg_age
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
WHERE p.position <> 'BR'
GROUP BY c.id, c.name
HAVING AVG(2026 - p.birth_year) < 26
ORDER BY avg_age;
-- Expected result: Orły Zalesie 24.5, Sokół Brzozów 25.7.
-- Takeaway: the order of evaluation is WHERE → GROUP BY → HAVING.
-- WHERE discards individual ROWS (here: goalkeepers) before grouping,
-- HAVING discards whole GROUPS (here: clubs) after aggregates are computed.
-- A condition with AVG cannot go into WHERE — aggregates only exist after GROUP BY.
