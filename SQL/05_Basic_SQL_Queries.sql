-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    05_Basic_SQL_Queries.sql
-- Purpose: Demonstrates SELECT, WHERE, ORDER BY, DISTINCT, and LIMIT.
-- ============================================================================

USE arenastats_db;

-- Query B1: Basic SELECT - List all registered sports and their scoring rules
SELECT sport_id, sport_name, category, max_players_per_team, scoring_unit
FROM Sports;

-- Query B2: SELECT with WHERE - Find all active players belonging to Team 1 (BSFC)
SELECT player_id, first_name, last_name, jersey_number, playing_position, player_status
FROM Players
WHERE team_id = 1 AND player_status = 'Active';

-- Query B3: WHERE with range and IN - Find large outdoor or hybrid venues (capacity >= 25,000)
SELECT venue_id, venue_name, city, capacity, venue_type
FROM Venues
WHERE capacity >= 25000 AND venue_type IN ('Outdoor', 'Hybrid');

-- Query B4: ORDER BY (multiple columns) - List coaches ordered by experience (highest first), then name
SELECT coach_id, full_name, nationality, license_level, experience_years
FROM Coaches
ORDER BY experience_years DESC, full_name ASC;

-- Query B5: DISTINCT - Retrieve unique playing positions across all registered players
SELECT DISTINCT playing_position
FROM Players
ORDER BY playing_position ASC;

-- Query B6: DISTINCT on multiple columns - Unique city and venue type combinations
SELECT DISTINCT city, venue_type
FROM Venues
ORDER BY city ASC;

-- Query B7: ORDER BY + LIMIT - Top 5 highest-rated individual player performances
SELECT performance_id, match_id, player_id, points_scored, assists, performance_rating
FROM Player_Performance
ORDER BY performance_rating DESC, points_scored DESC
LIMIT 5;

-- Query B8: WHERE + ORDER BY + LIMIT - Most recent 3 completed matches
SELECT match_id, tournament_id, venue_id, match_date, round_name, match_status
FROM Matches
WHERE match_status = 'Completed'
ORDER BY match_date DESC
LIMIT 3;
