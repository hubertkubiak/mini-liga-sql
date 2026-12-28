-- Mini Liga — popularne funkcje SQL (zadania 34–40, poza zakresem spec)
-- Nowe elementy: UPPER, LOWER, LENGTH, ||, SUBSTR, REPLACE, TRIM,
-- COALESCE, IFNULL, CAST, GROUP_CONCAT, date, strftime, julianday,
-- LIMIT ... OFFSET, CROSS JOIN.
-- Uruchamiaj na świeżej bazie z 01_schema.sql i 02_seed.sql.
--
-- Uwaga: funkcje na tekstach, datach i GROUP_CONCAT różnią się między
-- bazami. Np. w PostgreSQL zamiast GROUP_CONCAT jest string_agg,
-- a zamiast strftime/julianday — to_char, EXTRACT i odejmowanie dat.

PRAGMA foreign_keys = ON;

-- Zadanie 34 (UPPER, LOWER, LENGTH, ||): nazwisko wielkimi literami,
-- imię małymi, długość nazwiska i pełne imię i nazwisko sklejone przez ||.
SELECT UPPER(last_name)               AS last_upper,
       LOWER(first_name)              AS first_lower,
       LENGTH(last_name)              AS last_length,
       first_name || ' ' || last_name AS full_name
FROM players
ORDER BY last_name;
-- Uwaga: w SQLite UPPER i LOWER zmieniają TYLKO litery ASCII:
-- „Kozłowski” → „KOZłOWSKI”, „Łukasz” → „Łukasz” (tak samo jak LIKE
-- w zadaniu 29). LENGTH liczy znaki, nie bajty: „Zieliński” ma 9.

-- Zadanie 35 (SUBSTR, REPLACE, TRIM): skrócony zapis zawodnika „K. Kaczmarek”.
-- SUBSTR(tekst, od, ile) — znaki numerujemy od 1.
SELECT SUBSTR(p.first_name, 1, 1) || '. ' || p.last_name AS short_name,
       c.name                                           AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY p.last_name;
-- REPLACE zamienia fragment tekstu, TRIM obcina spacje z obu końców:
SELECT name,
       REPLACE(name, 'Sokół', 'Sokolik') AS renamed
FROM clubs;
SELECT '[' || TRIM('   Mini Liga   ') || ']' AS trimmed;   -- [Mini Liga]

-- Zadanie 36 (COALESCE, IFNULL, CAST): numer na koszulce albo „brak”.
-- COALESCE zwraca pierwszą wartość, która nie jest NULL.
-- CAST zamienia liczbę na tekst, żeby kolumna miała jeden typ.
SELECT first_name,
       last_name,
       COALESCE(CAST(shirt_number AS TEXT), 'brak') AS shirt,
       IFNULL(shirt_number, 0)                      AS shirt_or_zero
FROM players
ORDER BY last_name;
-- Oczekiwany wynik: „brak” u Lisa, Mazura i Kurka.
-- IFNULL(a, b) to w SQLite to samo co COALESCE z dwoma argumentami,
-- ale COALESCE jest standardem SQL i przyjmuje dowolnie wiele argumentów.

-- Zadanie 37 (GROUP_CONCAT): strzelcy każdego meczu w jednej komórce,
-- w kolejności minut. LEFT JOIN zachowuje mecz 0:0.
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
-- Oczekiwany wynik, mecz 1: „Kaczmarek 12', Dudek 34', Kaczmarek 55', Zieliński 70'”,
-- mecz 4: „—” (GROUP_CONCAT z samych NULL-i daje NULL, stąd COALESCE).
-- ORDER BY wewnątrz GROUP_CONCAT działa od SQLite 3.44; bez niego
-- kolejność elementów nie jest gwarantowana.

-- Zadanie 38 (funkcje dat): daty trzymamy jako tekst RRRR-MM-DD,
-- a SQLite ma funkcje, które taki tekst rozumieją.
-- strftime('%w', ...) — dzień tygodnia: 0 = niedziela, 6 = sobota.
-- date(..., '+7 days') — przesunięcie daty.
SELECT id,
       played_on,
       strftime('%w', played_on)   AS weekday,
       date(played_on, '+7 days')  AS week_later
FROM matches
ORDER BY played_on;
-- Oczekiwany wynik: mecze 1 i 3 w sobotę (6), mecze 2 i 4 w niedzielę (0).
-- julianday zamienia datę na liczbę dni, więc różnica dat to odejmowanie:
SELECT MAX(julianday(played_on)) - MIN(julianday(played_on)) AS days_of_play
FROM matches;
-- Oczekiwany wynik: 8.0 (od 7 do 15 marca).

-- Zadanie 39 (LIMIT ... OFFSET): stronicowanie — lista zawodników po 5.
-- OFFSET pomija podaną liczbę wierszy. Strona 1:
SELECT last_name, first_name
FROM players
ORDER BY last_name
LIMIT 5 OFFSET 0;
-- Strona 2 (pomijamy 5 pierwszych):
SELECT last_name, first_name
FROM players
ORDER BY last_name
LIMIT 5 OFFSET 5;
-- Oczekiwany wynik strony 2: Kowalczyk, Kozłowski, Krawczyk, Kurek, Lis.
-- Bez ORDER BY strony mogłyby się „rozjechać” — kolejność nie jest gwarantowana.

-- Zadanie 40 (CROSS JOIN): każda możliwa para klubów, czyli kto z kim
-- może zagrać. CROSS JOIN łączy każdy wiersz z każdym (4 × 4 = 16 par),
-- a warunek a.id < b.id usuwa pary klubu z samym sobą i powtórzenia.
SELECT a.name AS club_a, b.name AS club_b
FROM clubs a
CROSS JOIN clubs b
WHERE a.id < b.id
ORDER BY a.id, b.id;
-- Oczekiwany wynik: 6 par. W naszych 2 kolejkach zagrały 4 z nich —
-- brakuje Orły–Iskra i Sokół–Grom.
