# ArenaStats – Functional Dependencies & Attribute Closure

## 1. Theoretical Concepts

- **Functional Dependency ($X \to Y$)**: In a relation $R$, attribute set $Y$ is functionally dependent on attribute set $X$ if, for every valid instance of $R$, any two tuples agreeing on $X$ must also agree on $Y$. Here $X$ is the **determinant** and $Y$ is the **dependent**.
- **Trivial Functional Dependency**: $X \to Y$ is trivial if $Y \subseteq X$ (e.g., $\{team\_id, team\_name\} \to \{team\_id\}$).
- **Non-Trivial Functional Dependency**: $X \to Y$ is non-trivial if $Y \not\subseteq X$ (e.g., $team\_id \to team\_name, sport\_id$). Completely non-trivial means $X \cap Y = \emptyset$.
- **Full Functional Dependency**: $X \to Y$ is a full FD if $Y$ is functionally dependent on $X$ and **not** functionally dependent on any proper subset $X' \subset X$ (e.g., in `Player_Performance`, $\{match\_id, player\_id\} \to points\_scored$ is full because neither $match\_id$ alone nor $player\_id$ alone determines $points\_scored$).
- **Partial Functional Dependency**: In a relation with a composite candidate key $K$, $A \to B$ is partial if $A \subset K$ and $B$ is a non-prime attribute (e.g., in an unnormalized table with key $\{match\_id, player\_id\}$, $player\_id \to first\_name$ is a partial dependency).
- **Transitive Functional Dependency**: $X \to Z$ is transitive if there exists a non-key attribute set $Y$ such that $X \to Y$, $Y \not\to X$, and $Y \to Z$ (e.g., if `Teams` also stored `sport_name`, then $team\_id \to sport\_id \to sport\_name$ would be a transitive dependency).

---

## 2. Functional Dependency Sets, Keys & Closures Across ArenaStats Relations

### Relation 1: `Sports(sport_id, sport_name, category, max_players_per_team, scoring_unit, description)`
- **FD Set $F_1$**:
  - $FD_1: sport\_id \to \{sport\_name, category, max\_players\_per\_team, scoring\_unit, description\}$
  - $FD_2: sport\_name \to \{sport\_id, category, max\_players\_per_team, scoring\_unit, description\}$
- **Candidate Keys**: $\{sport\_id\}$, $\{sport\_name\}$
- **Primary Key**: `sport_id`
- **Super Keys**: Any superset of $\{sport\_id\}$ or $\{sport\_name\}$.
- **Attribute Closure Calculation**:
  - $\{sport\_id\}^+ = \{sport\_id\} \xrightarrow{FD_1} \{sport\_id, sport\_name, category, max\_players\_per\_team, scoring\_unit, description\}$ (all attributes → Candidate Key).
  - $\{sport\_name\}^+ = \{sport\_name\} \xrightarrow{FD_2} \{sport\_id, sport\_name, category, max\_players\_per\_team, scoring\_unit, description\}$ (all attributes → Candidate Key).

### Relation 2: `Venues(venue_id, venue_name, city, state, country, capacity, surface_type, venue_type)`
- **FD Set $F_2$**:
  - $FD_1: venue\_id \to \{venue\_name, city, state, country, capacity, surface\_type, venue\_type\}$
  - $FD_2: \{venue\_name, city\} \to \{venue\_id, state, country, capacity, surface\_type, venue\_type\}$
- **Candidate Keys**: $\{venue\_id\}$, $\{venue\_name, city\}$
- **Primary Key**: `venue_id`
- **Super Keys**: Supersets of $\{venue\_id\}$ or $\{venue\_name, city\}$.
- **Attribute Closure Calculation**:
  - $\{venue\_name, city\}^+ = \{venue\_name, city\} \xrightarrow{FD_2} \{venue\_id, venue\_name, city, state, country, capacity, surface\_type, venue\_type\}$ (all attributes).

### Relation 3: `Teams(team_id, team_name, short_code, sport_id, city, founded_year, home_venue_id, team_status)`
- **FD Set $F_3$**:
  - $FD_1: team\_id \to \{team\_name, short\_code, sport\_id, city, founded\_year, home\_venue\_id, team\_status\}$
  - $FD_2: short\_code \to \{team\_id, team\_name, sport\_id, city, founded\_year, home\_venue\_id, team\_status\}$
  - $FD_3: \{team\_name, sport\_id\} \to \{team\_id, short\_code, city, founded\_year, home\_venue\_id, team\_status\}$
