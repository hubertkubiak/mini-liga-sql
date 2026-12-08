-- Mini Liga — zadania (03_queries.sql)
-- Uruchamiaj na bazie zbudowanej z 01_schema.sql i 02_seed.sql.
-- Uwaga: zadania 22–24 zmieniają dane — żeby wrócić do stanu startowego,
-- usuń liga.db i odbuduj bazę z plików 01 i 02.

PRAGMA foreign_keys = ON;

-- =====================================================================
-- Etap 1 — Struktura
-- =====================================================================

-- Zadanie 1: tabele z kluczami głównymi i obcymi — patrz 01_schema.sql.

-- Zadanie 2: zawodnik z nieistniejącym club_id (klubu 99 nie ma w bazie).
INSERT INTO players (first_name, last_name, position, birth_year, shirt_number, club_id)
VALUES ('Jan', 'Testowy', 'POM', 2000, 99, 99);
-- Wynik: błąd „FOREIGN KEY constraint failed” — wiersz NIE został dodany.
-- Wniosek: klucz obcy pilnuje, żeby zawodnik należał do istniejącego klubu.
-- Działa to tylko po PRAGMA foreign_keys = ON; bez tego SQLite
-- przyjąłby taki wiersz bez słowa.

-- =====================================================================
-- Etap 2 — Wstawianie danych
-- =====================================================================

-- Zadanie 3: dane startowe — patrz 02_seed.sql.

-- Zadanie 4: cała zawartość każdej tabeli.
SELECT * FROM clubs;
SELECT * FROM players;
SELECT * FROM matches;
SELECT * FROM goals;

-- =====================================================================
-- Etap 3 — Proste zapytania (jedna tabela)
-- =====================================================================

-- Zadanie 5: wszyscy zawodnicy alfabetycznie po nazwisku.
SELECT last_name, first_name, position
FROM players
ORDER BY last_name, first_name;

-- Zadanie 6: tylko napastnicy.
SELECT first_name, last_name
FROM players
WHERE position = 'NAP';

-- Zadanie 7: urodzeni po 2000 roku, od najmłodszego.
SELECT first_name, last_name, birth_year
FROM players
WHERE birth_year > 2000
ORDER BY birth_year DESC;

-- Zadanie 8: nazwisko zaczyna się na „K”.
SELECT first_name, last_name
FROM players
WHERE last_name LIKE 'K%';

-- Zadanie 9: zawodnicy bez numeru na koszulce.
SELECT first_name, last_name
FROM players
WHERE shirt_number IS NULL;

-- Zadanie 10: trzej najstarsi zawodnicy.
SELECT first_name, last_name, birth_year
FROM players
ORDER BY birth_year
LIMIT 3;

-- Zadanie 11: wszystkie mecze 1. kolejki.
SELECT *
FROM matches
WHERE round = 1;

-- =====================================================================
-- Etap 4 — Łączenie tabel
-- =====================================================================

-- Zadanie 12: zawodnicy z nazwą klubu.
SELECT p.first_name, p.last_name, c.name AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY c.name, p.last_name;

-- Zadanie 13: zawodnicy wybranego klubu, filtrując po nazwie klubu.
SELECT p.first_name, p.last_name, p.position
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
WHERE c.name = 'Grom Kamionka';

-- Zadanie 14: lista goli — minuta, strzelec, jego klub.
SELECT g.minute, p.last_name AS scorer, c.name AS club
FROM goals g
INNER JOIN players p ON p.id = g.player_id
INNER JOIN clubs c   ON c.id = p.club_id
ORDER BY g.match_id, g.minute;

-- Zadanie 15: mecze z nazwami obu drużyn (clubs dołączona dwa razy).
SELECT m.round, m.played_on, home.name AS home_club, away.name AS away_club
FROM matches m
INNER JOIN clubs home ON home.id = m.home_club_id
INNER JOIN clubs away ON away.id = m.away_club_id
ORDER BY m.round, m.played_on;

-- Zadanie 16: zawodnicy bez żadnego gola.
SELECT p.first_name, p.last_name
FROM players p
LEFT JOIN goals g ON g.player_id = p.id
WHERE g.id IS NULL;
