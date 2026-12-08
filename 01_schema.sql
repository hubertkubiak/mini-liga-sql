-- Mini Liga — schemat bazy (Etap 1, zadanie 1)
-- Uruchomienie: sqlite3 liga.db < 01_schema.sql

PRAGMA foreign_keys = ON;

CREATE TABLE clubs (
    id   INTEGER PRIMARY KEY,
    name TEXT    NOT NULL,
    city TEXT    NOT NULL
);

CREATE TABLE players (
    id           INTEGER PRIMARY KEY,
    first_name   TEXT    NOT NULL,
    last_name    TEXT    NOT NULL,
    -- BR = bramkarz, OBR = obrońca, POM = pomocnik, NAP = napastnik
    position     TEXT    NOT NULL CHECK (position IN ('BR', 'OBR', 'POM', 'NAP')),
    birth_year   INTEGER NOT NULL,
    shirt_number INTEGER,               -- opcjonalne, może być NULL
    club_id      INTEGER NOT NULL REFERENCES clubs (id)
);

CREATE TABLE matches (
    id           INTEGER PRIMARY KEY,
    round        INTEGER NOT NULL,      -- numer kolejki
    played_on    TEXT    NOT NULL,      -- format RRRR-MM-DD
    home_club_id INTEGER NOT NULL REFERENCES clubs (id),
    away_club_id INTEGER NOT NULL REFERENCES clubs (id)
);

CREATE TABLE goals (
    id        INTEGER PRIMARY KEY,
    match_id  INTEGER NOT NULL REFERENCES matches (id),
    player_id INTEGER NOT NULL REFERENCES players (id),
    minute    INTEGER NOT NULL
);
