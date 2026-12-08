# Mini Liga — specyfikacja projektu szkoleniowego SQL

## 1. Cel projektu

Nauka podstaw SQL na prostej, zrozumiałej dziedzinie: mała liga piłkarska.
Projekt jest **czysto szkoleniowy** — liczy się samodzielne pisanie zapytań, nie aplikacja.

Po ukończeniu projektu uczestnik potrafi:

- zaprojektować i utworzyć kilka powiązanych tabel,
- dodawać, zmieniać i usuwać dane,
- filtrować i sortować wyniki,
- łączyć tabele (`JOIN`),
- liczyć proste statystyki (`COUNT`, `GROUP BY`).

## 2. Zakres

**W zakresie:**

- `CREATE TABLE`, klucz główny, klucz obcy, `NOT NULL`
- `INSERT`, `UPDATE`, `DELETE`
- `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`
- `AND`, `OR`, `LIKE`, `IS NULL`
- `INNER JOIN`, `LEFT JOIN`
- `COUNT`, `MIN`, `MAX`, `GROUP BY`, `HAVING`

**Poza zakresem (świadomie pominięte):**

- podzapytania, `WITH` (CTE), `UNION`
- `CASE`, funkcje okna, widoki, triggery, transakcje
- indeksy i optymalizacja
- ORM i jakikolwiek kod aplikacji

## 3. Narzędzia

- **SQLite** — baza w jednym pliku, bez serwera i konfiguracji.
- Do wyboru:
  - konsola `sqlite3` (`sqlite3 liga.db`), albo
  - **DB Browser for SQLite** (aplikacja okienkowa).
- Wszystkie zapytania zapisuj w plikach `.sql` (patrz punkt 7), żeby móc do nich wrócić.

> W SQLite klucze obce trzeba włączyć w każdej sesji poleceniem:
> `PRAGMA foreign_keys = ON;`

## 4. Model danych

Cztery tabele. Nazwy kolumn są propozycją — można je zmienić, byle konsekwentnie.

### `clubs` — kluby

| Kolumna | Typ     | Wymagania                    |
|---------|---------|------------------------------|
| id      | INTEGER | klucz główny                 |
| name    | TEXT    | wymagane                     |
| city    | TEXT    | wymagane                     |

### `players` — zawodnicy

| Kolumna       | Typ     | Wymagania                                    |
|---------------|---------|----------------------------------------------|
| id            | INTEGER | klucz główny                                 |
| first_name    | TEXT    | wymagane                                     |
| last_name     | TEXT    | wymagane                                     |
| position      | TEXT    | wymagane; jedna z: `BR`, `OBR`, `POM`, `NAP` |
| birth_year    | INTEGER | wymagane                                     |
| shirt_number  | INTEGER | opcjonalne (może być puste)                  |
| club_id       | INTEGER | klucz obcy → `clubs.id`                      |

### `matches` — mecze

| Kolumna       | Typ     | Wymagania                    |
|---------------|---------|------------------------------|
| id            | INTEGER | klucz główny                 |
| round         | INTEGER | wymagane (numer kolejki)     |
| played_on     | TEXT    | wymagane, format `RRRR-MM-DD`|
| home_club_id  | INTEGER | klucz obcy → `clubs.id`      |
| away_club_id  | INTEGER | klucz obcy → `clubs.id`      |

### `goals` — gole

| Kolumna   | Typ     | Wymagania                    |
|-----------|---------|------------------------------|
| id        | INTEGER | klucz główny                 |
| match_id  | INTEGER | klucz obcy → `matches.id`    |
| player_id | INTEGER | klucz obcy → `players.id`    |
| minute    | INTEGER | wymagane                     |

### Relacje

```
clubs 1 ──< players          (klub ma wielu zawodników)
clubs 1 ──< matches          (dwa razy: jako gospodarz i jako gość)
matches 1 ──< goals          (w meczu pada wiele goli)
players 1 ──< goals          (zawodnik strzela wiele goli)
```

Uproszczenie: nie ma samobójów, a wynik meczu nie jest nigdzie zapisany — wynika z tabeli `goals`.

## 5. Dane startowe

Wymyśl lub weź z prawdziwej ligi:

