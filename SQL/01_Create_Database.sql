-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    01_Create_Database.sql
-- Purpose: Creates a clean ArenaStats database and selects it for execution.
-- Target:  MySQL 8.0+ (MySQL Workbench compatible)
-- ============================================================================

DROP DATABASE IF EXISTS arenastats_db;

CREATE DATABASE arenastats_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE arenastats_db;

-- Verify the active database
SELECT DATABASE() AS active_database;
