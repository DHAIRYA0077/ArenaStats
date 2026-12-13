-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    02_Create_Tables.sql
-- Purpose: Defines all 12 normalized relational tables with PK, FK, UNIQUE,
--          NOT NULL, CHECK, and DEFAULT constraints enforcing business rules.
-- ============================================================================

USE arenastats_db;

-- 1. Sports Management
CREATE TABLE Sports (
    sport_id INT AUTO_INCREMENT PRIMARY KEY,
    sport_name VARCHAR(50) NOT NULL,
    category ENUM('Team', 'Individual', 'Dual') NOT NULL DEFAULT 'Team',
    max_players_per_team INT NOT NULL,
    scoring_unit VARCHAR(30) NOT NULL DEFAULT 'Points',
    description TEXT,
    CONSTRAINT uq_sport_name UNIQUE (sport_name),
    CONSTRAINT chk_max_players CHECK (max_players_per_team BETWEEN 1 AND 30)
);

-- 2. Venue Management (supporting Matches and Teams)
CREATE TABLE Venues (
    venue_id INT AUTO_INCREMENT PRIMARY KEY,
    venue_name VARCHAR(100) NOT NULL,
    city VARCHAR(60) NOT NULL,
    state VARCHAR(60) NOT NULL,
    country VARCHAR(60) NOT NULL DEFAULT 'India',
    capacity INT NOT NULL,
    surface_type VARCHAR(40) NOT NULL,
    venue_type ENUM('Indoor', 'Outdoor', 'Hybrid') NOT NULL DEFAULT 'Outdoor',
    CONSTRAINT uq_venue_city UNIQUE (venue_name, city),
    CONSTRAINT chk_venue_capacity CHECK (capacity > 0)
);

