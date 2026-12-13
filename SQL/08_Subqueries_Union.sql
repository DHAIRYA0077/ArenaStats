-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    08_Subqueries_Union.sql
-- Purpose: Demonstrates Nested Queries, Subqueries, Correlated Subqueries,
--          UNION, INTERSECT equivalent (EXISTS / INNER JOIN), and
--          MINUS equivalent (NOT EXISTS / LEFT JOIN).
-- ============================================================================

USE arenastats_db;

-- Query S1: Simple Subquery (WHERE scalar) - Venues with above-average seating capacity
SELECT venue_id, venue_name, city, capacity
FROM Venues
WHERE capacity > (
    SELECT AVG(capacity)
    FROM Venues
)
ORDER BY capacity DESC;

-- Query S2: Nested Subquery (Multi-level IN) - Players who won "Player of the Match" in Completed League tournaments
SELECT player_id, CONCAT(first_name, ' ', last_name) AS player_name, playing_position, team_id
FROM Players
WHERE player_id IN (
    SELECT player_of_match_id
    FROM Match_Results
    WHERE match_id IN (
        SELECT match_id
        FROM Matches
        WHERE tournament_id IN (
            SELECT tournament_id
            FROM Tournaments
            WHERE status = 'Completed'
        )
    )
)
ORDER BY player_id ASC;

-- Query S3: Correlated Subquery - Players whose performance rating in a match exceeded their own team's match average
SELECT
    pp.match_id,
    p.player_id,
    CONCAT(p.first_name, ' ', p.last_name) AS player_name,
    t.team_name,
    pp.performance_rating
FROM Player_Performance pp
INNER JOIN Players p ON pp.player_id = p.player_id
INNER JOIN Teams t ON p.team_id = t.team_id
WHERE pp.performance_rating > (
    SELECT AVG(pp2.performance_rating)
    FROM Player_Performance pp2
    INNER JOIN Players p2 ON pp2.player_id = p2.player_id
    WHERE pp2.match_id = pp.match_id
      AND p2.team_id = p.team_id
)
ORDER BY pp.match_id ASC, pp.performance_rating DESC;

-- Query S4: Correlated Subquery in SELECT - Each sport with its count of tournaments and teams
SELECT
    s.sport_name,
    (SELECT COUNT(*) FROM Teams t WHERE t.sport_id = s.sport_id) AS registered_teams,
    (SELECT COUNT(*) FROM Tournaments tr WHERE tr.sport_id = s.sport_id) AS total_tournaments
FROM Sports s
ORDER BY s.sport_id;

-- Query S5: UNION - Unified directory of all Sports Personnel (Players and Coaches)
SELECT
    'Player' AS role_category,
    CONCAT(first_name, ' ', last_name) AS person_name,
    nationality,
    playing_position AS specialization
FROM Players

UNION

SELECT
    'Coach' AS role_category,
    full_name AS person_name,
    nationality,
    license_level AS specialization
FROM Coaches
ORDER BY role_category ASC, person_name ASC;

-- Query S6: INTERSECT equivalent using EXISTS
-- Teams that are registered in a Tournament AND have at least one active Head Coach
SELECT t.team_id, t.team_name, t.short_code
FROM Teams t
WHERE EXISTS (
    SELECT 1
    FROM Tournament_Teams tt
    WHERE tt.team_id = t.team_id
)
AND EXISTS (
    SELECT 1
    FROM Team_Coaches tc
    WHERE tc.team_id = t.team_id
      AND tc.coaching_role = 'Head Coach'
      AND tc.is_active = TRUE
)
ORDER BY t.team_id;

-- Query S7: MINUS (Set Difference) equivalent using NOT EXISTS
-- Players who are registered in the system but have NEVER recorded a Player_Performance entry
SELECT
    p.player_id,
    CONCAT(p.first_name, ' ', p.last_name) AS player_name,
    t.team_name,
    p.playing_position,
    p.player_status
FROM Players p
INNER JOIN Teams t ON p.team_id = t.team_id
WHERE NOT EXISTS (
    SELECT 1
    FROM Player_Performance pp
    WHERE pp.player_id = p.player_id
)
ORDER BY p.player_id;

-- Query S8: MINUS equivalent using LEFT JOIN ... IS NULL
-- Sports in the catalog that currently have zero registered teams
SELECT s.sport_id, s.sport_name, s.category
FROM Sports s
LEFT JOIN Teams t ON s.sport_id = t.sport_id
WHERE t.team_id IS NULL;
