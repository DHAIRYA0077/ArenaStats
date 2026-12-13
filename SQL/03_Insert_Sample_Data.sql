-- ============================================================================
-- Project: ArenaStats - Sports Statistics and Performance Management System
-- File:    03_Insert_Sample_Data.sql
-- Purpose: Populates all 12 tables with realistic multi-sport sample records.
-- ============================================================================

USE arenastats_db;

-- 1. Sports (4 sports; Tennis intentionally has no teams to support JOIN/MINUS demos)
INSERT INTO Sports (sport_id, sport_name, category, max_players_per_team, scoring_unit, description) VALUES
(1, 'Football',     'Team', 11, 'Goals',  '11-a-side association football played over two 45-minute halves'),
(2, 'Basketball',   'Team',  5, 'Points', '5-a-side indoor court basketball played over four 12-minute quarters'),
(3, 'Field Hockey', 'Team', 11, 'Goals',  '11-a-side field hockey played on synthetic turf'),
(4, 'Tennis',       'Dual',  2, 'Sets',   'Singles and doubles racquet sport played on grass, clay, or hard courts');

-- 2. Venues (6 venues; Venue 6 has no matches scheduled to support OUTER JOIN demos)
INSERT INTO Venues (venue_id, venue_name, city, state, country, capacity, surface_type, venue_type) VALUES
(1, 'Salt Lake Arena',              'Kolkata',     'West Bengal',  'India', 68000, 'Natural Grass',   'Outdoor'),
(2, 'Indira Gandhi Indoor Arena',   'New Delhi',   'Delhi',        'India', 14348, 'Hardwood',        'Indoor'),
(3, 'Jawaharlal Nehru Stadium',     'Chennai',     'Tamil Nadu',   'India', 40000, 'Natural Grass',   'Outdoor'),
(4, 'Kanteerava Sports Complex',    'Bengaluru',   'Karnataka',    'India', 24000, 'Artificial Turf', 'Outdoor'),
(5, 'Netaji Indoor Court',          'Mumbai',      'Maharashtra',  'India', 12000, 'Hardwood',        'Indoor'),
(6, 'Gachibowli Athletics Complex', 'Hyderabad',   'Telangana',    'India', 30000, 'AstroTurf',       'Outdoor');

-- 3. Teams (9 teams; Team 4 MCFC has no home venue and no matches played yet)
INSERT INTO Teams (team_id, team_name, short_code, sport_id, city, founded_year, home_venue_id, team_status) VALUES
(1, 'Bengaluru Strikers FC', 'BSFC', 1, 'Bengaluru',   2013, 4,    'Active'),
(2, 'Kolkata Mariners FC',   'KMFC', 1, 'Kolkata',     2008, 1,    'Active'),
(3, 'Chennai Titans FC',     'CTFC', 1, 'Chennai',     2014, 3,    'Active'),
(4, 'Mumbai Coastals FC',    'MCFC', 1, 'Mumbai',      2016, NULL, 'Active'),
(5, 'Delhi Hoopers',         'DLHP', 2, 'New Delhi',   2015, 2,    'Active'),
(6, 'Mumbai Mavericks',      'MUMV', 2, 'Mumbai',      2017, 5,    'Active'),
(7, 'Bengaluru Dunkers',     'BNDK', 2, 'Bengaluru',   2019, 4,    'Active'),
(8, 'Punjab Blades',         'PNBL', 3, 'Chandigarh',  2012, NULL, 'Active'),
(9, 'Odisha Warriors',       'ODWR', 3, 'Bhubaneswar', 2014, NULL, 'Active');

