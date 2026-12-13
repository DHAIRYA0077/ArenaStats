# ArenaStats – Relational Schema

## Notation Key
- **<u>Underlined</u>**: Primary Key (PK)
- **Italic with `*`**: Foreign Key (FK)
- **`[UQ]`**: Unique Key constraint

---

## Relational Schemas (12 Tables)

1. **Sports**(`<u>sport_id</u>`, `sport_name` [UQ], `category`, `max_players_per_team`, `scoring_unit`, `description`)
   - *Primary Key*: `sport_id`

2. **Venues**(`<u>venue_id</u>`, `venue_name` [UQ1], `city` [UQ1], `state`, `country`, `capacity`, `surface_type`, `venue_type`)
   - *Primary Key*: `venue_id`
   - *Composite Unique*: `(venue_name, city)`

3. **Teams**(`<u>team_id</u>`, `team_name` [UQ1], `short_code` [UQ2], *`sport_id*`* [UQ1], `city`, `founded_year`, *`home_venue_id*`*, `team_status`)
   - *Primary Key*: `team_id`
   - *Foreign Keys*:
     - `sport_id` → `Sports(sport_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
     - `home_venue_id` → `Venues(venue_id)` (`ON DELETE SET NULL ON UPDATE CASCADE`)
   - *Unique Keys*: `(short_code)`, `(team_name, sport_id)`

4. **Coaches**(`<u>coach_id</u>`, `full_name`, `email` [UQ], `phone`, `nationality`, `license_level`, `experience_years`)
   - *Primary Key*: `coach_id`

5. **Team_Coaches**(`<u>team_coach_id</u>`, *`team_id*`* [UQ1], *`coach_id*`* [UQ1], `coaching_role` [UQ1], `start_date` [UQ1], `end_date`, `is_active`)
   - *Primary Key*: `team_coach_id`
   - *Foreign Keys*:
     - `team_id` → `Teams(team_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
     - `coach_id` → `Coaches(coach_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
   - *Composite Unique*: `(team_id, coach_id, coaching_role, start_date)`

6. **Players**(`<u>player_id</u>`, `first_name`, `last_name`, `date_of_birth`, `gender`, `nationality`, `jersey_number` [UQ1], `playing_position`, `height_cm`, `weight_kg`, *`team_id*`* [UQ1], `player_status`)
   - *Primary Key*: `player_id`
   - *Foreign Key*: `team_id` → `Teams(team_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
   - *Composite Unique*: `(team_id, jersey_number)`

7. **Tournaments**(`<u>tournament_id</u>`, `tournament_name` [UQ1], *`sport_id*`*, `season_year` [UQ1], `start_date`, `end_date`, `format`, `sponsor_name`, `prize_pool`, `status`)
   - *Primary Key*: `tournament_id`
   - *Foreign Key*: `sport_id` → `Sports(sport_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
   - *Composite Unique*: `(tournament_name, season_year)`
   - *Note*: `sponsor_name` and `chk_prize_pool_nonneg` are added via `ALTER TABLE` in `04_Alter_Update_Delete.sql`.

8. **Tournament_Teams**(`<u>tournament_team_id</u>`, *`tournament_id*`* [UQ1], *`team_id*`* [UQ1], `group_name`, `seed_number`, `registration_date`)
   - *Primary Key*: `tournament_team_id`
   - *Foreign Keys*:
     - `tournament_id` → `Tournaments(tournament_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
     - `team_id` → `Teams(team_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
   - *Composite Unique*: `(tournament_id, team_id)`

9. **Matches**(`<u>match_id</u>`, *`tournament_id*`*, *`venue_id*`*, `match_date`, `start_time`, `round_name`, `match_status`)
   - *Primary Key*: `match_id`
   - *Foreign Keys*:
     - `tournament_id` → `Tournaments(tournament_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
     - `venue_id` → `Venues(venue_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)

10. **Match_Teams**(`<u>match_team_id</u>`, *`match_id*`* [UQ1, UQ2], *`team_id*`* [UQ1], `team_side` [UQ2], `team_score`, `points_awarded`)
    - *Primary Key*: `match_team_id`
    - *Foreign Keys*:
      - `match_id` → `Matches(match_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
      - `team_id` → `Teams(team_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
    - *Composite Unique Keys*: `(match_id, team_id)` (no self-match), `(match_id, team_side)` (one Home, one Away)

11. **Match_Results**(`<u>result_id</u>`, *`match_id*`* [UQ], *`winner_team_id*`*, `result_type`, `margin_description`, *`player_of_match_id*`*, `recorded_at`)
    - *Primary Key*: `result_id`
    - *Foreign Keys*:
      - `match_id` → `Matches(match_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
      - `winner_team_id` → `Teams(team_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
      - `player_of_match_id` → `Players(player_id)` (`ON DELETE SET NULL ON UPDATE CASCADE`)
    - *Unique Key*: `(match_id)` (enforces 1:1 relationship with `Matches`)

12. **Player_Performance**(`<u>performance_id</u>`, *`match_id*`* [UQ1], *`player_id*`* [UQ1], `minutes_played`, `points_scored`, `assists`, `rebounds_or_saves`, `fouls_committed`, `yellow_cards`, `red_cards`, `performance_rating`)
    - *Primary Key*: `performance_id`
    - *Foreign Keys*:
      - `match_id` → `Matches(match_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
      - `player_id` → `Players(player_id)` (`ON DELETE RESTRICT ON UPDATE CASCADE`)
    - *Composite Unique*: `(match_id, player_id)`
