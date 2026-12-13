# ArenaStats – Entity-Relationship (ER) Model

## 1. Overview of Entities
The **ArenaStats** database consists of **12 normalized entities** spanning 9 functional modules:

| # | Entity | Type | Primary Key | Description |
|---|--------|------|-------------|-------------|
| 1 | **Sports** | Strong Entity | `sport_id` | Catalog of sports, categories, team size limits, and scoring units |
| 2 | **Venues** | Strong Entity | `venue_id` | Stadiums and indoor courts hosting matches and serving as home venues |
| 3 | **Teams** | Strong Entity | `team_id` | Registered sports franchises/clubs linked to a sport and optional home venue |
| 4 | **Coaches** | Strong Entity | `coach_id` | Certified coaching staff with license levels and experience |
| 5 | **Team_Coaches** | Associative (Junction) | `team_coach_id` | Resolves M:N relationship between `Teams` and `Coaches` with roles and tenure |
| 6 | **Players** | Strong Entity | `player_id` | Athletes belonging to a team with unique jersey numbers per team |
| 7 | **Tournaments** | Strong Entity | `tournament_id` | Competitions organized under a specific sport, season, format, and prize pool |
| 8 | **Tournament_Teams** | Associative (Junction) | `tournament_team_id` | Resolves M:N relationship between `Tournaments` and `Teams` (group, seed) |
| 9 | **Matches** | Strong Entity | `match_id` | Individual scheduled/completed fixtures within a tournament at a venue |
| 10 | **Match_Teams** | Associative (Junction) | `match_team_id` | Resolves M:N relationship between `Matches` and `Teams` (Home/Away side, score, points) |
| 11 | **Match_Results** | Dependent (1:1) Entity | `result_id` (and UQ `match_id`) | Final match outcome, winner, margin, and Player of the Match |
| 12 | **Player_Performance** | Associative (Junction) | `performance_id` | Resolves M:N relationship between `Players` and `Matches` (match-level player stats) |

---

## 2. Visual ER Diagram (Mermaid)

```mermaid
erDiagram
    SPORTS ||--o{ TEAMS : "governs (1:M)"
    SPORTS ||--o{ TOURNAMENTS : "hosts (1:M)"
    VENUES ||--o{ TEAMS : "home_ground (1:M)"
    VENUES ||--o{ MATCHES : "hosts (1:M)"
    TEAMS ||--o{ PLAYERS : "employs (1:M)"
    TEAMS ||--o{ TEAM_COACHES : "assigns (1:M)"
    COACHES ||--o{ TEAM_COACHES : "serves_in (1:M)"
    TOURNAMENTS ||--o{ TOURNAMENT_TEAMS : "registers (1:M)"
    TEAMS ||--o{ TOURNAMENT_TEAMS : "enters (1:M)"
    TOURNAMENTS ||--o{ MATCHES : "schedules (1:M)"
    MATCHES ||--o{ MATCH_TEAMS : "contested_by (1:M)"
    TEAMS ||--o{ MATCH_TEAMS : "participates (1:M)"
    MATCHES ||--o| MATCH_RESULTS : "produces (1:1)"
    TEAMS ||--o{ MATCH_RESULTS : "wins (1:M)"
    PLAYERS ||--o{ MATCH_RESULTS : "earns_potm (1:M)"
    MATCHES ||--o{ PLAYER_PERFORMANCE : "records (1:M)"
    PLAYERS ||--o{ PLAYER_PERFORMANCE : "achieves (1:M)"

    SPORTS {
        int sport_id PK
        varchar sport_name UK
        enum category
        int max_players_per_team
        varchar scoring_unit
        text description
    }
    VENUES {
        int venue_id PK
        varchar venue_name
        varchar city
        varchar state
        varchar country
        int capacity
        varchar surface_type
        enum venue_type
    }
    TEAMS {
        int team_id PK
        varchar team_name
        varchar short_code UK
        int sport_id FK
        varchar city
        year founded_year
        int home_venue_id FK
        enum team_status
    }
    COACHES {
        int coach_id PK
        varchar full_name
        varchar email UK
        varchar phone
        varchar nationality
        enum license_level
        int experience_years
    }
    TEAM_COACHES {
        int team_coach_id PK
        int team_id FK
        int coach_id FK
        enum coaching_role
        date start_date
        date end_date
        boolean is_active
    }
    PLAYERS {
        int player_id PK
        varchar first_name
        varchar last_name
        date date_of_birth
        enum gender
        varchar nationality
        int jersey_number
        varchar playing_position
        decimal height_cm
        decimal weight_kg
        int team_id FK
        enum player_status
    }
    TOURNAMENTS {
        int tournament_id PK
        varchar tournament_name
        int sport_id FK
        int season_year
        date start_date
        date end_date
        enum format
        varchar sponsor_name
        decimal prize_pool
        enum status
    }
    TOURNAMENT_TEAMS {
        int tournament_team_id PK
        int tournament_id FK
        int team_id FK
        varchar group_name
        int seed_number
        date registration_date
    }
    MATCHES {
        int match_id PK
        int tournament_id FK
        int venue_id FK
        date match_date
        time start_time
        varchar round_name
        enum match_status
    }
    MATCH_TEAMS {
        int match_team_id PK
        int match_id FK
        int team_id FK
        enum team_side
        int team_score
        decimal points_awarded
    }
    MATCH_RESULTS {
        int result_id PK
        int match_id FK,UK
        int winner_team_id FK
        enum result_type
        varchar margin_description
        int player_of_match_id FK
        timestamp recorded_at
    }
    PLAYER_PERFORMANCE {
        int performance_id PK
        int match_id FK
        int player_id FK
        int minutes_played
        int points_scored
        int assists
        int rebounds_or_saves
        int fouls_committed
        int yellow_cards
        int red_cards
        decimal performance_rating
    }
```