-- 4. Coaches (8 coaches; Coach 8 is not yet assigned to any team)
INSERT INTO Coaches (coach_id, full_name, email, phone, nationality, license_level, experience_years) VALUES
(1, 'Vikramaditya Rao',    'vikram.rao@arenastats.in',    '+91-9810011001', 'India',     'Pro',     14),
(2, 'Subhashish Chatterjee','subhash.chat@arenastats.in', '+91-9810011002', 'India',     'Pro',     18),
(3, 'Carlos Mendoza',      'carlos.mendoza@arenastats.in','+91-9810011003', 'Spain',     'Pro',     16),
(4, 'Arvind Krishnan',     'arvind.k@arenastats.in',      '+91-9810011004', 'India',     'Level 3',  9),
(5, 'Marcus Vance',        'marcus.vance@arenastats.in',  '+91-9810011005', 'USA',       'Pro',     12),
(6, 'Rohan Deshmukh',      'rohan.d@arenastats.in',       '+91-9810011006', 'India',     'Level 3',  8),
(7, 'Harpreet Singh Gill', 'harpreet.gill@arenastats.in', '+91-9810011007', 'India',     'Pro',     15),
(8, 'Elena Ivanova',       'elena.i@arenastats.in',       '+91-9810011008', 'Serbia',    'Level 2',  6);

-- 5. Team_Coaches (M:N assignments; Coach 1 held two roles across time)
INSERT INTO Team_Coaches (team_coach_id, team_id, coach_id, coaching_role, start_date, end_date, is_active) VALUES
(1, 1, 1, 'Head Coach',       '2024-07-01', NULL,         TRUE),
(2, 1, 4, 'Assistant Coach',  '2024-07-01', NULL,         TRUE),
(3, 2, 2, 'Head Coach',       '2023-06-15', NULL,         TRUE),
(4, 3, 3, 'Head Coach',       '2024-08-01', NULL,         TRUE),
(5, 4, 4, 'Head Coach',       '2023-01-01', '2024-06-15', FALSE),
(6, 5, 5, 'Head Coach',       '2025-01-10', NULL,         TRUE),
(7, 6, 6, 'Head Coach',       '2025-01-15', NULL,         TRUE),
(8, 7, 5, 'Technical Analyst','2025-02-01', NULL,         TRUE),
(9, 8, 7, 'Head Coach',       '2024-05-01', NULL,         TRUE);

-- 6. Players (26 players across teams; unique jersey numbers per team)
INSERT INTO Players (player_id, first_name, last_name, date_of_birth, gender, nationality, jersey_number, playing_position, height_cm, weight_kg, team_id, player_status) VALUES
-- Bengaluru Strikers FC (team 1)
( 1, 'Aarav',     'Sharma',     '1999-04-12', 'Male', 'India',     10, 'Forward',          178.50, 72.00, 1, 'Active'),
( 2, 'Nikhil',    'Nair',       '2001-09-23', 'Male', 'India',      8, 'Midfielder',       175.00, 69.50, 1, 'Active'),
( 3, 'Kabir',     'Bhatia',     '1998-01-17', 'Male', 'India',      4, 'Defender',         183.20, 78.00, 1, 'Active'),
( 4, 'Gurpreet',  'Sandhu',     '1996-06-05', 'Male', 'India',      1, 'Goalkeeper',       191.00, 84.50, 1, 'Active'),
( 5, 'Siddharth', 'Menon',      '2002-11-30', 'Male', 'India',     17, 'Winger',           174.00, 67.00, 1, 'Injured'),

-- Kolkata Mariners FC (team 2)
( 6, 'Anirudh',   'Sen',        '1997-08-19', 'Male', 'India',      9, 'Forward',          180.00, 74.00, 2, 'Active'),
( 7, 'Ritwik',    'Bose',       '2000-02-14', 'Male', 'India',      7, 'Midfielder',       176.50, 70.00, 2, 'Active'),
( 8, 'Pritam',    'Das',        '1998-12-03', 'Male', 'India',      5, 'Defender',         182.00, 77.00, 2, 'Active'),
( 9, 'Sourav',    'Ghosh',      '1999-05-27', 'Male', 'India',     22, 'Goalkeeper',       188.00, 82.00, 2, 'Active'),
(10, 'Debjit',    'Roy',        '2003-03-09', 'Male', 'India',     19, 'Midfielder',       173.00, 66.50, 2, 'Active'),

-- Chennai Titans FC (team 3)
(11, 'Karthik',   'Subramanian','1998-07-11', 'Male', 'India',     11, 'Forward',          179.00, 73.50, 3, 'Active'),
(12, 'Pranav',    'Iyer',       '2000-10-21', 'Male', 'India',      6, 'Midfielder',       177.00, 71.00, 3, 'Active'),
(13, 'Lucas',     'Silva',      '1996-03-28', 'Male', 'Brazil',     3, 'Defender',         185.00, 80.00, 3, 'Active'),
(14, 'Vishal',    'Kulkarni',   '1999-08-02', 'Male', 'India',      1, 'Goalkeeper',       189.00, 83.00, 3, 'Active'),