-- 3. Team Management
CREATE TABLE Teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(80) NOT NULL,
    short_code VARCHAR(10) NOT NULL,
    sport_id INT NOT NULL,
    city VARCHAR(60) NOT NULL,
    founded_year YEAR NOT NULL,
    home_venue_id INT NULL,
    team_status ENUM('Active', 'Inactive', 'Suspended') NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_team_code UNIQUE (short_code),
    CONSTRAINT uq_team_sport UNIQUE (team_name, sport_id),
    CONSTRAINT fk_teams_sport FOREIGN KEY (sport_id)
        REFERENCES Sports(sport_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_teams_venue FOREIGN KEY (home_venue_id)
        REFERENCES Venues(venue_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 4. Coach Management
CREATE TABLE Coaches (
    coach_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    license_level ENUM('Level 1', 'Level 2', 'Level 3', 'Pro') NOT NULL DEFAULT 'Level 2',
    experience_years INT NOT NULL DEFAULT 0,
    CONSTRAINT uq_coach_email UNIQUE (email),
    CONSTRAINT chk_coach_exp CHECK (experience_years BETWEEN 0 AND 60)
);

-- 5. Team-Coach Assignment (M:N junction between Teams and Coaches)
CREATE TABLE Team_Coaches (
    team_coach_id INT AUTO_INCREMENT PRIMARY KEY,
    team_id INT NOT NULL,
    coach_id INT NOT NULL,
    coaching_role ENUM('Head Coach', 'Assistant Coach', 'Fitness Coach', 'Technical Analyst')
        NOT NULL DEFAULT 'Head Coach',
    start_date DATE NOT NULL,
    end_date DATE NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_coach_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT uq_team_coach_role_start UNIQUE (team_id, coach_id, coaching_role, start_date),
    CONSTRAINT fk_tc_team FOREIGN KEY (team_id)
        REFERENCES Teams(team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tc_coach FOREIGN KEY (coach_id)
        REFERENCES Coaches(coach_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 6. Player Management
CREATE TABLE Players (
    player_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    jersey_number INT NOT NULL,
    playing_position VARCHAR(40) NOT NULL,
    height_cm DECIMAL(5,2) NULL,
    weight_kg DECIMAL(5,2) NULL,
    team_id INT NOT NULL,
    player_status ENUM('Active', 'Injured', 'Suspended', 'Retired') NOT NULL DEFAULT 'Active',
    CONSTRAINT chk_jersey_range CHECK (jersey_number BETWEEN 1 AND 99),
    CONSTRAINT chk_player_height CHECK (height_cm IS NULL OR height_cm BETWEEN 100.00 AND 250.00),
    CONSTRAINT chk_player_weight CHECK (weight_kg IS NULL OR weight_kg BETWEEN 35.00 AND 180.00),
    CONSTRAINT uq_team_jersey UNIQUE (team_id, jersey_number),
    CONSTRAINT fk_players_team FOREIGN KEY (team_id)
        REFERENCES Teams(team_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 7. Tournament Management
CREATE TABLE Tournaments (
    tournament_id INT AUTO_INCREMENT PRIMARY KEY,
    tournament_name VARCHAR(120) NOT NULL,
    sport_id INT NOT NULL,
    season_year INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    format ENUM('League', 'Knockout', 'Round Robin', 'Group + Knockout') NOT NULL DEFAULT 'League',
    prize_pool DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    status ENUM('Upcoming', 'Ongoing', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Upcoming',
    CONSTRAINT chk_season_year CHECK (season_year BETWEEN 2000 AND 2100),
    CONSTRAINT chk_tournament_dates CHECK (end_date >= start_date),
    CONSTRAINT uq_tournament_season UNIQUE (tournament_name, season_year),
    CONSTRAINT fk_tournaments_sport FOREIGN KEY (sport_id)
        REFERENCES Sports(sport_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 8. Tournament Team Registration (M:N junction between Tournaments and Teams)
CREATE TABLE Tournament_Teams (
    tournament_team_id INT AUTO_INCREMENT PRIMARY KEY,
    tournament_id INT NOT NULL,
    team_id INT NOT NULL,
    group_name VARCHAR(20) NOT NULL DEFAULT 'Group A',
    seed_number INT NULL,
    registration_date DATE NOT NULL,
    CONSTRAINT chk_seed_positive CHECK (seed_number IS NULL OR seed_number >= 1),
    CONSTRAINT uq_tournament_team UNIQUE (tournament_id, team_id),
    CONSTRAINT fk_tt_tournament FOREIGN KEY (tournament_id)
        REFERENCES Tournaments(tournament_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_tt_team FOREIGN KEY (team_id)
        REFERENCES Teams(team_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 9. Match Management
CREATE TABLE Matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    tournament_id INT NOT NULL,
    venue_id INT NOT NULL,
    match_date DATE NOT NULL,
    start_time TIME NOT NULL,
    round_name VARCHAR(50) NOT NULL DEFAULT 'League Stage',
    match_status ENUM('Scheduled', 'Completed', 'Postponed', 'Cancelled') NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT chk_match_date CHECK (match_date >= '2020-01-01'),
    CONSTRAINT fk_matches_tournament FOREIGN KEY (tournament_id)
        REFERENCES Tournaments(tournament_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_matches_venue FOREIGN KEY (venue_id)
        REFERENCES Venues(venue_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 10. Match Participation (M:N junction between Matches and Teams)
--     uq_match_team prevents a team from playing against itself.
--     uq_match_side ensures at most one Home and one Away side per match.
CREATE TABLE Match_Teams (
    match_team_id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT NOT NULL,
    team_id INT NOT NULL,
    team_side ENUM('Home', 'Away') NOT NULL,
    team_score INT NOT NULL DEFAULT 0,
    points_awarded DECIMAL(4,1) NOT NULL DEFAULT 0.0,
    CONSTRAINT chk_team_score CHECK (team_score >= 0),
    CONSTRAINT chk_points_awarded CHECK (points_awarded >= 0.0),
    CONSTRAINT uq_match_team UNIQUE (match_id, team_id),
    CONSTRAINT uq_match_side UNIQUE (match_id, team_side),
    CONSTRAINT fk_mt_match FOREIGN KEY (match_id)
        REFERENCES Matches(match_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_mt_team FOREIGN KEY (team_id)
        REFERENCES Teams(team_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- 11. Match Results Management (1:1 relationship with Matches)
CREATE TABLE Match_Results (
    result_id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT NOT NULL,
    winner_team_id INT NULL,
    result_type ENUM('Win', 'Draw', 'No Result', 'Forfeit') NOT NULL,
    margin_description VARCHAR(120) NOT NULL,
    player_of_match_id INT NULL,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_result_match UNIQUE (match_id),
    CONSTRAINT fk_mr_match FOREIGN KEY (match_id)
        REFERENCES Matches(match_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_mr_winner FOREIGN KEY (winner_team_id)
        REFERENCES Teams(team_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_mr_potm FOREIGN KEY (player_of_match_id)
        REFERENCES Players(player_id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- 12. Player Performance Management (M:N junction between Players and Matches)
CREATE TABLE Player_Performance (
    performance_id INT AUTO_INCREMENT PRIMARY KEY,
    match_id INT NOT NULL,
    player_id INT NOT NULL,
    minutes_played INT NOT NULL DEFAULT 0,
    points_scored INT NOT NULL DEFAULT 0,
    assists INT NOT NULL DEFAULT 0,
    rebounds_or_saves INT NOT NULL DEFAULT 0,
    fouls_committed INT NOT NULL DEFAULT 0,
    yellow_cards INT NOT NULL DEFAULT 0,
    red_cards INT NOT NULL DEFAULT 0,
    performance_rating DECIMAL(3,1) NOT NULL DEFAULT 6.0,
    CONSTRAINT chk_minutes_played CHECK (minutes_played BETWEEN 0 AND 180),
    CONSTRAINT chk_points_scored CHECK (points_scored >= 0),
    CONSTRAINT chk_assists CHECK (assists >= 0),
    CONSTRAINT chk_rebounds_saves CHECK (rebounds_or_saves >= 0),
    CONSTRAINT chk_fouls CHECK (fouls_committed >= 0),
    CONSTRAINT chk_yellow_cards CHECK (yellow_cards >= 0),
    CONSTRAINT chk_red_cards CHECK (red_cards BETWEEN 0 AND 1),
    CONSTRAINT chk_perf_rating CHECK (performance_rating BETWEEN 0.0 AND 10.0),
    CONSTRAINT uq_match_player UNIQUE (match_id, player_id),
    CONSTRAINT fk_pp_match FOREIGN KEY (match_id)
        REFERENCES Matches(match_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_pp_player FOREIGN KEY (player_id)
        REFERENCES Players(player_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Verify created tables
SHOW TABLES;
