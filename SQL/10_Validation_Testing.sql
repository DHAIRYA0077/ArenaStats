-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    10_Validation_Testing.sql
-- Purpose: Tests Primary Key, UNIQUE, NOT NULL, FOREIGN KEY, CHECK, DEFAULT,
--          UPDATE, DELETE, and Referential Integrity rules.
-- Note:    Run in MySQL Workbench (or CLI with --force) so expected constraint
--          failures for negative test cases (TC-01 to TC-06, TC-10) can be
--          observed without halting the remaining test cases.
-- ============================================================================

USE arenastats_db;

-- ============================================================================
-- TC-01: Duplicate Primary Key Insertion
-- Expected Result: Fails with ERROR 1062 (23000): Duplicate entry '1' for key 'sports.PRIMARY'
-- ============================================================================
INSERT INTO Sports (sport_id, sport_name, category, max_players_per_team, scoring_unit)
VALUES (1, 'Duplicate Sport', 'Team', 11, 'Goals');

-- ============================================================================
-- TC-02A: Duplicate UNIQUE Value Insertion (Teams.short_code)
-- Expected Result: Fails with ERROR 1062 (23000): Duplicate entry 'BSFC' for key 'teams.uq_team_code'
-- ============================================================================
INSERT INTO Teams (team_name, short_code, sport_id, city, founded_year)
VALUES ('Bengaluru Duplicate FC', 'BSFC', 1, 'Bengaluru', 2020);

-- ============================================================================
-- TC-02B: Duplicate UNIQUE Jersey Number Within Same Team (Players.uq_team_jersey)
-- Expected Result: Fails with ERROR 1062 (23000): Duplicate entry '1-10' for key 'players.uq_team_jersey'
-- ============================================================================
INSERT INTO Players (first_name, last_name, date_of_birth, gender, nationality, jersey_number, playing_position, team_id)
VALUES ('Rohan', 'Verma', '2001-05-10', 'Male', 'India', 10, 'Forward', 1);

-- ============================================================================
-- TC-02C: Business Rule - A Team Cannot Play Against Itself (Match_Teams.uq_match_team)
-- Expected Result: Fails with ERROR 1062 (23000): Duplicate entry '8-7' for key 'match_teams.uq_match_team'
-- ============================================================================
INSERT INTO Match_Teams (match_id, team_id, team_side, team_score)
VALUES (8, 7, 'Away', 0);

-- ============================================================================
-- TC-03: NULL Insertion into NOT NULL Column (Players.first_name)
-- Expected Result: Fails with ERROR 1048 (23000): Column 'first_name' cannot be null
-- ============================================================================
INSERT INTO Players (first_name, last_name, date_of_birth, gender, nationality, jersey_number, playing_position, team_id)
VALUES (NULL, 'Kapoor', '2000-01-01', 'Male', 'India', 99, 'Defender', 1);

-- ============================================================================
-- TC-04: Invalid Foreign Key Insertion (Non-existent team_id = 999)
-- Expected Result: Fails with ERROR 1452 (23000): Cannot add or update a child row: a foreign key constraint fails
-- ============================================================================
INSERT INTO Players (first_name, last_name, date_of_birth, gender, nationality, jersey_number, playing_position, team_id)
VALUES ('Ghost', 'Player', '2000-03-15', 'Male', 'India', 45, 'Midfielder', 999);

-- ============================================================================
-- TC-05: Negative Score Insertion (Match_Teams.team_score = -4)
-- Expected Result: Fails with ERROR 3819 (HY000): Check constraint 'chk_team_score' is violated
-- ============================================================================
START TRANSACTION;
INSERT INTO Match_Teams (match_id, team_id, team_side, team_score)
VALUES (10, 4, 'Away', -4);
ROLLBACK;

-- ============================================================================
-- TC-06A: Invalid CHECK Constraint (Tournaments.end_date < start_date)
-- Expected Result: Fails with ERROR 3819 (HY000): Check constraint 'chk_tournament_dates' is violated
-- ============================================================================
INSERT INTO Tournaments (tournament_name, sport_id, season_year, start_date, end_date, format, prize_pool)
VALUES ('Invalid Date Cup', 1, 2026, '2026-08-20', '2026-08-10', 'Knockout', 50000.00);

-- ============================================================================
-- TC-06B: Invalid CHECK Constraint (Player_Performance.performance_rating > 10.0)
-- Expected Result: Fails with ERROR 3819 (HY000): Check constraint 'chk_perf_rating' is violated
-- ============================================================================
INSERT INTO Player_Performance (match_id, player_id, minutes_played, points_scored, performance_rating)
VALUES (8, 17, 40, 20, 12.5);

-- ============================================================================
-- TC-07: DEFAULT Value Verification (Transaction + ROLLBACK)
-- Expected Result: Succeeds; omitted columns receive their DEFAULT values.
-- ============================================================================
START TRANSACTION;
INSERT INTO Venues (venue_name, city, state, capacity, surface_type)
VALUES ('Default Test Stadium', 'Pune', 'Maharashtra', 18000, 'Natural Grass');

SELECT venue_name, country, venue_type
FROM Venues
WHERE venue_name = 'Default Test Stadium';
ROLLBACK;

-- ============================================================================
-- TC-08: UPDATE Operation Testing (Transaction + ROLLBACK)
-- Expected Result: Succeeds; capacity updates from 24000 to 26500, then rolls back cleanly.
-- ============================================================================
START TRANSACTION;
SELECT venue_id, venue_name, capacity AS before_capacity
FROM Venues WHERE venue_id = 4;

UPDATE Venues
SET capacity = 26500
WHERE venue_id = 4;

SELECT venue_id, venue_name, capacity AS after_capacity
FROM Venues WHERE venue_id = 4;
ROLLBACK;

-- ============================================================================
-- TC-09: DELETE Operation Testing (Transaction + ROLLBACK)
-- Expected Result: Succeeds; temporary row is inserted and deleted cleanly.
-- ============================================================================
START TRANSACTION;
INSERT INTO Sports (sport_name, category, max_players_per_team, scoring_unit)
VALUES ('Volleyball', 'Team', 6, 'Sets');

SELECT COUNT(*) AS count_before_delete FROM Sports WHERE sport_name = 'Volleyball';

DELETE FROM Sports WHERE sport_name = 'Volleyball';

SELECT COUNT(*) AS count_after_delete FROM Sports WHERE sport_name = 'Volleyball';
ROLLBACK;

-- ============================================================================
-- TC-10: Referential Integrity Testing (ON DELETE RESTRICT)
-- Expected Result: Fails with ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails
-- ============================================================================
DELETE FROM Teams WHERE team_id = 1;
DELETE FROM Sports WHERE sport_id = 1;