- **Candidate Keys**: $\{team\_id\}$, $\{short\_code\}$, $\{team\_name, sport\_id\}$
- **Primary Key**: `team_id`
- **Attribute Closure Calculation**:
  - $\{short\_code\}^+$:
    1. Start: $\{short\_code\}$
    2. Using $FD_2$: $\{short\_code, team\_id, team\_name, sport\_id, city, founded\_year, home\_venue\_id, team\_status\}$ (all 8 attributes).
  - $\{team\_name, sport\_id\}^+$:
    1. Start: $\{team\_name, sport\_id\}$
    2. Using $FD_3$: adds $\{team\_id, short\_code, city, founded\_year, home\_venue\_id, team\_status\}$ → all 8 attributes.

### Relation 4: `Players(player_id, first_name, last_name, date_of_birth, gender, nationality, jersey_number, playing_position, height_cm, weight_kg, team_id, player_status)`
- **FD Set $F_4$**:
  - $FD_1: player\_id \to \{first\_name, last\_name, date\_of\_birth, gender, nationality, jersey\_number, playing\_position, height\_cm, weight\_kg, team\_id, player\_status\}$
  - $FD_2: \{team\_id, jersey\_number\} \to \{player\_id, first\_name, last\_name, date\_of\_birth, gender, nationality, playing\_position, height\_cm, weight\_kg, player\_status\}$