-- Mumbai Coastals FC (team 4 - newly registered, 0 matches)
(15, 'Rhea',      'Fernandes',  '2001-01-15', 'Female','India',    10, 'Forward',          168.00, 60.00, 4, 'Active'),
(16, 'Zubin',     'Irani',      '2000-06-22', 'Male', 'India',     14, 'Midfielder',       176.00, 70.00, 4, 'Active'),

-- Delhi Hoopers (team 5)
(17, 'Amritpal',  'Dhillon',    '1997-11-04', 'Male', 'India',     23, 'Power Forward',    198.00, 95.00, 5, 'Active'),
(18, 'Vishesh',   'Bhriguvanshi','1995-09-13','Male', 'India',      9, 'Shooting Guard',   192.00, 86.00, 5, 'Active'),
(19, 'Sahil',     'Verma',      '2001-04-29', 'Male', 'India',      1, 'Point Guard',      184.00, 78.00, 5, 'Active'),

-- Mumbai Mavericks (team 6)
(20, 'Prashant',  'Rawat',      '1998-12-18', 'Male', 'India',     12, 'Center',           202.00, 99.00, 6, 'Active'),
(21, 'Yash',      'Patel',      '2000-07-07', 'Male', 'India',      5, 'Point Guard',      185.00, 79.00, 6, 'Active'),
(22, 'Darius',    'Cole',       '1996-02-25', 'Male', 'USA',       30, 'Small Forward',    196.00, 91.00, 6, 'Active'),

-- Bengaluru Dunkers (team 7)
(23, 'Tejas',     'Hegde',      '1999-10-08', 'Male', 'India',      7, 'Shooting Guard',   190.00, 84.00, 7, 'Active'),
(24, 'Rohan',     'Kamat',      '2001-05-16', 'Male', 'India',     15, 'Center',           200.00, 96.00, 7, 'Active'),

-- Punjab Blades & Odisha Warriors (teams 8 & 9 - Field Hockey)
(25, 'Manpreet',  'Saini',      '1997-03-19', 'Male', 'India',      8, 'Midfielder',       177.00, 73.00, 8, 'Active'),
(26, 'Dilpreet',  'Lakra',      '1999-08-26', 'Male', 'India',     10, 'Forward',          179.00, 75.00, 9, 'Active');

-- 7. Tournaments (4 tournaments)
INSERT INTO Tournaments (tournament_id, tournament_name, sport_id, season_year, start_date, end_date, format, prize_pool, status) VALUES
(1, 'Premier National Football League', 1, 2025, '2025-10-01', '2025-12-20', 'League',           5000000.00, 'Completed'),
(2, 'Pro Court Basketball Cup',         2, 2026, '2026-01-15', '2026-03-10', 'Round Robin',      2500000.00, 'Ongoing'),
(3, 'National Hockey Championship',     3, 2026, '2026-02-01', '2026-02-28', 'Knockout',         1500000.00, 'Completed'),
(4, 'Summer Youth Football Cup',        1, 2026, '2026-05-01', '2026-05-30', 'Group + Knockout', 1000000.00, 'Upcoming');

-- 8. Tournament_Teams
INSERT INTO Tournament_Teams (tournament_team_id, tournament_id, team_id, group_name, seed_number, registration_date) VALUES
( 1, 1, 1, 'League', 1, '2025-09-10'),
( 2, 1, 2, 'League', 2, '2025-09-11'),
( 3, 1, 3, 'League', 3, '2025-09-12'),
( 4, 2, 5, 'Pool A', 1, '2026-01-02'),
( 5, 2, 6, 'Pool A', 2, '2026-01-03'),
( 6, 2, 7, 'Pool A', 3, '2026-01-04'),
( 7, 3, 8, 'Knockout', 1, '2026-01-20'),
( 8, 3, 9, 'Knockout', 2, '2026-01-21'),
( 9, 4, 1, 'Group A', 1, '2026-04-05'),
(10, 4, 4, 'Group A', 2, '2026-04-06');

