# ArenaStats – Data Dictionary

This document provides a complete Data Dictionary for all **12 relational tables** in `arenastats_db` (reflecting the final schema after `04_Alter_Update_Delete.sql`).

---

## Table 1: `Sports`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Sports | `sport_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each sport |
| Sports | `sport_name` | `VARCHAR(50)` | `NOT NULL`, `UNIQUE` | — | Official name of the sport (e.g., Football, Basketball) |
| Sports | `category` | `ENUM('Team','Individual','Dual')` | `NOT NULL`, `DEFAULT 'Team'` | — | Competition format category |
| Sports | `max_players_per_team` | `INT` | `NOT NULL`, `CHECK (BETWEEN 1 AND 30)` | — | Maximum active players allowed per side |
| Sports | `scoring_unit` | `VARCHAR(30)` | `NOT NULL`, `DEFAULT 'Points'` | — | Primary scoring unit (Goals, Points, Sets) |
| Sports | `description` | `TEXT` | `NULL` | — | Brief summary of rules and match structure |

---

## Table 2: `Venues`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Venues | `venue_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each sports venue |
| Venues | `venue_name` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE(venue_name, city)` | — | Name of stadium or indoor complex |
| Venues | `city` | `VARCHAR(60)` | `NOT NULL`, `UNIQUE(venue_name, city)` | — | City where the venue is located |
| Venues | `state` | `VARCHAR(60)` | `NOT NULL` | — | State or province of the venue |
| Venues | `country` | `VARCHAR(60)` | `NOT NULL`, `DEFAULT 'India'` | — | Country where the venue is located |
| Venues | `capacity` | `INT` | `NOT NULL`, `CHECK (capacity > 0)` | — | Maximum spectator seating capacity |
| Venues | `surface_type` | `VARCHAR(40)` | `NOT NULL` | — | Playing surface (Natural Grass, Hardwood, AstroTurf) |
| Venues | `venue_type` | `ENUM('Indoor','Outdoor','Hybrid')` | `NOT NULL`, `DEFAULT 'Outdoor'` | — | Architectural enclosure classification |

---

## Table 3: `Teams`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Teams | `team_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each team |
| Teams | `team_name` | `VARCHAR(80)` | `NOT NULL`, `UNIQUE(team_name, sport_id)` | — | Official team or club name |
| Teams | `short_code` | `VARCHAR(10)` | `NOT NULL`, `UNIQUE` | — | Short alphanumeric club abbreviation (e.g., BSFC) |
| Teams | `sport_id` | `INT` | `NOT NULL` | **FK** → `Sports(sport_id)` | Sport in which the team competes |
| Teams | `city` | `VARCHAR(60)` | `NOT NULL` | — | Home city of the franchise/club |
| Teams | `founded_year` | `YEAR` | `NOT NULL` | — | Year the team was established |
| Teams | `home_venue_id` | `INT` | `NULL` | **FK** → `Venues(venue_id)` | Optional designated home stadium |
| Teams | `team_status` | `ENUM('Active','Inactive','Suspended')` | `NOT NULL`, `DEFAULT 'Active'` | — | Current operational status of the team |

---

## Table 4: `Coaches`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Coaches | `coach_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each coach |
| Coaches | `full_name` | `VARCHAR(100)` | `NOT NULL` | — | Full legal name of the coach |
| Coaches | `email` | `VARCHAR(100)` | `NOT NULL`, `UNIQUE` | — | Unique contact email address |
| Coaches | `phone` | `VARCHAR(20)` | `NOT NULL` | — | Primary contact telephone number |
| Coaches | `nationality` | `VARCHAR(50)` | `NOT NULL` | — | Coach nationality |
| Coaches | `license_level` | `ENUM('Level 1','Level 2','Level 3','Pro')` | `NOT NULL`, `DEFAULT 'Level 2'` | — | Coaching certification tier |
| Coaches | `experience_years` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (0..60)` | — | Total years of professional coaching experience |

---

## Table 5: `Team_Coaches`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Team_Coaches | `team_coach_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Surrogate PK for team-coach assignment |
| Team_Coaches | `team_id` | `INT` | `NOT NULL`, `UNIQUE(team_id,coach_id,coaching_role,start_date)` | **FK** → `Teams(team_id)` | Assigned team |
| Team_Coaches | `coach_id` | `INT` | `NOT NULL`, `UNIQUE(...)` | **FK** → `Coaches(coach_id)` | Assigned coach |
| Team_Coaches | `coaching_role` | `ENUM('Head Coach','Assistant Coach','Fitness Coach','Technical Analyst')` | `NOT NULL`, `DEFAULT 'Head Coach'` | — | Staff role held within the team |
| Team_Coaches | `start_date` | `DATE` | `NOT NULL`, `UNIQUE(...)` | — | Contract/tenure start date |
| Team_Coaches | `end_date` | `DATE` | `NULL`, `CHECK (end_date IS NULL OR end_date >= start_date)` | — | Contract end date (NULL if ongoing) |
| Team_Coaches | `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT TRUE` | — | Indicates whether the assignment is active |