- **4 kluby**,
- **po 4–5 zawodników** w każdym klubie (przynajmniej jeden bez numeru na koszulce),
- **2 kolejki** po 2 mecze (każdy klub gra w każdej kolejce),
- **10–15 goli** łącznie, tak żeby:
  - jeden zawodnik miał co najmniej 3 gole,
  - kilku zawodników nie miało żadnego,
  - przynajmniej jeden mecz skończył się 0:0 (brak goli).

## 6. Zadania

Wykonuj po kolei. Każde zadanie to jedno zapytanie (lub kilka krótkich).

### Etap 1 — Struktura

1. Utwórz cztery tabele zgodnie z modelem danych, z kluczami głównymi i obcymi.
2. Sprawdź, czy baza odrzuci zawodnika z `club_id`, który nie istnieje. Zanotuj komunikat błędu.

### Etap 2 — Wstawianie danych

3. Wstaw kluby, zawodników, mecze i gole zgodnie z punktem 5.
4. Wyświetl całą zawartość każdej tabeli i sprawdź, czy wszystko się zgadza.

### Etap 3 — Proste zapytania (jedna tabela)

5. Wszyscy zawodnicy posortowani alfabetycznie po nazwisku.
6. Tylko napastnicy (`NAP`).
7. Zawodnicy urodzeni po 2000 roku, od najmłodszego.
8. Zawodnicy, których nazwisko zaczyna się na „K” (`LIKE`).
9. Zawodnicy bez numeru na koszulce (`IS NULL`).
10. Trzej najstarsi zawodnicy (`ORDER BY` + `LIMIT`).
11. Wszystkie mecze 1. kolejki.

### Etap 4 — Łączenie tabel

12. Lista zawodników z nazwą ich klubu.
13. Wszyscy zawodnicy jednego wybranego klubu — filtrując po **nazwie** klubu, nie po `id`.
14. Lista goli: minuta, nazwisko strzelca, nazwa jego klubu.
15. Lista meczów z nazwami obu drużyn.
    *Wskazówka: dołącz tabelę `clubs` dwa razy, z różnymi aliasami.*
16. Zawodnicy, którzy nie strzelili żadnego gola (`LEFT JOIN` + `IS NULL`).

### Etap 5 — Statystyki

17. Ilu zawodników ma każdy klub.
18. Klasyfikacja strzelców: nazwisko i liczba goli, od najlepszego.
19. Ile goli padło w każdym meczu. Czy mecz 0:0 pojawił się w wyniku? Jeśli nie — dlaczego i jak to naprawić?
20. Zawodnicy z co najmniej 2 golami (`HAVING`).
21. Najwcześniejszy i najpóźniejszy gol w lidze (`MIN`, `MAX`).

### Etap 6 — Zmiany danych

22. **Transfer:** przenieś jednego zawodnika do innego klubu (`UPDATE`). Sprawdź wynik zapytaniem z zadania 12.
23. **Nowy numer:** nadaj numer zawodnikowi, który go nie miał.
24. **VAR:** usuń jeden gol (`DELETE`). Sprawdź, jak zmieniła się klasyfikacja strzelców.
25. Spróbuj usunąć klub, który ma zawodników. Co się stało i dlaczego?

## 7. Struktura plików

```
mini-liga/
├── liga.db             # plik bazy (można go w każdej chwili usunąć i odtworzyć)
├── 01_schema.sql       # CREATE TABLE
├── 02_seed.sql         # INSERT z danymi startowymi
└── 03_queries.sql      # zadania 5–25, każde z komentarzem z numerem
```

Pliki `01` i `02` powinny pozwalać odbudować bazę od zera:

```
sqlite3 liga.db < 01_schema.sql
sqlite3 liga.db < 02_seed.sql
```

## 8. Kryteria ukończenia

- [ ] Baza odtwarza się od zera z plików `01_schema.sql` i `02_seed.sql`.
- [ ] Wszystkie 25 zadań ma działające zapytanie w `03_queries.sql`.
- [ ] Przy zadaniach 2, 19 i 25 jest krótki komentarz z wnioskiem.
- [ ] Rozwiązania nie używają niczego spoza zakresu z punktu 2.

## 9. Co dalej (opcjonalnie, po ukończeniu)

Gdy podstawy będą pewne, naturalne następne kroki to: obliczanie wyniku meczu i tabeli ligowej (`CASE`, `UNION`), historia transferów jako osobna tabela, indeksy oraz przeniesienie bazy na PostgreSQL.