-- 9. Matches (10 matches: 8 Completed, 2 Scheduled)
INSERT INTO Matches (match_id, tournament_id, venue_id, match_date, start_time, round_name, match_status) VALUES
( 1, 1, 4, '2025-10-10', '19:30:00', 'Round 1',    'Completed'),
( 2, 1, 1, '2025-10-18', '19:30:00', 'Round 2',    'Completed'),
( 3, 1, 3, '2025-10-25', '17:30:00', 'Round 3',    'Completed'),
( 4, 1, 1, '2025-11-05', '19:30:00', 'Round 4',    'Completed'),
( 5, 1, 4, '2025-11-15', '19:30:00', 'Final',      'Completed'),
( 6, 2, 2, '2026-01-20', '18:00:00', 'Game 1',     'Completed'),
( 7, 2, 5, '2026-01-28', '20:00:00', 'Game 2',     'Completed'),
( 8, 2, 4, '2026-02-12', '18:30:00', 'Game 3',     'Scheduled'),
( 9, 3, 1, '2026-02-14', '16:00:00', 'Final',      'Completed'),
(10, 3, 3, '2026-02-22', '16:00:00', 'Exhibition', 'Scheduled');

-- 10. Match_Teams (2 rows per match: one Home, one Away)
INSERT INTO Match_Teams (match_team_id, match_id, team_id, team_side, team_score, points_awarded) VALUES
-- Match 1: BSFC (Home) 2 vs KMFC (Away) 1
( 1,  1, 1, 'Home',  2, 3.0),
( 2,  1, 2, 'Away',  1, 0.0),
-- Match 2: KMFC (Home) 3 vs CTFC (Away) 0
( 3,  2, 2, 'Home',  3, 3.0),
( 4,  2, 3, 'Away',  0, 0.0),
-- Match 3: CTFC (Home) 1 vs BSFC (Away) 2
( 5,  3, 3, 'Home',  1, 0.0),
( 6,  3, 1, 'Away',  2, 3.0),
-- Match 4: KMFC (Home) 2 vs BSFC (Away) 1
( 7,  4, 2, 'Home',  2, 3.0),
( 8,  4, 1, 'Away',  1, 0.0),
-- Match 5: BSFC (Home) 1 vs CTFC (Away) 1 (Draw)
( 9,  5, 1, 'Home',  1, 1.0),
(10,  5, 3, 'Away',  1, 1.0),
-- Match 6: DLHP (Home) 88 vs MUMV (Away) 82
(11,  6, 5, 'Home', 88, 2.0),
(12,  6, 6, 'Away', 82, 0.0),
-- Match 7: MUMV (Home) 95 vs BNDK (Away) 91
(13,  7, 6, 'Home', 95, 2.0),
(14,  7, 7, 'Away', 91, 0.0),
-- Match 8: BNDK (Home) vs DLHP (Away) [Scheduled]
(15,  8, 7, 'Home',  0, 0.0),
(16,  8, 5, 'Away',  0, 0.0),
-- Match 9: PNBL (Home) 4 vs ODWR (Away) 2
(17,  9, 8, 'Home',  4, 3.0),
(18,  9, 9, 'Away',  2, 0.0),
-- Match 10: ODWR (Home) vs PNBL (Away) [Scheduled]
(19, 10, 9, 'Home',  0, 0.0),
(20, 10, 8, 'Away',  0, 0.0);

-- 11. Match_Results (1:1 for the 8 Completed matches)
INSERT INTO Match_Results (result_id, match_id, winner_team_id, result_type, margin_description, player_of_match_id) VALUES
(1, 1, 1,    'Win',  'Bengaluru Strikers FC won by 1 goal',   1),
(2, 2, 2,    'Win',  'Kolkata Mariners FC won by 3 goals',    6),
(3, 3, 1,    'Win',  'Bengaluru Strikers FC won by 1 goal',   2),
(4, 4, 2,    'Win',  'Kolkata Mariners FC won by 1 goal',     7),
(5, 5, NULL, 'Draw', 'Match ended in a 1-1 draw',             4),
(6, 6, 5,    'Win',  'Delhi Hoopers won by 6 points',        17),
(7, 7, 6,    'Win',  'Mumbai Mavericks won by 4 points',     22),
(8, 9, 8,    'Win',  'Punjab Blades won by 2 goals',         25);

