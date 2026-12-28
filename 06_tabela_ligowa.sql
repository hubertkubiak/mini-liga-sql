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

-- Zadanie 44 (WITH, czyli CTE): gole gospodarzy i gości w każdym meczu
-- jako nazwany krok pośredni. WITH nazwa AS (...) tworzy „tymczasową tabelę”
-- widoczną tylko w tym jednym zapytaniu.
-- SUM(CASE WHEN ... THEN 1 ELSE 0 END) liczy tylko wiersze spełniające warunek.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
)
SELECT mg.id,
       home.name AS home_club,
       mg.home_goals || ':' || mg.away_goals AS score,
       away.name AS away_club
FROM match_goals mg
INNER JOIN clubs home ON home.id = mg.home_club_id
INNER JOIN clubs away ON away.id = mg.away_club_id
ORDER BY mg.id;
-- Oczekiwany wynik: ten sam co w zadaniu 43, ale każde liczenie goli
-- jest zapisane tylko raz. Mecz 0:0 jest dzięki LEFT JOIN
-- (bez goli oba SUM-y dają 0).

-- Zadanie 45 (UNION ALL): każdy mecz z perspektywy obu klubów.
-- UNION ALL skleja wyniki dwóch zapytań jeden pod drugim — muszą mieć
-- tyle samo kolumn tego samego rodzaju. Gospodarz: strzelone = home_goals,
-- gość: strzelone = away_goals.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
)
SELECT id AS match_id, home_club_id AS club_id, 'dom' AS venue,
       home_goals AS goals_for, away_goals AS goals_against
FROM match_goals
UNION ALL
SELECT id, away_club_id, 'wyjazd', away_goals, home_goals
FROM match_goals
ORDER BY match_id, venue;
-- Oczekiwany wynik: 8 wierszy (4 mecze × 2 kluby).
-- UNION (bez ALL) dodatkowo usuwa identyczne wiersze — tu by nie zaszkodził,
-- bo match_id i club_id je rozróżniają, ale bywa zdradliwy: gdyby wybrać
-- tylko goals_for i goals_against, oba wiersze 0:0 (i oba 2:2) skleiłyby się
-- w jeden i z 8 wierszy zostałoby 6. Gdy nie chcesz usuwać duplikatów,
-- używaj UNION ALL (jest też szybszy).

-- Zadanie 46: TABELA LIGOWA. Łączy wszystko powyżej:
-- CTE w dwóch krokach, UNION ALL, CASE (3 pkt za wygraną, 1 za remis),
-- SUM, GROUP BY i sortowanie po punktach, różnicy bramek i golach.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
),
club_matches AS (
    SELECT home_club_id AS club_id, home_goals AS goals_for, away_goals AS goals_against
    FROM match_goals
    UNION ALL
    SELECT away_club_id, away_goals, home_goals
    FROM match_goals
)
SELECT c.name                                                     AS club,
       COUNT(*)                                                   AS played,
       SUM(CASE WHEN cm.goals_for > cm.goals_against THEN 1 ELSE 0 END) AS won,
       SUM(CASE WHEN cm.goals_for = cm.goals_against THEN 1 ELSE 0 END) AS drawn,
       SUM(CASE WHEN cm.goals_for < cm.goals_against THEN 1 ELSE 0 END) AS lost,
       SUM(cm.goals_for) || ':' || SUM(cm.goals_against)          AS goals,
       SUM(cm.goals_for) - SUM(cm.goals_against)                  AS goal_diff,
       SUM(CASE
               WHEN cm.goals_for > cm.goals_against THEN 3
               WHEN cm.goals_for = cm.goals_against THEN 1
               ELSE 0
           END)                                                   AS points
FROM club_matches cm
INNER JOIN clubs c ON c.id = cm.club_id
GROUP BY c.id, c.name
ORDER BY points DESC, goal_diff DESC, SUM(cm.goals_for) DESC, c.name;
-- Oczekiwany wynik:
--   Grom Kamionka  2 m, 1-1-0, 4:3, +1, 4 pkt
--   Orły Zalesie   2 m, 1-0-1, 4:3, +1, 3 pkt
--   Iskra Dąbrowa  2 m, 0-2-0, 2:2,  0, 2 pkt
--   Sokół Brzozów  2 m, 0-1-1, 1:3, -2, 1 pkt
-- Uwaga: gol jest przypisany do klubu przez players.club_id, czyli przez
-- OBECNY klub strzelca. Po transferze z zadania 22 tabela by się zmieniła,
-- gdyby przeniesiony zawodnik miał gole. Dlatego spec proponuje jako kolejny
-- krok osobną tabelę z historią transferów (albo club_id zapisany w goals).