*(A high-resolution visual diagram is also provided in `Documentation/ER_Diagram.png` and embedded in `Documentation/Project_Report.docx`.)*

---

## 3. Relationship Cardinalities & M:N Resolution

### A. One-to-One (1:1) Relationship
- **`Matches` (1) ↔ `Match_Results` (0..1)**: Each match produces at most one official result record (scheduled or cancelled matches do not have results yet; completed matches have exactly one). Enforced in SQL via `UNIQUE (match_id)` and `FOREIGN KEY (match_id) REFERENCES Matches(match_id)` on `Match_Results`.

### B. One-to-Many (1:M) Relationships
- **`Sports` (1) → `Teams` (M)**: One sport governs many teams; every team belongs to exactly one sport (`Teams.sport_id NOT NULL`).
- **`Sports` (1) → `Tournaments` (M)**: One sport can have many tournaments across seasons; every tournament belongs to exactly one sport.
- **`Venues` (1) → `Teams` (M)**: One venue can serve as the home venue for zero or more teams (`Teams.home_venue_id` is nullable).
- **`Venues` (1) → `Matches` (M)**: One venue hosts many matches; each match is played at exactly one venue.
- **`Teams` (1) → `Players` (M)**: One team employs many players; every player belongs to exactly one team (`Players.team_id NOT NULL`).
- **`Tournaments` (1) → `Matches` (M)**: One tournament consists of many matches; every match belongs to exactly one tournament.
- **`Teams` (1) → `Match_Results` (M)**: One team can win zero or more matches (`winner_team_id`, nullable for Draws/No Result).
- **`Players` (1) → `Match_Results` (M)**: One player can win zero or more Player of the Match awards (`player_of_match_id`).

### C. Many-to-Many (M:N) Relationships Resolved via Junction Tables
1. **`Teams` (M) ↔ `Coaches` (N) → Resolved by `Team_Coaches`**:
   - A team may employ multiple coaches (Head Coach, Assistant Coach, etc.), and a coach may coach multiple teams across different roles or seasons.
   - `Team_Coaches` decomposes this M:N into two 1:M relationships (`Teams` 1:M `Team_Coaches`, `Coaches` 1:M `Team_Coaches`) and stores relationship attributes (`coaching_role`, `start_date`, `end_date`, `is_active`).
2. **`Tournaments` (M) ↔ `Teams` (N) → Resolved by `Tournament_Teams`**:
   - A tournament includes many teams, and a team may participate in many tournaments.
   - `Tournament_Teams` captures `group_name`, `seed_number`, and `registration_date`, with `UNIQUE (tournament_id, team_id)` preventing duplicate registrations.
3. **`Matches` (M) ↔ `Teams` (N) → Resolved by `Match_Teams`**:
   - A match involves two teams (`Home` and `Away`), and a team plays in many matches.
   - `Match_Teams` captures `team_side`, `team_score`, and `points_awarded`. The composite constraints `UNIQUE (match_id, team_id)` and `UNIQUE (match_id, team_side)` guarantee that a team cannot play against itself and each match has at most one Home and one Away side.
4. **`Matches` (M) ↔ `Players` (N) → Resolved by `Player_Performance`**:
   - A match features many players, and a player competes in many matches.
   - `Player_Performance` captures match-specific metrics (`minutes_played`, `points_scored`, `assists`, `rebounds_or_saves`, `fouls_committed`, `yellow_cards`, `red_cards`, `performance_rating`) with `UNIQUE (match_id, player_id)`.
