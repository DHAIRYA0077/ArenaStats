-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    06_Aggregate_GroupBy.sql
-- Purpose: Demonstrates COUNT(), SUM(), AVG(), MIN(), MAX(), GROUP BY, HAVING.
-- ============================================================================

USE arenastats_db;

-- Query A1: COUNT(), SUM(), AVG(), MIN(), MAX() - Overall tournament prize pool summary
SELECT
    COUNT(*) AS total_tournaments,
    SUM(prize_pool) AS total_prize_money,
    ROUND(AVG(prize_pool), 2) AS average_prize_money,
    MIN(prize_pool) AS minimum_prize_money,
    MAX(prize_pool) AS maximum_prize_money
FROM Tournaments;

-- Query A2: Aggregate functions without GROUP BY - Venue capacity statistics
SELECT
    COUNT(*) AS total_venues,
    SUM(capacity) AS combined_seating_capacity,
    ROUND(AVG(capacity), 0) AS avg_venue_capacity,
    MIN(capacity) AS smallest_venue,
    MAX(capacity) AS largest_venue
FROM Venues;

-- Query A3: GROUP BY with COUNT() - Number of teams registered per sport
SELECT
    s.sport_name,
    COUNT(t.team_id) AS total_teams
FROM Sports s
LEFT JOIN Teams t ON s.sport_id = t.sport_id
GROUP BY s.sport_id, s.sport_name
ORDER BY total_teams DESC;

-- Query A4: GROUP BY with SUM(), AVG(), MAX() - Cumulative player performance summary
SELECT
    p.player_id,
    CONCAT(p.first_name, ' ', p.last_name) AS player_name,
    COUNT(pp.match_id) AS matches_played,
    SUM(pp.points_scored) AS total_points,
    SUM(pp.assists) AS total_assists,
    ROUND(AVG(pp.performance_rating), 2) AS avg_rating,
    MAX(pp.performance_rating) AS peak_rating
FROM Players p
INNER JOIN Player_Performance pp ON p.player_id = pp.player_id
GROUP BY p.player_id, p.first_name, p.last_name
ORDER BY total_points DESC, avg_rating DESC;

-- Query A5: GROUP BY + HAVING - Players who played at least 2 matches and averaged >= 8.0 rating
SELECT
    p.player_id,
    CONCAT(p.first_name, ' ', p.last_name) AS player_name,
    COUNT(pp.match_id) AS matches_played,
    SUM(pp.points_scored) AS total_points,
    ROUND(AVG(pp.performance_rating), 2) AS avg_rating
FROM Players p
INNER JOIN Player_Performance pp ON p.player_id = pp.player_id
GROUP BY p.player_id, p.first_name, p.last_name
HAVING COUNT(pp.match_id) >= 2 AND AVG(pp.performance_rating) >= 8.0
ORDER BY avg_rating DESC;

-- Query A6: GROUP BY + HAVING - Team standings summary for teams with >= 2 completed matches
SELECT
    t.team_id,
    t.team_name,
    COUNT(mt.match_id) AS matches_played,
    SUM(mt.team_score) AS total_scored,
    SUM(mt.points_awarded) AS league_points,
    ROUND(AVG(mt.team_score), 2) AS avg_score_per_match
FROM Teams t
INNER JOIN Match_Teams mt ON t.team_id = mt.team_id
INNER JOIN Matches m ON mt.match_id = m.match_id
WHERE m.match_status = 'Completed'
GROUP BY t.team_id, t.team_name
HAVING COUNT(mt.match_id) >= 2
ORDER BY league_points DESC, total_scored DESC;
