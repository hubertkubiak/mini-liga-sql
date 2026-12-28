-- Mini League — the spec's "what's next" stage (tasks 41–46, beyond the spec's scope)
-- New elements: subqueries, EXISTS / NOT EXISTS, CASE, WITH (CTE),
-- UNION ALL — and finally a league table with points.
-- Run on a fresh database built from 01_schema.sql and 02_seed.sql.

PRAGMA foreign_keys = ON;

-- Task 41 (subquery): players older than the league average.
-- The query in parentheses runs first and returns a single value
-- (average birth year ≈ 1998.6), which WHERE then uses.
SELECT first_name, last_name, birth_year
FROM players
WHERE birth_year < (SELECT AVG(birth_year) FROM players)
ORDER BY birth_year;
-- Expected result: 8 players, from Wójcik (1990) to Nowicki (1998).
-- Without a subquery you would have to compute the average separately
-- and type it into WHERE by hand.

-- Task 42 (EXISTS / NOT EXISTS): clubs that scored an away goal.
-- EXISTS (...) is true when the subquery returns at least one row.
-- The subquery is "correlated": it refers to c.id from the outer query,
-- so it is evaluated separately for each club.
SELECT c.name
FROM clubs c
WHERE EXISTS (
    SELECT 1
    FROM goals g
    INNER JOIN players p ON p.id = g.player_id
    INNER JOIN matches m ON m.id = g.match_id
    WHERE p.club_id = c.id
      AND m.away_club_id = c.id
);
-- Expected result: Sokół Brzozów, Grom Kamionka, Iskra Dąbrowa.
-- And which clubs have NOT scored an away goal:
SELECT c.name
FROM clubs c
WHERE NOT EXISTS (
    SELECT 1
    FROM goals g
    INNER JOIN players p ON p.id = g.player_id
    INNER JOIN matches m ON m.id = g.match_id
    WHERE p.club_id = c.id
      AND m.away_club_id = c.id
);
-- Expected result: Orły Zalesie — both of their matches were at home,
-- so they could not have scored away.

-- Task 43 (CASE): the score of each match and who won.
-- The score is not stored in the database, so we count home and away goals
-- with subqueries in SELECT. CASE works like "if … then … otherwise".
SELECT m.id,
       home.name AS home_club,
       away.name AS away_club,
       (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
        WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
       || ':' ||
       (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
        WHERE g.match_id = m.id AND p.club_id = m.away_club_id) AS score,
       CASE
           WHEN (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
              > (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.away_club_id)
               THEN 'home win'
           WHEN (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.home_club_id)
              < (SELECT COUNT(*) FROM goals g INNER JOIN players p ON p.id = g.player_id
                 WHERE g.match_id = m.id AND p.club_id = m.away_club_id)
               THEN 'away win'
           ELSE 'draw'
       END AS result
FROM matches m
INNER JOIN clubs home ON home.id = m.home_club_id
INNER JOIN clubs away ON away.id = m.away_club_id
ORDER BY m.id;
-- Expected result: 3:1 home win, 2:2 draw, 1:2 away win, 0:0 draw.
-- Takeaway: the same subquery is repeated several times — it is hard to read
-- and easy to get wrong. The next task does it more cleanly with WITH.

-- Task 44 (WITH, i.e. a CTE): home and away goals in each match
-- as a named intermediate step. WITH name AS (...) creates a "temporary table"
-- visible only within this one query.
-- SUM(CASE WHEN ... THEN 1 ELSE 0 END) counts only the rows that match the condition.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
)
SELECT mg.id,
       home.name AS home_club,
       mg.home_goals || ':' || mg.away_goals AS score,
       away.name AS away_club
FROM match_goals mg
INNER JOIN clubs home ON home.id = mg.home_club_id
INNER JOIN clubs away ON away.id = mg.away_club_id
ORDER BY mg.id;
-- Expected result: the same as in task 43, but each goal count
-- is written only once. The 0:0 match is there thanks to LEFT JOIN
-- (with no goals both SUMs return 0).

-- Task 45 (UNION ALL): every match from the perspective of both clubs.
-- UNION ALL stacks the results of two queries one below the other — they must
-- have the same number of columns of the same kind. Home side: scored = home_goals,
-- away side: scored = away_goals.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
)
SELECT id AS match_id, home_club_id AS club_id, 'home' AS venue,
       home_goals AS goals_for, away_goals AS goals_against