- **Candidate Keys**: $\{player\_id\}$, $\{team\_id, jersey\_number\}$
- **Primary Key**: `player_id`
- **Super Keys**: Any superset containing `player_id` or `{team_id, jersey_number}`.
- **Attribute Closure Calculation**:
  - $\{team\_id, jersey\_number\}^+$:
    1. Start: $\{team\_id, jersey\_number\}$
    2. Apply $FD_2$: yields `player_id` and all remaining player attributes → equals full attribute set of `Players`.
  - Check minimality: $\{team\_id\}^+ = \{team\_id\}$ (does not determine `player_id` since a team has many players); $\{jersey\_number\}^+ = \{jersey\_number\}$ (different teams share jersey #10). Hence $\{team\_id, jersey\_number\}$ is minimal and is a Candidate Key.

### Relation 5: `Tournaments(tournament_id, tournament_name, sport_id, season_year, start_date, end_date, format, sponsor_name, prize_pool, status)`
- **FD Set $F_5$**:
  - $FD_1: tournament\_id \to \{tournament\_name, sport\_id, season\_year, start\_date, end\_date, format, sponsor\_name, prize\_pool, status\}$
  - $FD_2: \{tournament\_name, season\_year\} \to \{tournament\_id, sport\_id, start\_date, end\_date, format, sponsor\_name, prize\_pool, status\}$
- **Candidate Keys**: $\{tournament\_id\}$, $\{tournament\_name, season\_year\}$
- **Primary Key**: `tournament_id`

### Relation 6: `Match_Teams(match_team_id, match_id, team_id, team_side, team_score, points_awarded)`
- **FD Set $F_6$**:
  - $FD_1: match\_team\_id \to \{match\_id, team\_id, team\_side, team\_score, points\_awarded\}$
  - $FD_2: \{match\_id, team\_id\} \to \{match\_team\_id, team\_side, team\_score, points\_awarded\}$
  - $FD_3: \{match\_id, team\_side\} \to \{match\_team\_id, team\_id, team\_score, points\_awarded\}$
- **Candidate Keys**: $\{match\_team\_id\}$, $\{match\_id, team\_id\}$, $\{match\_id, team\_side\}$
- **Primary Key**: `match_team_id`
- **Attribute Closure Calculation**:
  - $\{match\_id, team\_side\}^+$:
    1. Start: $\{match\_id, team\_side\}$
    2. Apply $FD_3$: $\{match\_id, team\_side, match\_team\_id, team\_id, team\_score, points\_awarded\}$ → all 6 attributes.
  - Because every determinant in $F_6$ is a candidate key, `Match_Teams` is in **BCNF**.

### Relation 7: `Match_Results(result_id, match_id, winner_team_id, result_type, margin_description, player_of_match_id, recorded_at)`
- **FD Set $F_7$**:
  - $FD_1: result\_id \to \{match\_id, winner\_team\_id, result\_type, margin\_description, player\_of\_match\_id, recorded\_at\}$
  - $FD_2: match\_id \to \{result\_id, winner\_team\_id, result\_type, margin\_description, player\_of\_match\_id, recorded\_at\}$
- **Candidate Keys**: $\{result\_id\}$, $\{match\_id\}$
- **Primary Key**: `result_id`

### Relation 8: `Player_Performance(performance_id, match_id, player_id, minutes_played, points_scored, assists, rebounds_or_saves, fouls_committed, yellow_cards, red_cards, performance_rating)`
- **FD Set $F_8$**:
  - $FD_1: performance\_id \to \{match\_id, player\_id, minutes\_played, points\_scored, assists, rebounds\_or\_saves, fouls\_committed, yellow\_cards, red\_cards, performance\_rating\}$
  - $FD_2: \{match\_id, player\_id\} \to \{performance\_id, minutes\_played, points\_scored, assists, rebounds\_or\_saves, fouls\_committed, yellow\_cards, red\_cards, performance\_rating\}$
- **Candidate Keys**: $\{performance\_id\}$, $\{match\_id, player\_id\}$
- **Primary Key**: `performance_id`
- **Full Functional Dependency Check**: Neither $\{match\_id\}^+$ nor $\{player\_id\}^+$ determines `points_scored` or `performance_rating`; both together are required. Thus $FD_2$ is a **Full Functional Dependency**.

### Relations 9–12 Summary (`Coaches`, `Team_Coaches`, `Tournament_Teams`, `Matches`)
- **`Coaches`**: Candidate keys $\{coach\_id\}$, $\{email\}$; PK = `coach_id`.
- **`Team_Coaches`**: Candidate keys $\{team\_coach\_id\}$, $\{team\_id, coach\_id, coaching\_role, start\_date\}$; PK = `team_coach_id`.
- **`Tournament_Teams`**: Candidate keys $\{tournament\_team\_id\}$, $\{tournament\_id, team\_id\}$; PK = `tournament_team_id`.
- **`Matches`**: Candidate key $\{match\_id\}$; PK = `match_id`; $match\_id \to \{tournament\_id, venue\_id, match\_date, start\_time, round\_name, match\_status\}$.

---

## 3. Step-by-Step Closure Example on a Composite Unnormalized Relation
Consider an unnormalized flat table used prior to normalization:
$$R(\text{match\_id}, \text{player\_id}, \text{tournament\_id}, \text{tournament\_name}, \text{venue\_id}, \text{venue\_name}, \text{team\_id}, \text{team\_name}, \text{sport\_id}, \text{sport\_name}, \text{points\_scored})$$

Given FDs:
1. $\{match\_id, player\_id\} \to points\_scored$
2. $match\_id \to \{tournament\_id, venue\_id\}$
3. $tournament\_id \to \{tournament\_name, sport\_id\}$
4. $venue\_id \to venue\_name$
5. $player\_id \to team\_id$
6. $team\_id \to \{team\_name, sport\_id\}$
7. $sport\_id \to sport\_name$

**Compute $\{match\_id, player\_id\}^+$**:
- Step 0: $Closure = \{match\_id, player\_id\}$
- Step 1 (using FD 1): $Closure = \{match\_id, player\_id, points\_scored\}$
- Step 2 (using FD 2): $Closure = \{match\_id, player\_id, points\_scored, tournament\_id, venue\_id\}$
- Step 3 (using FD 3 & FD 4): adds $tournament\_name, sport\_id, venue\_name$
- Step 4 (using FD 5): adds $team\_id$
- Step 5 (using FD 6 & FD 7): adds $team\_name, sport\_name$
- Result: $\{match\_id, player\_id\}^+ = R$ (all 11 attributes).
- Neither $\{match\_id\}^+$ (cannot reach $player\_id, team\_id, points\_scored$) nor $\{player\_id\}^+$ (cannot reach $match\_id, venue\_id, points\_scored$) covers $R$, proving $\{match\_id, player\_id\}$ is the **sole Candidate Key** of $R$!
