-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    09_Views.sql
-- Purpose: Demonstrates CREATE VIEW, SELECT FROM VIEW, UPDATE VIEW, DROP VIEW.
-- ============================================================================

USE arenastats_db;

-- 1. CREATE VIEW (Analytical Join View): Complete Player Career Summary
CREATE OR REPLACE VIEW vw_player_career_stats AS
SELECT
    p.player_id,
    CONCAT(p.first_name, ' ', p.last_name) AS player_name,
    t.team_name,
    s.sport_name,
    p.playing_position,
    COUNT(pp.match_id) AS matches_played,
    COALESCE(SUM(pp.points_scored), 0) AS total_points,
    COALESCE(SUM(pp.assists), 0) AS total_assists,
    COALESCE(ROUND(AVG(pp.performance_rating), 2), 0.00) AS avg_rating
FROM Players p
INNER JOIN Teams t ON p.team_id = t.team_id
INNER JOIN Sports s ON t.sport_id = s.sport_id
LEFT JOIN Player_Performance pp ON p.player_id = pp.player_id
GROUP BY p.player_id, p.first_name, p.last_name, t.team_name, s.sport_name, p.playing_position;

-- 2. CREATE VIEW (Analytical Join View): Tournament Match Results Board
CREATE OR REPLACE VIEW vw_match_results_board AS
SELECT
    m.match_id,
    tr.tournament_name,
    s.sport_name,
    m.match_date,
    v.venue_name,
    mr.result_type,
    COALESCE(wt.team_name, 'Draw') AS winner_team,
    mr.margin_description
FROM Matches m
INNER JOIN Tournaments tr ON m.tournament_id = tr.tournament_id
INNER JOIN Sports s ON tr.sport_id = s.sport_id
INNER JOIN Venues v ON m.venue_id = v.venue_id
INNER JOIN Match_Results mr ON m.match_id = mr.match_id
LEFT JOIN Teams wt ON mr.winner_team_id = wt.team_id;

-- 3. CREATE VIEW (Updatable Single-Table View): Active Players Directory
-- Note: MySQL permits UPDATE through a view when it maps 1:1 to a single base
--       table without GROUP BY, DISTINCT, aggregates, or UNION.
CREATE OR REPLACE VIEW vw_active_players AS
SELECT
    player_id,
    first_name,
    last_name,
    jersey_number,
    playing_position,
    team_id,
    player_status
FROM Players
WHERE player_status = 'Active';

-- 4. SELECT FROM VIEW demonstrations
SELECT * FROM vw_player_career_stats
ORDER BY total_points DESC, avg_rating DESC
LIMIT 8;

SELECT * FROM vw_match_results_board
ORDER BY match_date ASC;

SELECT * FROM vw_active_players
WHERE team_id = 1;

-- 5. UPDATE VIEW demonstration (modifies underlying Players table through vw_active_players)
UPDATE vw_active_players
SET playing_position = 'Attacking Midfielder'
WHERE player_id = 2;

-- Verify the update reflected in both the view and the base Players table
SELECT player_id, first_name, last_name, playing_position
FROM vw_active_players
WHERE player_id = 2;

SELECT player_id, first_name, last_name, playing_position
FROM Players
WHERE player_id = 2;

-- 6. DROP VIEW demonstration (create a temporary view and drop it safely)
CREATE OR REPLACE VIEW vw_temp_venue_summary AS
SELECT venue_id, venue_name, city, capacity
FROM Venues;

SELECT * FROM vw_temp_venue_summary LIMIT 3;

DROP VIEW IF EXISTS vw_temp_venue_summary;

-- Verify persistent analytical views remain available
SHOW FULL TABLES IN arenastats_db WHERE TABLE_TYPE LIKE 'VIEW';