FROM match_goals
UNION ALL
SELECT id, away_club_id, 'away', away_goals, home_goals
FROM match_goals
ORDER BY match_id, venue DESC;   -- 'home' sorts after 'away', so DESC puts home first
-- Expected result: 8 rows (4 matches × 2 clubs).
-- UNION (without ALL) also removes identical rows — it would do no harm here,
-- because match_id and club_id tell the rows apart, but it can be treacherous:
-- if you selected only goals_for and goals_against, both 0:0 rows (and both
-- 2:2 rows) would merge into one, leaving 6 rows out of 8. When you do not want
-- to remove duplicates, use UNION ALL (it is also faster).

-- Task 46: THE LEAGUE TABLE. It combines everything above:
-- a two-step CTE, UNION ALL, CASE (3 points for a win, 1 for a draw),
-- SUM, GROUP BY and sorting by points, goal difference and goals scored.
WITH match_goals AS (
    SELECT m.id,
           m.home_club_id,
           m.away_club_id,
           SUM(CASE WHEN p.club_id = m.home_club_id THEN 1 ELSE 0 END) AS home_goals,
           SUM(CASE WHEN p.club_id = m.away_club_id THEN 1 ELSE 0 END) AS away_goals
    FROM matches m
    LEFT JOIN goals g   ON g.match_id = m.id
    LEFT JOIN players p ON p.id = g.player_id
    GROUP BY m.id, m.home_club_id, m.away_club_id
),
club_matches AS (
    SELECT home_club_id AS club_id, home_goals AS goals_for, away_goals AS goals_against
    FROM match_goals
    UNION ALL
    SELECT away_club_id, away_goals, home_goals
    FROM match_goals
)
SELECT c.name                                                     AS club,
       COUNT(*)                                                   AS played,
       SUM(CASE WHEN cm.goals_for > cm.goals_against THEN 1 ELSE 0 END) AS won,
       SUM(CASE WHEN cm.goals_for = cm.goals_against THEN 1 ELSE 0 END) AS drawn,
       SUM(CASE WHEN cm.goals_for < cm.goals_against THEN 1 ELSE 0 END) AS lost,
       SUM(cm.goals_for) || ':' || SUM(cm.goals_against)          AS goals,
       SUM(cm.goals_for) - SUM(cm.goals_against)                  AS goal_diff,
       SUM(CASE
               WHEN cm.goals_for > cm.goals_against THEN 3
               WHEN cm.goals_for = cm.goals_against THEN 1
               ELSE 0
           END)                                                   AS points
FROM club_matches cm
INNER JOIN clubs c ON c.id = cm.club_id
GROUP BY c.id, c.name
ORDER BY points DESC, goal_diff DESC, SUM(cm.goals_for) DESC, c.name;
-- Expected result:
--   Grom Kamionka  2 played, 1-1-0, 4:3, +1, 4 pts
--   Orły Zalesie   2 played, 1-0-1, 4:3, +1, 3 pts
--   Iskra Dąbrowa  2 played, 0-2-0, 2:2,  0, 2 pts
--   Sokół Brzozów  2 played, 0-1-1, 1:3, -2, 1 pt
-- Note: a goal is credited to a club through players.club_id, i.e. the scorer's
-- CURRENT club. After the transfer in task 22 the table would change if the
-- transferred player had scored. That is why the spec suggests a separate
-- transfer history table as the next step (or storing club_id in goals).
