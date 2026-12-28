# ⚽ Mini League — learn SQL on a tiny football league

![SQLite](https://img.shields.io/badge/SQLite-3.44%2B-003B57?logo=sqlite&logoColor=white)
![Tasks](https://img.shields.io/badge/tasks-53-2ea44f)
![No setup](https://img.shields.io/badge/server-none%20needed-blue)

A hands-on SQL training project: **4 clubs, 18 players, 4 matches, 11 goals**, and
53 tasks that go from your first `SELECT` all the way to a full **league table**.
Every task comes with an explanation and the expected result written right in the comments.

> 📄 The original project brief is in [spec.md](spec.md) (in Polish). The club and player
> names are Polish on purpose, which also makes for a few instructive Unicode gotchas.

---

## 🚀 Quick start

You only need the `sqlite3` command-line tool. No server, no configuration.

```bash
sqlite3 liga.db ".read 01_schema.sql"    # create the tables
sqlite3 liga.db ".read 02_seed.sql"      # load the seed data
sqlite3 liga.db ".read 03_queries.sql"   # run the core tasks 1–25
```

Then explore on your own:

```bash
sqlite3 liga.db
sqlite> .mode box
sqlite> SELECT * FROM clubs;
```

Prefer a GUI? Open `liga.db` in [DB Browser for SQLite](https://sqlitebrowser.org/) and run the
queries one by one.

---

## 🗂️ Project structure

| File | What's inside | Tasks |
|------|---------------|:-----:|
| [`01_schema.sql`](01_schema.sql) | `CREATE TABLE` for clubs, players, matches and goals, with named `CONSTRAINT`s | 1 |
| [`02_seed.sql`](02_seed.sql) | Seed data: 4 clubs, 18 players, 2 matchdays, 11 goals | 3 |
| [`03_queries.sql`](03_queries.sql) | **Core course**: filtering, sorting, `JOIN`s, statistics, `UPDATE` / `DELETE` | 2, 4–25 |
| [`04_bonus.sql`](04_bonus.sql) | `BETWEEN`, `DISTINCT`, `LIKE` patterns, `SUM`, `AVG`, `HAVING` | 26–33 |
| [`05_functions.sql`](05_functions.sql) | String functions, `COALESCE`, `GROUP_CONCAT`, dates, `OFFSET`, `CROSS JOIN` | 34–40 |
| [`06_league_table.sql`](06_league_table.sql) | Subqueries, `EXISTS`, `CASE`, `WITH` (CTE), `UNION ALL` and the league table | 41–46 |
| [`07_constraints.sql`](07_constraints.sql) | Invalid data rejected by `CHECK`, `UNIQUE`, `NOT NULL` and `FOREIGN KEY` | 47–53 |

---

## 🧩 Data model

```mermaid
erDiagram
    CLUBS ||--o{ PLAYERS : "has"
    CLUBS ||--o{ MATCHES : "plays at home"
    CLUBS ||--o{ MATCHES : "plays away"
    MATCHES ||--o{ GOALS : "contains"
    PLAYERS ||--o{ GOALS : "scores"

    CLUBS {
        INTEGER id PK
        TEXT name
        TEXT city
    }
    PLAYERS {
        INTEGER id PK
        TEXT first_name
        TEXT last_name
        TEXT position "BR, OBR, POM or NAP"
        INTEGER birth_year
        INTEGER shirt_number "optional"
        INTEGER club_id FK
    }
    MATCHES {
        INTEGER id PK
        INTEGER round "matchday"
        TEXT played_on "YYYY-MM-DD"
        INTEGER home_club_id FK
        INTEGER away_club_id FK
    }
    GOALS {
        INTEGER id PK
        INTEGER match_id FK
        INTEGER player_id FK
        INTEGER minute "1 to 120"
    }
```

Positions use Polish abbreviations: **BR** goalkeeper, **OBR** defender, **POM** midfielder,
**NAP** forward. Match scores are not stored anywhere: they are calculated from `goals`.

---

## 🎓 Learning path

| Stage | Topic | You will learn |
|:-----:|-------|----------------|
| 1 | Structure | `CREATE TABLE`, primary and foreign keys, `NOT NULL` |
| 2 | Inserting data | `INSERT`, checking table contents |
| 3 | Single-table queries | `WHERE`, `ORDER BY`, `LIMIT`, `LIKE`, `IS NULL`, `AND` / `OR` / `IN` |
| 4 | Joining tables | `INNER JOIN`, `LEFT JOIN`, joining one table twice |
| 5 | Statistics | `COUNT`, `MIN`, `MAX`, `GROUP BY`, `HAVING` |
| 6 | Changing data | `UPDATE`, `DELETE`, foreign keys in action |
| ⭐ | Bonus 04–07 | aggregates, functions, subqueries, CTEs, `CASE`, `UNION ALL`, constraints |

### 🏆 The finale: a league table built in pure SQL (task 46)

| # | Club | P | W | D | L | Goals | +/- | Pts |
|:-:|------|:-:|:-:|:-:|:-:|:-----:|:---:|:---:|
| 1 | Grom Kamionka | 2 | 1 | 1 | 0 | 4:3 | +1 | **4** |
| 2 | Orły Zalesie  | 2 | 1 | 0 | 1 | 4:3 | +1 | **3** |
| 3 | Iskra Dąbrowa | 2 | 0 | 2 | 0 | 2:2 |  0 | **2** |
| 4 | Sokół Brzozów | 2 | 0 | 1 | 1 | 1:3 | -2 | **1** |

---

## ⚠️ Good to know

- **Some errors are intentional.** Tasks 2 and 25, and every statement in
  `07_constraints.sql`, are *supposed* to fail with `... constraint failed`. That is the lesson.
- **Foreign keys are off by default in SQLite.** Every file starts with
  `PRAGMA foreign_keys = ON;`, so you don't have to remember.
- **Tasks 22–24 modify data.** Run the bonus files (04–07) on a *fresh* database, because
  their "expected result" comments assume the seed data. To reset:

  ```bash
  rm liga.db                     # PowerShell: Remove-Item liga.db
  sqlite3 liga.db ".read 01_schema.sql"
  sqlite3 liga.db ".read 02_seed.sql"
  ```

- **Task 37** uses `GROUP_CONCAT(... ORDER BY ...)`, which requires **SQLite 3.44+**.
  Check your version with `sqlite3 --version`.
- `liga.db` is git-ignored: it can always be rebuilt from `01` and `02`.

<details>
<summary><b>🛠️ Troubleshooting on Windows</b></summary>

<br>

**`sqlite3` is not recognized**: install it with

```powershell
winget install SQLite.SQLite
```

Then open a new terminal. In VS Code, restart the whole editor: its terminals inherit
the old `PATH` from when VS Code was started.

**`The '<' operator is reserved for future use`**: PowerShell does not support
`sqlite3 liga.db < file.sql`. Use the `.read` form shown above, which works in PowerShell,
cmd and bash alike.

**Broken Polish characters**: don't pipe files with `Get-Content file | sqlite3 ...` in
Windows PowerShell 5.1. It re-encodes the text and mangles non-ASCII letters.
`.read` reads the file as UTF-8 correctly.

</details>
