# Mini Liga — projekt szkoleniowy SQL

Mała liga piłkarska w SQLite do nauki podstaw SQL. Pełna specyfikacja: [spec.md](spec.md).

## Pliki

| Plik             | Zawartość                                          |
|------------------|----------------------------------------------------|
| `01_schema.sql`  | `CREATE TABLE` — kluby, zawodnicy, mecze, gole; nazwane `CONSTRAINT`-y |
| `02_seed.sql`    | dane startowe (4 kluby, 18 zawodników, 4 mecze, 11 goli) |
| `03_queries.sql` | rozwiązania zadań 1–25 (+ 11a–11e: `AND`, `OR`, `IN`, `IS NOT NULL`, `NOT LIKE`), każde opisane komentarzem |
| `04_bonus.sql`   | zadania dodatkowe 26–33: `BETWEEN`, `DISTINCT`, wzorce `LIKE`, `SUM`, `AVG`, `HAVING` |
| `05_funkcje.sql` | zadania 34–40: funkcje tekstowe, `COALESCE`, `GROUP_CONCAT`, daty, `OFFSET`, `CROSS JOIN` |
| `06_tabela_ligowa.sql` | zadania 41–46: podzapytania, `EXISTS`, `CASE`, `WITH`, `UNION ALL` i tabela ligowa |
| `07_constraints.sql` | zadania 47–53: celowo błędne dane odrzucane przez `CHECK`, `UNIQUE`, `NOT NULL`, `FOREIGN KEY` |

## Uruchomienie

```
sqlite3 liga.db ".read 01_schema.sql"
sqlite3 liga.db ".read 02_seed.sql"
sqlite3 liga.db ".read 03_queries.sql"
```

Ta forma działa w PowerShellu, cmd i bashu. Zapis z przekierowaniem
(`sqlite3 liga.db < 01_schema.sql`) ze specyfikacji działa tylko w cmd i bashu —
PowerShell zgłasza wtedy błąd „The '<' operator is reserved for future use”.
Nie zastępuj go w PowerShellu przez `Get-Content plik | sqlite3 ...`:
Windows PowerShell 5.1 przy przekazywaniu tekstu do programu psuje polskie znaki.

Brak programu `sqlite3`? Instalacja: `winget install SQLite.SQLite`
(potem otwórz nowe okno terminala; w VS Code trzeba zrestartować cały edytor,
bo jego terminale dziedziczą stary `PATH`).

Albo otwórz `liga.db` w **DB Browser for SQLite** i wykonuj zapytania z `03_queries.sql` po kolei.

W zadaniach 2 i 25 błąd `FOREIGN KEY constraint failed` jest **oczekiwany** —
pokazuje działanie kluczy obcych. W SQLite trzeba je włączać w każdej sesji
poleceniem `PRAGMA foreign_keys = ON;` (pliki robią to same).

Zadania 22–24 zmieniają dane. Żeby wrócić do stanu startowego, usuń `liga.db`
i odbuduj bazę z plików `01` i `02`. Plik `liga.db` nie jest w repozytorium.

## Zadania dodatkowe (04–07)

Pliki `04_bonus.sql`, `05_funkcje.sql`, `06_tabela_ligowa.sql` i `07_constraints.sql`
wychodzą poza zakres specyfikacji. Uruchamiaj je na **świeżej** bazie (z samych `01` i `02`), bo komentarze
„Oczekiwany wynik” zakładają dane startowe:

```
sqlite3 liga.db ".read 05_funkcje.sql"
```

Zadanie 37 (`GROUP_CONCAT ... ORDER BY`) wymaga SQLite 3.44 lub nowszego —
sprawdzisz wersję poleceniem `sqlite3 --version`. W `07_constraints.sql` wszystkie
błędy `... constraint failed` są oczekiwane — to sedno tych zadań.
