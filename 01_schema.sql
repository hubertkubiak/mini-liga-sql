-- Mini Liga — schemat bazy (Etap 1, zadanie 1)
-- Uruchomienie: sqlite3 liga.db ".read 01_schema.sql"
--
-- Ograniczenia są zapisane na końcu każdej tabeli jako nazwane
-- CONSTRAINT nazwa ... — dzięki temu komunikat błędu CHECK podaje nazwę
-- reguły, która zawiodła. Konwencja nazw: pk_ (klucz główny),
-- fk_ (klucz obcy), chk_ (warunek CHECK), potem tabela i kolumna.
-- NOT NULL zostaje przy kolumnach — tak jest najczytelniej.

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
    shirt_number INTEGER,               -- opcjonalne, może być NULL
    club_id      INTEGER NOT NULL,
    CONSTRAINT pk_players          PRIMARY KEY (id),
    CONSTRAINT chk_players_position CHECK (position IN ('BR', 'OBR', 'POM', 'NAP')),
    CONSTRAINT fk_players_club     FOREIGN KEY (club_id) REFERENCES clubs (id)
);

CREATE TABLE matches (
    id           INTEGER NOT NULL,
    round        INTEGER NOT NULL,      -- numer kolejki
    played_on    TEXT    NOT NULL,      -- format RRRR-MM-DD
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
