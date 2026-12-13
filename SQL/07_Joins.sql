-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    07_Joins.sql
-- Purpose: Demonstrates INNER JOIN, LEFT JOIN, RIGHT JOIN, and
--          FULL OUTER JOIN equivalent using UNION in MySQL.
-- ============================================================================

USE arenastats_db;

-- Query J1: INNER JOIN (Multi-table) - Complete match scoreboard with tournament, venue, and winner
SELECT
    m.match_id,
    tr.tournament_name,
    m.match_date,
    v.venue_name,
    MAX(CASE WHEN mt.team_side = 'Home' THEN t.team_name END) AS home_team,
    MAX(CASE WHEN mt.team_side = 'Home' THEN mt.team_score END) AS home_score,
    MAX(CASE WHEN mt.team_side = 'Away' THEN t.team_name END) AS away_team,
    MAX(CASE WHEN mt.team_side = 'Away' THEN mt.team_score END) AS away_score,
    mr.result_type,
    COALESCE(wt.team_name, 'Draw / No Winner') AS winner_team
FROM Matches m
INNER JOIN Tournaments tr ON m.tournament_id = tr.tournament_id
INNER JOIN Venues v ON m.venue_id = v.venue_id
INNER JOIN Match_Teams mt ON m.match_id = mt.match_id
INNER JOIN Teams t ON mt.team_id = t.team_id
INNER JOIN Match_Results mr ON m.match_id = mr.match_id
LEFT JOIN Teams wt ON mr.winner_team_id = wt.team_id
GROUP BY m.match_id, tr.tournament_name, m.match_date, v.venue_name, mr.result_type, wt.team_name
ORDER BY m.match_date ASC;

-- Query J2: LEFT JOIN - Show ALL teams and their match counts (including teams with 0 matches, e.g., MCFC)
SELECT
    t.team_id,
    t.team_name,
    s.sport_name,
    COUNT(mt.match_id) AS matches_scheduled_or_played,
    COALESCE(SUM(mt.points_awarded), 0.0) AS total_points
FROM Teams t
INNER JOIN Sports s ON t.sport_id = s.sport_id
LEFT JOIN Match_Teams mt ON t.team_id = mt.team_id
GROUP BY t.team_id, t.team_name, s.sport_name
ORDER BY matches_scheduled_or_played DESC, t.team_name ASC;

-- Query J3: LEFT JOIN - Show ALL matches and their results (Scheduled matches show NULL result columns)
SELECT
    m.match_id,
    m.match_date,
    m.round_name,
    m.match_status,
    mr.result_type,
    mr.margin_description
FROM Matches m
LEFT JOIN Match_Results mr ON m.match_id = mr.match_id
ORDER BY m.match_id ASC;

-- Query J4: RIGHT JOIN - Show ALL venues and any matches hosted (including unused Gachibowli Complex)
SELECT
    v.venue_id,
    v.venue_name,
    v.city,
    m.match_id,
    m.match_date,
    m.match_status
FROM Matches m
RIGHT JOIN Venues v ON m.venue_id = v.venue_id
ORDER BY v.venue_id ASC, m.match_date ASC;

-- Query J5: FULL OUTER JOIN equivalent in MySQL using LEFT JOIN UNION RIGHT JOIN
-- Lists all Teams and all Coaches across Team_Coaches, preserving unassigned teams AND unassigned coaches
SELECT
    t.team_id,
    t.team_name,
    tc.coaching_role,
    tc.is_active,
    c.coach_id,
    c.full_name AS coach_name
FROM Teams t
LEFT JOIN Team_Coaches tc ON t.team_id = tc.team_id
LEFT JOIN Coaches c ON tc.coach_id = c.coach_id

UNION

SELECT
    t.team_id,
    t.team_name,
    tc.coaching_role,
    tc.is_active,
    c.coach_id,
    c.full_name AS coach_name
FROM Teams t
RIGHT JOIN Team_Coaches tc ON t.team_id = tc.team_id
RIGHT JOIN Coaches c ON tc.coach_id = c.coach_id
ORDER BY team_id IS NULL, team_id ASC, coach_id ASC;
