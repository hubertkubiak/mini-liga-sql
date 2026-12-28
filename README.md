# Mini Liga — projekt szkoleniowy SQL

Mała liga piłkarska w SQLite do nauki podstaw SQL. Pełna specyfikacja: [spec.md](spec.md).

## Pliki

| Plik             | Zawartość                                          |
|------------------|----------------------------------------------------|
| `01_schema.sql`  | `CREATE TABLE` — kluby, zawodnicy, mecze, gole     |
| `02_seed.sql`    | dane startowe (4 kluby, 18 zawodników, 4 mecze, 11 goli) |
| `03_queries.sql` | rozwiązania zadań 1–25, każde opisane komentarzem  |
| `04_bonus.sql`   | zadania dodatkowe 26–33: `BETWEEN`, `DISTINCT`, wzorce `LIKE`, `SUM`, `AVG`, `HAVING` |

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
(potem otwórz nowe okno terminala).

Albo otwórz `liga.db` w **DB Browser for SQLite** i wykonuj zapytania z `03_queries.sql` po kolei.

W zadaniach 2 i 25 błąd `FOREIGN KEY constraint failed` jest **oczekiwany** —
pokazuje działanie kluczy obcych. W SQLite trzeba je włączać w każdej sesji
poleceniem `PRAGMA foreign_keys = ON;` (pliki robią to same).

Zadania 22–24 zmieniają dane. Żeby wrócić do stanu startowego, usuń `liga.db`
i odbuduj bazę z plików `01` i `02`. Plik `liga.db` nie jest w repozytorium.
