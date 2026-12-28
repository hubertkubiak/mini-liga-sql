-- Mini League — constraints in practice (tasks 47–53, beyond the spec's scope)
-- New elements: named CONSTRAINTs (see 01_schema.sql), CHECK,
-- UNIQUE / NOT NULL / FOREIGN KEY errors, inspecting the schema.
-- Run on a fresh database built from 01_schema.sql and 02_seed.sql.
--
-- Every INSERT/UPDATE below is INTENTIONALLY invalid and must be rejected.
-- sqlite3 prints the error and moves on to the next statement.

PRAGMA foreign_keys = ON;

-- Task 47 (named CHECK): a player with a position outside the list.
INSERT INTO players (first_name, last_name, position, birth_year, club_id)
VALUES ('Jan', 'Testowy', 'SKRZ', 2000, 1);
-- Result: "CHECK constraint failed: chk_players_position".
-- Takeaway: thanks to the name you immediately know which rule failed.
-- Without CONSTRAINT name SQLite would show the condition itself:
-- "CHECK constraint failed: position IN ('BR', 'OBR', 'POM', 'NAP')".

-- Task 48 (CHECK across columns): a club playing against itself.
INSERT INTO matches (round, played_on, home_club_id, away_club_id)
VALUES (3, '2026-03-21', 2, 2);
-- Result: "CHECK constraint failed: chk_matches_teams".
-- CHECK also guards UPDATE, not just INSERT:
UPDATE matches
SET away_club_id = home_club_id
WHERE id = 1;
-- Result: the same error — match 1 is still Orły vs Sokół.

-- Task 49 (CHECK with BETWEEN): a goal in a minute that does not exist.
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 4, 130);
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 4, 0);
-- Result: "CHECK constraint failed: chk_goals_minute" twice.
-- We allow minutes 1–120, because a match can go to extra time.

-- Task 50 (UNIQUE / PRIMARY KEY): a second club with the same id.
INSERT INTO clubs (id, name, city) VALUES (1, 'Duplicate', 'Nowhere');
-- Result: "UNIQUE constraint failed: clubs.id".
-- A primary key must be unique — SQLite reports it as a UNIQUE error
-- and names the column, not pk_clubs.

-- Task 51 (NOT NULL): a player without a last name.
INSERT INTO players (first_name, last_name, position, birth_year, club_id)
VALUES ('Jan', NULL, 'POM', 2000, 1);
-- Result: "NOT NULL constraint failed: players.last_name".

-- Task 52 (named FOREIGN KEY): a goal by a player who does not exist.
INSERT INTO goals (match_id, player_id, minute) VALUES (1, 999, 10);
-- Result: "FOREIGN KEY constraint failed" — WITHOUT the name fk_goals_player.
-- Takeaway: SQLite does not include the foreign key's name in the error
-- (PostgreSQL does). The name is still useful: in other databases
-- ALTER TABLE ... DROP CONSTRAINT fk_goals_player removes it by name.
-- SQLite does not support that — there you have to rebuild the table.

-- Check: none of the invalid rows made it into the database.
SELECT
    (SELECT COUNT(*) FROM players) AS players_count,   -- 18
    (SELECT COUNT(*) FROM matches) AS matches_count,   -- 4
    (SELECT COUNT(*) FROM goals)   AS goals_count,     -- 11
    (SELECT COUNT(*) FROM clubs)   AS clubs_count;     -- 4

-- Task 53 (inspecting constraints): where the database keeps table definitions.
-- sqlite_master is a built-in table holding the full CREATE TABLE of every
-- table, including the CONSTRAINT names:
SELECT sql
FROM sqlite_master
WHERE type = 'table' AND name = 'matches';
-- PRAGMA foreign_key_list shows a table's foreign keys as a small table
-- (column, target table, ON UPDATE / ON DELETE actions):
PRAGMA foreign_key_list(matches);
-- Expected result: 2 foreign keys, home_club_id and away_club_id → clubs.id,
-- both with the NO ACTION action (which is why task 25 cannot delete a club).