---

## Table 6: `Players`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Players | `player_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each player |
| Players | `first_name` | `VARCHAR(50)` | `NOT NULL` | — | Player given name |
| Players | `last_name` | `VARCHAR(50)` | `NOT NULL` | — | Player family name |
| Players | `date_of_birth` | `DATE` | `NOT NULL` | — | Birth date for age eligibility |
| Players | `gender` | `ENUM('Male','Female','Other')` | `NOT NULL` | — | Player gender category |
| Players | `nationality` | `VARCHAR(50)` | `NOT NULL` | — | Player nationality |
| Players | `jersey_number` | `INT` | `NOT NULL`, `CHECK (1..99)`, `UNIQUE(team_id, jersey_number)` | — | Squad jersey number unique within team |
| Players | `playing_position` | `VARCHAR(40)` | `NOT NULL` | — | Primary tactical position (e.g., Forward, Center) |
| Players | `height_cm` | `DECIMAL(5,2)` | `NULL`, `CHECK (100.00..250.00)` | — | Height in centimeters |
| Players | `weight_kg` | `DECIMAL(5,2)` | `NULL`, `CHECK (35.00..180.00)` | — | Weight in kilograms |
| Players | `team_id` | `INT` | `NOT NULL`, `UNIQUE(team_id, jersey_number)` | **FK** → `Teams(team_id)` | Team to which the player is contracted |
| Players | `player_status` | `ENUM('Active','Injured','Suspended','Retired')` | `NOT NULL`, `DEFAULT 'Active'` | — | Availability status of the player |

---

## Table 7: `Tournaments`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Tournaments | `tournament_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each tournament |
| Tournaments | `tournament_name` | `VARCHAR(120)` | `NOT NULL`, `UNIQUE(tournament_name, season_year)` | — | Official competition title |
| Tournaments | `sport_id` | `INT` | `NOT NULL` | **FK** → `Sports(sport_id)` | Sport governed by this tournament |
| Tournaments | `season_year` | `INT` | `NOT NULL`, `CHECK (2000..2100)`, `UNIQUE(...)` | — | Calendar year of the edition |
| Tournaments | `start_date` | `DATE` | `NOT NULL` | — | Scheduled opening date |
| Tournaments | `end_date` | `DATE` | `NOT NULL`, `CHECK (end_date >= start_date)` | — | Scheduled closing date |
| Tournaments | `format` | `ENUM('League','Knockout','Round Robin','Group + Knockout')` | `NOT NULL`, `DEFAULT 'League'` | — | Competition structure format |
| Tournaments | `sponsor_name` | `VARCHAR(120)` | `NOT NULL`, `DEFAULT 'Independent Sponsor'` | — | Title sponsor (added/modified via `ALTER TABLE`) |
| Tournaments | `prize_pool` | `DECIMAL(12,2)` | `NOT NULL`, `DEFAULT 0.00`, `CHECK (>= 0.00)` | — | Total prize money in INR |
| Tournaments | `status` | `ENUM('Upcoming','Ongoing','Completed','Cancelled')` | `NOT NULL`, `DEFAULT 'Upcoming'` | — | Current lifecycle stage |

---

