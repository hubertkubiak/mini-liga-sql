-- Mini Liga — ograniczenia w praktyce (zadania 47–53, poza zakresem spec)
-- Nowe elementy: nazwane CONSTRAINT-y (patrz 01_schema.sql), CHECK,
-- błędy UNIQUE / NOT NULL / FOREIGN KEY, podgląd schematu.
-- Uruchamiaj na świeżej bazie z 01_schema.sql i 02_seed.sql.
--
-- Każde INSERT/UPDATE poniżej jest CELOWO błędne i ma zostać odrzucone.
-- sqlite3 wypisze błąd i przejdzie do następnego polecenia.

PRAGMA foreign_keys = ON;

-- Zadanie 47 (CHECK z nazwą): zawodnik z pozycją spoza listy.
INSERT INTO players (first_name, last_name, position, birth_year, club_id)
VALUES ('Jan', 'Testowy', 'SKRZ', 2000, 1);
-- Wynik: „CHECK constraint failed: chk_players_position”.
-- Wniosek: dzięki nazwie od razu wiadomo, która reguła zawiodła.
-- Bez CONSTRAINT nazwa SQLite pokazałby treść warunku:
-- „CHECK constraint failed: position IN ('BR', 'OBR', 'POM', 'NAP')”.

-- Zadanie 48 (CHECK między kolumnami): klub grający sam ze sobą.
INSERT INTO matches (round, played_on, home_club_id, away_club_id)
VALUES (3, '2026-03-21', 2, 2);
-- Wynik: „CHECK constraint failed: chk_matches_teams”.
-- CHECK pilnuje też UPDATE, nie tylko INSERT:
UPDATE matches
SET away_club_id = home_club_id
WHERE id = 1;
-- Wynik: ten sam błąd — mecz 1 dalej jest meczem Orły – Sokół.

-- Zadanie 49 (CHECK z BETWEEN): gol w nieistniejącej minucie.
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 4, 130);
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 4, 0);
-- Wynik: dwa razy „CHECK constraint failed: chk_goals_minute”.
-- Dopuszczamy minuty 1–120, bo mecz może mieć dogrywkę.

-- Zadanie 50 (UNIQUE / PRIMARY KEY): drugi klub z tym samym id.
INSERT INTO clubs (id, name, city) VALUES (1, 'Duplikat', 'Nigdzie');
-- Wynik: „UNIQUE constraint failed: clubs.id”.
-- Klucz główny musi być unikalny — SQLite zgłasza to jako błąd UNIQUE
-- i podaje kolumnę, a nie nazwę pk_clubs.

-- Zadanie 51 (NOT NULL): zawodnik bez nazwiska.
INSERT INTO players (first_name, last_name, position, birth_year, club_id)
VALUES ('Jan', NULL, 'POM', 2000, 1);
-- Wynik: „NOT NULL constraint failed: players.last_name”.

-- Zadanie 52 (FOREIGN KEY z nazwą): gol zawodnika, którego nie ma.
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 999, 10);
-- Wynik: „FOREIGN KEY constraint failed” — BEZ nazwy fk_goals_player.
-- Wniosek: SQLite nie podaje nazwy klucza obcego w błędzie (PostgreSQL
-- podaje). Nazwa i tak się przydaje: w innych bazach
-- ALTER TABLE ... DROP CONSTRAINT fk_goals_player usuwa ją po nazwie.
-- SQLite tego nie obsługuje — tam trzeba odtworzyć tabelę.

-- Sprawdzenie: żaden z błędnych wierszy nie trafił do bazy.
SELECT
    (SELECT COUNT(*) FROM players) AS players_count,   -- 18
    (SELECT COUNT(*) FROM matches) AS matches_count,   -- 4
    (SELECT COUNT(*) FROM goals)   AS goals_count,     -- 11
    (SELECT COUNT(*) FROM clubs)   AS clubs_count;     -- 4

-- Zadanie 53 (podgląd ograniczeń): gdzie baza trzyma definicje tabel.
-- sqlite_master to wbudowana tabela z pełnym CREATE TABLE każdej tabeli,
-- razem z nazwami CONSTRAINT-ów:
SELECT sql
FROM sqlite_master
WHERE type = 'table' AND name = 'matches';
-- PRAGMA foreign_key_list pokazuje klucze obce tabeli w postaci tabelki
-- (kolumna, tabela docelowa, akcje ON UPDATE / ON DELETE):
PRAGMA foreign_key_list(matches);
-- Oczekiwany wynik: 2 klucze obce, home_club_id i away_club_id → clubs.id,
-- oba z akcją NO ACTION (dlatego w zadaniu 25 nie da się usunąć klubu).