-- 12. Player_Performance (realistic stats across Completed matches)
INSERT INTO Player_Performance (match_id, player_id, minutes_played, points_scored, assists, rebounds_or_saves, fouls_committed, yellow_cards, red_cards, performance_rating) VALUES
-- Match 1: BSFC (2) vs KMFC (1)
(1,  1, 90, 2, 0, 0, 1, 0, 0, 9.2),
(1,  2, 88, 0, 2, 0, 2, 1, 0, 8.4),
(1,  3, 90, 0, 0, 3, 2, 0, 0, 7.6),
(1,  4, 90, 0, 0, 5, 0, 0, 0, 8.1),
(1,  6, 90, 1, 0, 0, 1, 0, 0, 7.8),
(1,  7, 85, 0, 1, 0, 3, 1, 0, 7.2),
(1,  9, 90, 0, 0, 4, 0, 0, 0, 6.9),

-- Match 2: KMFC (3) vs CTFC (0)
(2,  6, 90, 2, 1, 0, 0, 0, 0, 9.5),
(2,  7, 90, 1, 1, 0, 1, 0, 0, 8.6),
(2,  8, 90, 0, 0, 4, 1, 0, 0, 8.0),
(2,  9, 90, 0, 0, 3, 0, 0, 0, 7.9),
(2, 11, 90, 0, 0, 0, 2, 1, 0, 6.2),
(2, 12, 82, 0, 0, 0, 3, 0, 0, 6.0),
(2, 14, 90, 0, 0, 6, 0, 0, 0, 7.1),

-- Match 3: CTFC (1) vs BSFC (2)
(3, 11, 90, 1, 0, 0, 1, 0, 0, 7.5),
(3, 12, 90, 0, 1, 0, 2, 1, 0, 7.0),
(3, 13, 90, 0, 0, 4, 3, 0, 0, 6.8),
(3,  1, 86, 1, 1, 0, 1, 0, 0, 8.7),
(3,  2, 90, 1, 1, 0, 1, 0, 0, 9.0),
(3,  4, 90, 0, 0, 4, 0, 0, 0, 7.7),

-- Match 4: KMFC (2) vs BSFC (1)
(4,  6, 90, 1, 1, 0, 2, 0, 0, 8.5),
(4,  7, 90, 1, 1, 0, 1, 0, 0, 9.1),
(4,  8, 90, 0, 0, 5, 2, 1, 0, 7.8),
(4,  1, 90, 1, 0, 0, 2, 0, 0, 7.9),
(4,  3, 84, 0, 0, 3, 4, 1, 1, 5.8),

-- Match 5: BSFC (1) vs CTFC (1)
(5,  1, 90, 1, 0, 0, 1, 0, 0, 8.0),
(5,  4, 90, 0, 0, 7, 0, 0, 0, 8.9),
(5, 11, 90, 1, 0, 0, 2, 0, 0, 7.8),
(5, 14, 90, 0, 0, 5, 0, 0, 0, 8.2),

-- Match 6: DLHP (88) vs MUMV (82)
(6, 17, 38, 28, 4, 11, 2, 0, 0, 9.3),
(6, 18, 36, 24, 6,  3, 1, 0, 0, 8.6),
(6, 19, 34, 14, 9,  2, 3, 0, 0, 7.9),
(6, 20, 35, 20, 2, 12, 4, 0, 0, 8.1),
(6, 21, 36, 18, 8,  3, 2, 0, 0, 7.7),
(6, 22, 38, 26, 3,  7, 3, 0, 0, 8.4),

-- Match 7: MUMV (95) vs BNDK (91)
(7, 22, 40, 32, 5,  8, 2, 0, 0, 9.4),
(7, 20, 34, 21, 1, 10, 3, 0, 0, 8.2),
(7, 23, 39, 29, 4,  4, 2, 0, 0, 8.8),
(7, 24, 37, 22, 2, 13, 4, 0, 0, 8.3),

-- Match 9: PNBL (4) vs ODWR (2)
(9, 25, 60,  2, 2,  0, 1, 0, 0, 9.1),
(9, 26, 60,  2, 0,  0, 2, 1, 0, 8.0);
