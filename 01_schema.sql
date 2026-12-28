-- Mini League — database schema (Stage 1, task 1)
-- Run: sqlite3 liga.db ".read 01_schema.sql"
--
-- Constraints are declared at the end of each table as named
-- CONSTRAINT name ... — this way a CHECK error message tells you which
-- rule failed. Naming convention: pk_ (primary key), fk_ (foreign key),
-- chk_ (CHECK condition), followed by the table and column.
-- NOT NULL stays next to the columns — that is the most readable.

PRAGMA foreign_keys = ON;

CREATE TABLE clubs (
    id   INTEGER NOT NULL,
    name TEXT    NOT NULL,
    city TEXT    NOT NULL,
    CONSTRAINT pk_clubs PRIMARY KEY (id)
);

CREATE TABLE players (
    id           INTEGER NOT NULL,
    first_name   TEXT    NOT NULL,
    last_name    TEXT    NOT NULL,
    position     TEXT    NOT NULL,      -- BR, OBR, POM, NAP
    birth_year   INTEGER NOT NULL,
    shirt_number INTEGER,               -- optional, may be NULL
    club_id      INTEGER NOT NULL,
    CONSTRAINT pk_players          PRIMARY KEY (id),
    -- BR = goalkeeper, OBR = defender, POM = midfielder, NAP = forward
    -- (Polish abbreviations, kept as data)
    CONSTRAINT chk_players_position CHECK (position IN ('BR', 'OBR', 'POM', 'NAP')),
    CONSTRAINT fk_players_club     FOREIGN KEY (club_id) REFERENCES clubs (id)
);

CREATE TABLE matches (
    id           INTEGER NOT NULL,
    round        INTEGER NOT NULL,      -- matchday number
    played_on    TEXT    NOT NULL,      -- format YYYY-MM-DD
    home_club_id INTEGER NOT NULL,
    away_club_id INTEGER NOT NULL,
    CONSTRAINT pk_matches       PRIMARY KEY (id),
    CONSTRAINT chk_matches_teams CHECK (home_club_id <> away_club_id),
    CONSTRAINT fk_matches_home  FOREIGN KEY (home_club_id) REFERENCES clubs (id),
    CONSTRAINT fk_matches_away  FOREIGN KEY (away_club_id) REFERENCES clubs (id)
);

CREATE TABLE goals (
    id        INTEGER NOT NULL,
    match_id  INTEGER NOT NULL,
    player_id INTEGER NOT NULL,
    minute    INTEGER NOT NULL,
    CONSTRAINT pk_goals         PRIMARY KEY (id),
    CONSTRAINT chk_goals_minute CHECK (minute BETWEEN 1 AND 120),
    CONSTRAINT fk_goals_match   FOREIGN KEY (match_id)  REFERENCES matches (id),
    CONSTRAINT fk_goals_player  FOREIGN KEY (player_id) REFERENCES players (id)
);
