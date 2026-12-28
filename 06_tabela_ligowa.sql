-- Mini Liga — etap „co dalej” ze spec (zadania 41–46, poza zakresem spec)
-- Nowe elementy: podzapytania, EXISTS / NOT EXISTS, CASE, WITH (CTE),
-- UNION ALL — i na koniec tabela ligowa z punktami.
-- Uruchamiaj na świeżej bazie z 01_schema.sql i 02_seed.sql.

PRAGMA foreign_keys = ON;

-- Zadanie 41 (podzapytanie): zawodnicy starsi od średniej w lidze.
-- Zapytanie w nawiasie liczy się najpierw i zwraca jedną wartość
-- (średni rok urodzenia ≈ 1998.6), której używa WHERE.
SELECT first_name, last_name, birth_year
FROM players
WHERE birth_year < (SELECT AVG(birth_year) FROM players)
ORDER BY birth_year;
-- Oczekiwany wynik: 8 zawodników, od Wójcika (1990) do Nowickiego (1998).
-- Bez podzapytania trzeba by najpierw policzyć średnią osobno
-- i wpisać ją do WHERE ręcznie.

-- Zadanie 42 (EXISTS / NOT EXISTS): kluby, które strzeliły gola na wyjeździe.
-- EXISTS (...) jest prawdą, gdy podzapytanie zwraca choć jeden wiersz.
-- Podzapytanie jest „skorelowane”: odwołuje się do c.id z zapytania
-- zewnętrznego, więc liczy się osobno dla każdego klubu.
SELECT c.name
FROM clubs c
WHERE EXISTS (
    SELECT 1
    FROM goals g
    INNER JOIN players p ON p.id = g.player_id
    INNER JOIN matches m ON m.id = g.match_id
    WHERE p.club_id = c.id
      AND m.away_club_id = c.id
);
-- Oczekiwany wynik: Sokół Brzozów, Grom Kamionka, Iskra Dąbrowa.
-- A które kluby NIE strzeliły gola na wyjeździe:
SELECT c.name
FROM clubs c
WHERE NOT EXISTS (
    SELECT 1
    FROM goals g
    INNER JOIN players p ON p.id = g.player_id
    INNER JOIN matches m ON m.id = g.match_id
    WHERE p.club_id = c.id
      AND m.away_club_id = c.id
);
-- Oczekiwany wynik: Orły Zalesie — oba mecze grały u siebie,
-- więc gola na wyjeździe mieć nie mogą.

-- Zadanie 43 (CASE): wynik każdego meczu i kto wygrał.
-- Wynik nie jest zapisany w bazie, więc liczymy gole gospodarzy i gości
-- podzapytaniami w SELECT. CASE działa jak „jeżeli … to … w przeciwnym razie”.
SELECT m.id,
       home.name AS home_club,
       away.name AS away_club,
       (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
        WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
       || ':' ||
       (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
        WHERE g.match_id = m.id AND p.club_id = m.away_club_id) AS score,
       CASE
           WHEN (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
              > (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.away_club_id)
               THEN 'wygrana gospodarzy'
           WHEN (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
              < (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.away_club_id)
               THEN 'wygrana gości'
           ELSE 'remis'
       END AS result
FROM matches m
INNER JOIN clubs home ON home.id = m.home_club_id
INNER JOIN clubs away ON away.id = m.away_club_id
ORDER BY m.id;
-- Oczekiwany wynik: 3:1 gospodarzy, 2:2 remis, 1:2 gości, 0:0 remis.
-- Wniosek: to samo podzapytanie powtarza się kilka razy — trudno to czytać
-- i łatwo o błąd. Następne zadanie robi to czytelniej za pomocą WITH.
