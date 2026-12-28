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

-- Zadania 11a–11e (uzupełnienie zakresu ze spec: AND, OR, IN, IS NOT NULL,
-- NOT LIKE).

-- Zadanie 11a (AND): napastnicy urodzeni po 2000 roku — oba warunki naraz.
SELECT first_name, last_name, birth_year
FROM players
WHERE position = 'NAP' AND birth_year > 2000;
-- Oczekiwany wynik: Kaczmarek, Dudek, Sobczak, Kurek (Pawlak jest z 1996).

-- Zadanie 11b (OR): bramkarze lub obrońcy — wystarczy jeden z warunków.
SELECT first_name, last_name, position
FROM players
WHERE position = 'BR' OR position = 'OBR';
-- Oczekiwany wynik: 8 zawodników (4 bramkarzy i 4 obrońców).

-- Zadanie 11c (AND i OR razem): obrońcy lub pomocnicy urodzeni przed 2000.
SELECT first_name, last_name, position, birth_year
FROM players
WHERE (position = 'OBR' OR position = 'POM') AND birth_year < 2000;
-- Oczekiwany wynik: Nowicki, Malinowski, Kozłowski, Baran.
-- Bez nawiasów wynik jest INNY, bo AND wiąże mocniej niż OR:
SELECT first_name, last_name, position, birth_year
FROM players
WHERE position = 'OBR' OR position = 'POM' AND birth_year < 2000;
-- To znaczy: position = 'OBR' OR (position = 'POM' AND birth_year < 2000),
-- więc dochodzi Górski (OBR, 2001). Wniosek: łącząc AND z OR, zawsze
-- stawiaj nawiasy.

-- Zadanie 11d (IN / NOT IN): to samo co 11b, krócej — lista wartości.
SELECT first_name, last_name, position
FROM players
WHERE position IN ('BR', 'OBR');
-- I odwrotnie: wszyscy oprócz bramkarzy i obrońców (10 zawodników).
SELECT first_name, last_name, position
FROM players
WHERE position NOT IN ('BR', 'OBR');

-- Zadanie 11e (IS NOT NULL, NOT LIKE):
-- zawodnicy, którzy MAJĄ numer (15 zawodników; odwrotność zadania 9).
-- Uwaga: „shirt_number <> NULL” nie działa — z NULL porównuje się
-- tylko przez IS / IS NOT.
SELECT first_name, last_name, shirt_number
FROM players
WHERE shirt_number IS NOT NULL;
-- nazwiska NIE zaczynające się na „K” (13 zawodników; odwrotność zadania 8).
SELECT first_name, last_name
FROM players
WHERE last_name NOT LIKE 'K%';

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

-- =====================================================================
-- Etap 5 — Statystyki
-- =====================================================================

-- Zadanie 17: liczba zawodników w każdym klubie.
SELECT c.name, COUNT(p.id) AS players_count
FROM clubs c
LEFT JOIN players p ON p.club_id = c.id
GROUP BY c.id, c.name;

-- Zadanie 18: klasyfikacja strzelców.
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
ORDER BY goals_count DESC, p.last_name;

-- Zadanie 19: liczba goli w każdym meczu.
-- Wersja naiwna — grupowanie samej tabeli goals:
SELECT match_id, COUNT(*) AS goals_count
FROM goals
GROUP BY match_id;
-- Wniosek: mecz 0:0 (id 4) NIE pojawia się w wyniku, bo nie ma dla niego
-- ani jednego wiersza w goals — nie ma czego grupować.
-- Naprawa: zacząć od tabeli matches i dołączyć goals przez LEFT JOIN,
-- a liczyć COUNT(g.id) (nie COUNT(*)), bo COUNT pomija NULL-e:
SELECT m.id, m.round, m.played_on, COUNT(g.id) AS goals_count
FROM matches m
LEFT JOIN goals g ON g.match_id = m.id
GROUP BY m.id, m.round, m.played_on
ORDER BY m.id;

-- Zadanie 20: zawodnicy z co najmniej 2 golami.
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
HAVING COUNT(g.id) >= 2
ORDER BY goals_count DESC;

-- Zadanie 21: najwcześniejszy i najpóźniejszy gol w lidze.
SELECT MIN(minute) AS earliest_goal, MAX(minute) AS latest_goal
FROM goals;

-- =====================================================================
-- Etap 6 — Zmiany danych
-- =====================================================================

-- Zadanie 22: transfer — Adam Lis (id 5) z Orłów do Iskry Dąbrowa (id 4).
UPDATE players
SET club_id = 4
WHERE id = 5;
-- Sprawdzenie zapytaniem z zadania 12:
SELECT p.first_name, p.last_name, c.name AS club
FROM players p
INNER JOIN clubs c ON c.id = p.club_id
ORDER BY c.name, p.last_name;

-- Zadanie 23: nowy numer dla Dawida Mazura (id 12), który go nie miał.
UPDATE players
SET shirt_number = 14
WHERE id = 12;
SELECT first_name, last_name, shirt_number
FROM players
WHERE id = 12;

-- Zadanie 24: VAR — anulujemy gol Kurka z 88. minuty (goals.id = 8).
DELETE FROM goals
WHERE id = 8;
-- Klasyfikacja strzelców po zmianie (zapytanie z zadania 18):
SELECT p.first_name, p.last_name, COUNT(g.id) AS goals_count
FROM players p
INNER JOIN goals g ON g.player_id = p.id
GROUP BY p.id, p.first_name, p.last_name
ORDER BY goals_count DESC, p.last_name;
-- Kurek ma teraz 1 gol zamiast 2 (wypada też z wyniku zadania 20).

-- Zadanie 25: próba usunięcia klubu, który ma zawodników.
DELETE FROM clubs
WHERE name = 'Grom Kamionka';
-- Wynik: błąd „FOREIGN KEY constraint failed” — klub NIE został usunięty.
-- Wniosek: w players (oraz w matches) są wiersze wskazujące na ten klub.
-- Usunięcie go zostawiłoby „osierocone” odwołania, więc klucz obcy blokuje
-- operację. Żeby usunąć klub, trzeba najpierw usunąć lub przenieść
-- jego zawodników (i usunąć jego mecze wraz z golami).