## Table 8: `Tournament_Teams`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Tournament_Teams | `tournament_team_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Surrogate PK for tournament entry |
| Tournament_Teams | `tournament_id` | `INT` | `NOT NULL`, `UNIQUE(tournament_id, team_id)` | **FK** → `Tournaments(tournament_id)` | Registered tournament |
| Tournament_Teams | `team_id` | `INT` | `NOT NULL`, `UNIQUE(tournament_id, team_id)` | **FK** → `Teams(team_id)` | Participating team |
| Tournament_Teams | `group_name` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'Group A'` | — | Pool or division assignment |
| Tournament_Teams | `seed_number` | `INT` | `NULL`, `CHECK (>= 1)` | — | Pre-tournament seeding rank |
| Tournament_Teams | `registration_date` | `DATE` | `NOT NULL` | — | Date the team confirmed entry |

---

## Table 9: `Matches`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Matches | `match_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for each scheduled fixture |
| Matches | `tournament_id` | `INT` | `NOT NULL` | **FK** → `Tournaments(tournament_id)` | Parent tournament of the match |
| Matches | `venue_id` | `INT` | `NOT NULL` | **FK** → `Venues(venue_id)` | Venue hosting the match |
| Matches | `match_date` | `DATE` | `NOT NULL`, `CHECK (match_date >= '2020-01-01')` | — | Scheduled calendar date |
| Matches | `start_time` | `TIME` | `NOT NULL` | — | Scheduled kick-off / tip-off time |
| Matches | `round_name` | `VARCHAR(50)` | `NOT NULL`, `DEFAULT 'League Stage'` | — | Stage name (Round 1, Semi-Final, Final) |
| Matches | `match_status` | `ENUM('Scheduled','Completed','Postponed','Cancelled')` | `NOT NULL`, `DEFAULT 'Scheduled'` | — | Current fixture status |

---

## Table 10: `Match_Teams`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Match_Teams | `match_team_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Surrogate PK for team match appearance |
| Match_Teams | `match_id` | `INT` | `NOT NULL`, `UNIQUE(match_id, team_id)`, `UNIQUE(match_id, team_side)` | **FK** → `Matches(match_id)` | Fixture played |
| Match_Teams | `team_id` | `INT` | `NOT NULL`, `UNIQUE(match_id, team_id)` | **FK** → `Teams(team_id)` | Participating team (prevents self-play) |
| Match_Teams | `team_side` | `ENUM('Home','Away')` | `NOT NULL`, `UNIQUE(match_id, team_side)` | — | Designation of Home or Away side |
| Match_Teams | `team_score` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Total goals/points scored by this team |
| Match_Teams | `points_awarded` | `DECIMAL(4,1)` | `NOT NULL`, `DEFAULT 0.0`, `CHECK (>= 0.0)` | — | League table points earned from the match |

---

## Table 11: `Match_Results`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Match_Results | `result_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for the official result |
| Match_Results | `match_id` | `INT` | `NOT NULL`, `UNIQUE` | **FK** → `Matches(match_id)` | Completed match (enforces 1:1 relationship) |
| Match_Results | `winner_team_id` | `INT` | `NULL` | **FK** → `Teams(team_id)` | Winning team (NULL when Draw or No Result) |
| Match_Results | `result_type` | `ENUM('Win','Draw','No Result','Forfeit')` | `NOT NULL` | — | Official outcome classification |
| Match_Results | `margin_description` | `VARCHAR(120)` | `NOT NULL` | — | Human-readable summary of victory margin |
| Match_Results | `player_of_match_id` | `INT` | `NULL` | **FK** → `Players(player_id)` | Player awarded Man/Player of the Match |
| Match_Results | `recorded_at` | `TIMESTAMP` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | — | Audit timestamp when result was finalized |

---

## Table 12: `Player_Performance`
| Table Name | Column Name | Data Type | Constraints | PK / FK Info | Description |
|---|---|---|---|---|---|
| Player_Performance | `performance_id` | `INT` | `AUTO_INCREMENT`, `NOT NULL` | **PK** | Unique identifier for performance record |
| Player_Performance | `match_id` | `INT` | `NOT NULL`, `UNIQUE(match_id, player_id)` | **FK** → `Matches(match_id)` | Match in which stats were recorded |
| Player_Performance | `player_id` | `INT` | `NOT NULL`, `UNIQUE(match_id, player_id)` | **FK** → `Players(player_id)` | Athlete whose stats were recorded |
| Player_Performance | `minutes_played` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (0..180)` | — | Active match minutes played |
| Player_Performance | `points_scored` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Goals or points scored by the player |
| Player_Performance | `assists` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Scoring assists provided |
| Player_Performance | `rebounds_or_saves` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Rebounds, defensive clearances, or saves |
| Player_Performance | `fouls_committed` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Total fouls committed |
| Player_Performance | `yellow_cards` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (>= 0)` | — | Disciplinary cautions received |
| Player_Performance | `red_cards` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (0..1)` | — | Disciplinary dismissals (0 or 1) |
| Player_Performance | `performance_rating` | `DECIMAL(3,1)` | `NOT NULL`, `DEFAULT 6.0`, `CHECK (0.0..10.0)` | — | Match rating on a 0.0 to 10.0 scale |
