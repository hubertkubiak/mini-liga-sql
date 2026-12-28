-- Mini Liga — zadania dodatkowe (poza zakresem specyfikacji)
-- Nowe elementy: BETWEEN, DISTINCT, COUNT(DISTINCT ...), SUM, AVG, ROUND,
-- więcej wzorców LIKE oraz HAVING razem z WHERE.
-- Uruchamiaj na świeżej bazie z 01_schema.sql i 02_seed.sql
-- (zadania 22–24 z 03_queries.sql zmieniają dane, więc wyniki by się różniły).

PRAGMA foreign_keys = ON;

-- Zadanie 26 (BETWEEN): gole z pierwszej połowy, czyli z minut 1–45.
-- BETWEEN obejmuje oba końce przedziału — to samo co
-- minute >= 1 AND minute <= 45.
SELECT g.minute, p.last_name AS scorer
FROM goals g
INNER JOIN players p ON p.id = g.player_id
WHERE g.minute BETWEEN 1 AND 45
ORDER BY g.minute;
-- Oczekiwany wynik: 5 goli (minuty 5, 12, 23, 34, 40).

-- Zadanie 27 (DISTINCT): kto strzelił choć jednego gola — każdy raz.
-- Najpierw bez DISTINCT: JOIN daje jeden wiersz na gol,
-- więc Kaczmarek pojawia się 3 razy, a Pawlak i Kurek po 2.
SELECT p.first_name, p.last_name
FROM players p
INNER JOIN goals g ON g.player_id = p.id;
-- DISTINCT usuwa powtarzające się wiersze wyniku:
SELECT DISTINCT p.first_name, p.last_name
FROM players p
INNER JOIN goals g ON g.player_id = p.id
ORDER BY p.last_name;
-- Oczekiwany wynik: 7 zawodników.

-- Zadanie 28 (COUNT(DISTINCT ...)): ile goli i w ilu różnych meczach
-- strzelał każdy zawodnik. COUNT(g.id) liczy gole,
-- COUNT(DISTINCT g.match_id) liczy różne mecze.
SELECT p.last_name,
       COUNT(g.id)                AS goals_count,
       COUNT(DISTINCT g.match_id) AS matches_with_goal
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.last_name
ORDER BY goals_count DESC, p.last_name;
-- Wniosek: Kaczmarek ma 3 gole w 2 meczach, Kurek 2 gole w 1 meczu
-- (dublet z Gromem), a Pawlak 2 gole w 2 meczach.

-- Zadanie 29 (LIKE — więcej wzorców):
-- % oznacza dowolny ciąg znaków (także pusty), _ dokładnie jeden znak.
-- a) nazwiska kończące się na „ski”:
SELECT last_name
FROM players
WHERE last_name LIKE '%ski';
-- Oczekiwany wynik: Zieliński, Malinowski, Kozłowski, Jankowski, Górski.

-- b) nazwiska, w których druga litera to „a”:
SELECT last_name
FROM players
WHERE last_name LIKE '_a%';
-- Oczekiwany wynik: Kaczmarek, Malinowski, Mazur, Pawlak, Jankowski, Baran.

-- c) wielkość liter: LIKE w SQLite nie rozróżnia wielkich i małych liter,
-- ale TYLKO dla liter ASCII (a–z). Polskie litery są rozróżniane:
SELECT first_name FROM players WHERE first_name LIKE 'ł%';   -- brak wyników
SELECT first_name FROM players WHERE first_name LIKE 'Ł%';   -- Łukasz
-- Natomiast 'k%' i 'K%' dają ten sam wynik (5 nazwisk, jak w zadaniu 8).

-- Zadanie 30 (COUNT(*) a COUNT(kolumna)): ilu zawodników ma każdy klub
-- i ilu z nich ma numer na koszulce.
-- COUNT(*) liczy wiersze, COUNT(shirt_number) pomija wartości NULL.
SELECT c.name,
       COUNT(*)              AS players_count,
       COUNT(p.shirt_number) AS with_number
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name;
-- Oczekiwany wynik: Orły 5/4, Sokół 4/4, Grom 5/4, Iskra 4/3.

-- Zadanie 31 (SUM, AVG, ROUND): łączny i średni wiek kadry każdego klubu.
-- Wiek liczymy jako 2026 - birth_year (sezon 2026).
SELECT c.name,
       COUNT(p.id)                              AS players_count,
       SUM(2026 - p.birth_year)                 AS total_age,
       SUM(2026 - p.birth_year) / COUNT(p.id)   AS avg_age_integer,
       ROUND(AVG(2026 - p.birth_year), 1)       AS avg_age
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name
ORDER BY avg_age;
-- Wniosek: AVG to SUM / COUNT, ale uwaga na dzielenie liczb całkowitych!
-- SUM(...) / COUNT(...) dzieli INTEGER przez INTEGER i obcina część
-- ułamkową (Orły: 129 / 5 = 25, a nie 25.8). AVG zawsze zwraca
-- liczbę z częścią ułamkową. ROUND(x, 1) zaokrągla do 1 miejsca po przecinku.

-- Zadanie 32 (HAVING): kluby, których zawodnicy strzelili co najmniej 3 gole.
SELECT c.name, COUNT(g.id) AS goals_count
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
INNER JOIN goals g   ON g.player_id = p.id
GROUP BY c.id, c.name
HAVING COUNT(g.id) >= 3
ORDER BY goals_count DESC;
-- Oczekiwany wynik: Orły Zalesie 4, Grom Kamionka 4
-- (Iskra ma 2 gole, Sokół 1 — odpadają w HAVING).

-- Zadanie 33 (WHERE i HAVING razem): kluby, w których średni wiek
-- zawodników z pola (bez bramkarzy) jest niższy niż 26 lat.
SELECT c.name, ROUND(AVG(2026 - p.birth_year), 1) AS avg_age
FROM clubs c
INNER JOIN players p ON p.club_id = c.id
WHERE p.position <> 'BR'
GROUP BY c.id, c.name
HAVING AVG(2026 - p.birth_year) < 26
ORDER BY avg_age;
-- Oczekiwany wynik: Orły Zalesie 24.5, Sokół Brzozów 25.7.
-- Wniosek: kolejność działania to WHERE → GROUP BY → HAVING.
-- WHERE odrzuca pojedyncze WIERSZE (tu: bramkarzy) przed grupowaniem,
-- HAVING odrzuca całe GRUPY (tu: kluby) po policzeniu agregatów.
-- Warunku z AVG nie da się wpisać do WHERE — agregaty istnieją dopiero po GROUP BY.
