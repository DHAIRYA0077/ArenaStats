-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    04_Alter_Update_Delete.sql
-- Purpose: Demonstrates ALTER TABLE (ADD COLUMN, MODIFY COLUMN, ADD CONSTRAINT),
--          safe DROP TABLE on a demonstration table, and DML (UPDATE, DELETE).
-- ============================================================================

USE arenastats_db;

-- ============================================================================
-- PART A: ALTER TABLE DEMONSTRATIONS
-- ============================================================================

-- 1. ADD COLUMN: Add a tournament title sponsor column to Tournaments
ALTER TABLE Tournaments
    ADD COLUMN sponsor_name VARCHAR(80) NULL AFTER format;

-- Populate existing rows before enforcing NOT NULL
UPDATE Tournaments
SET sponsor_name = 'Independent Sponsor'
WHERE sponsor_name IS NULL;

-- 2. MODIFY COLUMN: Expand sponsor_name length and enforce NOT NULL DEFAULT
ALTER TABLE Tournaments
    MODIFY COLUMN sponsor_name VARCHAR(120) NOT NULL DEFAULT 'Independent Sponsor';

-- 3. ADD CONSTRAINT: Ensure tournament prize_pool is non-negative
ALTER TABLE Tournaments
    ADD CONSTRAINT chk_prize_pool_nonneg CHECK (prize_pool >= 0.00);

-- Verify updated Tournaments table structure
DESCRIBE Tournaments;

-- ============================================================================
-- PART B: SAFE DROP TABLE DEMONSTRATION
-- ============================================================================

-- Create a temporary staging table specifically to demonstrate DROP TABLE safely
CREATE TABLE Temp_Schedule_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    action_note VARCHAR(150) NOT NULL,
    logged_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO Temp_Schedule_Audit (action_note)
VALUES ('Temporary audit entry created before DROP TABLE demonstration');

SELECT * FROM Temp_Schedule_Audit;

-- Safely drop the temporary demonstration table without touching core tables
DROP TABLE IF EXISTS Temp_Schedule_Audit;

-- Confirm Temp_Schedule_Audit no longer exists
SHOW TABLES;

-- ============================================================================
-- PART C: DATA MODIFICATION (UPDATE & DELETE)
-- ============================================================================

-- 1. UPDATE demonstration: Update sponsor_name for Tournament 1 and 2
UPDATE Tournaments
SET sponsor_name = 'Apex Athletics Group'
WHERE tournament_id = 1;

UPDATE Tournaments
SET sponsor_name = 'CourtKing Sports Media'
WHERE tournament_id = 2;

-- 2. UPDATE demonstration: Reschedule Match 8 start time by 30 minutes
UPDATE Matches
SET start_time = '19:00:00'
WHERE match_id = 8 AND match_status = 'Scheduled';

-- 3. UPDATE demonstration: Recover injured player (player_id = 5) back to Active
UPDATE Players
SET player_status = 'Active'
WHERE player_id = 5;

SELECT tournament_id, tournament_name, sponsor_name FROM Tournaments;
SELECT match_id, match_date, start_time, match_status FROM Matches WHERE match_id = 8;
SELECT player_id, first_name, last_name, player_status FROM Players WHERE player_id = 5;

-- 4. DELETE demonstration: Insert a temporary coach record and delete it cleanly
INSERT INTO Coaches (full_name, email, phone, nationality, license_level, experience_years)
VALUES ('Temporary Trial Coach', 'temp.coach@arenastats.in', '+91-9999999999', 'India', 'Level 1', 2);

SELECT coach_id, full_name, email FROM Coaches WHERE email = 'temp.coach@arenastats.in';

DELETE FROM Coaches
WHERE email = 'temp.coach@arenastats.in';

-- Verify deletion
SELECT COUNT(*) AS remaining_temp_coaches
FROM Coaches
WHERE email = 'temp.coach@arenastats.in';
