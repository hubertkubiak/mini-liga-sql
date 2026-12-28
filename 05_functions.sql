-- Mini League — popular SQL functions (tasks 34–40, beyond the spec's scope)
-- New elements: UPPER, LOWER, LENGTH, ||, SUBSTR, REPLACE, TRIM,
-- COALESCE, IFNULL, CAST, GROUP_CONCAT, date, strftime, julianday,
-- LIMIT ... OFFSET, CROSS JOIN.
-- Run on a fresh database built from 01_schema.sql and 02_seed.sql.
--
-- Note: string functions, date functions and GROUP_CONCAT differ between
-- databases. E.g. PostgreSQL has string_agg instead of GROUP_CONCAT,
-- and to_char, EXTRACT and date subtraction instead of strftime/julianday.

PRAGMA foreign_keys = ON;

-- Task 34 (UPPER, LOWER, LENGTH, ||): last name in upper case,
-- first name in lower case, length of the last name and the full name
-- glued together with ||.
SELECT UPPER(last_name)               AS last_upper,
       LOWER(first_name)              AS first_lower,
       LENGTH(last_name)              AS last_length,
       first_name || ' ' || last_name AS full_name
FROM players
ORDER BY last_name;
-- Note: in SQLite UPPER and LOWER change ONLY ASCII letters:
-- "Kozłowski" → "KOZłOWSKI", "Łukasz" → "Łukasz" (just like LIKE
-- in task 29). LENGTH counts characters, not bytes: "Zieliński" has 9.

-- Task 35 (SUBSTR, REPLACE, TRIM): a short player name like "K. Kaczmarek".
-- SUBSTR(text, start, length) — characters are numbered from 1.
SELECT SUBSTR(p.first_name, 1, 1) || '. ' || p.last_name AS short_name,
       c.name                                           AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY p.last_name;
-- REPLACE swaps part of a text, TRIM removes spaces from both ends:
SELECT name,
       REPLACE(name, 'Sokół', 'Sokolik') AS renamed
FROM clubs;
SELECT '[' || TRIM('   Mini Liga   ') || ']' AS trimmed;   -- [Mini Liga]

-- Task 36 (COALESCE, IFNULL, CAST): the shirt number or "none".
-- COALESCE returns the first value that is not NULL.
-- CAST turns the number into text, so the column has a single type.
SELECT first_name,
       last_name,
       COALESCE(CAST(shirt_number AS TEXT), 'none') AS shirt,
       IFNULL(shirt_number, 0)                      AS shirt_or_zero
FROM players
ORDER BY last_name;
-- Expected result: "none" for Lis, Mazur and Kurek.
-- In SQLite IFNULL(a, b) is the same as COALESCE with two arguments,
-- but COALESCE is standard SQL and accepts any number of arguments.

-- Task 37 (GROUP_CONCAT): the scorers of each match in a single cell,
-- ordered by minute. LEFT JOIN keeps the 0:0 match.
SELECT m.id,
       m.played_on,
       COUNT(g.id) AS goals_count,
       COALESCE(GROUP_CONCAT(p.last_name || ' ' || g.minute || '''', ', '
                             ORDER BY g.minute), '—') AS scorers
FROM matches m
LEFT JOIN goals g   ON g.match_id = m.id
LEFT JOIN players p ON p.id = g.player_id
GROUP BY m.id, m.played_on
ORDER BY m.id;
-- Expected result, match 1: "Kaczmarek 12', Dudek 34', Kaczmarek 55', Zieliński 70'",
-- match 4: "—" (GROUP_CONCAT over NULLs only returns NULL, hence COALESCE).
-- ORDER BY inside GROUP_CONCAT works since SQLite 3.44; without it
-- the order of the elements is not guaranteed.

-- Task 38 (date functions): dates are stored as YYYY-MM-DD text,
-- and SQLite has functions that understand such text.
-- strftime('%w', ...) — day of the week: 0 = Sunday, 6 = Saturday.
-- date(..., '+7 days') — shifts a date.
SELECT id,
       played_on,
       strftime('%w', played_on)   AS weekday,
       date(played_on, '+7 days')  AS week_later
FROM matches
ORDER BY played_on;
-- Expected result: matches 1 and 3 on Saturday (6), matches 2 and 4 on Sunday (0).
-- julianday turns a date into a number of days, so the difference is a subtraction:
SELECT MAX(julianday(played_on)) - MIN(julianday(played_on)) AS days_of_play
FROM matches;
-- Expected result: 8.0 (from March 7 to March 15).

-- Task 39 (LIMIT ... OFFSET): paging — the list of players, 5 per page.
-- OFFSET skips the given number of rows. Page 1:
SELECT last_name, first_name
FROM players
ORDER BY last_name
LIMIT 5 OFFSET 0;
-- Page 2 (skipping the first 5):
SELECT last_name, first_name
FROM players
ORDER BY last_name
LIMIT 5 OFFSET 5;
-- Expected result of page 2: Kowalczyk, Kozłowski, Krawczyk, Kurek, Lis.
-- Without ORDER BY the pages could "drift" — the order is not guaranteed.

-- Task 40 (CROSS JOIN): every possible pair of clubs, i.e. who can play whom.
-- CROSS JOIN combines every row with every row (4 × 4 = 16 pairs),
-- and the condition a.id < b.id removes a club paired with itself and duplicates.
SELECT a.name AS club_a, b.name AS club_b
FROM clubs a
CROSS JOIN clubs b
WHERE a.id < b.id
ORDER BY a.id, b.id;
-- Expected result: 6 pairs. Our 2 matchdays covered 4 of them —
-- Orły–Iskra and Sokół–Grom are missing.
