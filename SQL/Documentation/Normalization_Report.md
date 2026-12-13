# ArenaStats – Normalization, Lossless Join & Dependency Preservation

## 1. Step-by-Step Normalization (1NF → 2NF → 3NF → BCNF)

### Stage 0: Unnormalized Form (UNF)
Suppose an administrator initially captures match statistics in a single flat spreadsheet `ArenaStats_Match_Log`:

`ArenaStats_Match_Log(match_id, match_date, tournament_id, tournament_name, venue_id, venue_name, city, {player_id, player_name, jersey_number, team_id, team_name, sport_id, sport_name, points_scored, assists})`

- **Problem**: The curly-braced block `{player_id, ..., assists}` is a **repeating group** (a single match row holds multiple players' stats, or multi-valued cells separated by commas). This violates atomicity.

---

### Stage 1: First Normal Form (1NF)
**Rule**: Every attribute must contain atomic (indivisible) values, and repeating groups must be eliminated by creating separate rows and identifying a valid Primary Key.

- **Decomposed 1NF Relation** (`PK = {match_id, player_id}`):
  `Match_Player_1NF(match_id, player_id, match_date, tournament_id, tournament_name, venue_id, venue_name, city, player_name, jersey_number, team_id, team_name, sport_id, sport_name, points_scored, assists)`
- **Why 1NF is still problematic**: Although atomic, `Match_Player_1NF` suffers from **update, insertion, and deletion anomalies** due to partial and transitive dependencies (e.g., `venue_name` and `tournament_name` are repeated for every player in the match).

---

### Stage 2: Second Normal Form (2NF)
**Rule**: Must be in 1NF, and every non-prime attribute must be **fully functionally dependent** on the entire composite primary key (no **Partial Functional Dependencies**).

- **Partial Dependencies Identified** (where PK = `{match_id, player_id}`):
  - `match_id -> {match_date, tournament_id, tournament_name, venue_id, venue_name, city}` (depends only on `match_id`)
  - `player_id -> {player_name, jersey_number, team_id, team_name, sport_id, sport_name}` (depends only on `player_id`)
  - Full FD: `{match_id, player_id} -> {points_scored, assists}`

- **2NF Decomposition** (splitting partial dependencies into their own relations):
  1. `Matches_2NF(match_id [PK], match_date, tournament_id, tournament_name, venue_id, venue_name, city)`
  2. `Players_2NF(player_id [PK], player_name, jersey_number, team_id, team_name, sport_id, sport_name)`
  3. `Player_Performance(match_id [PK, FK], player_id [PK, FK], points_scored, assists)`

- **Why further decomposition is necessary**: `Matches_2NF` and `Players_2NF` still contain **transitive dependencies**! For example, deleting the only match played at a venue loses the venue's city.

---

### Stage 3: Third Normal Form (3NF)
**Rule**: Must be in 2NF, and no non-prime attribute may be **transitively dependent** on the primary key (for every non-trivial FD $X \to A$, either $X$ is a superkey or $A$ is a prime attribute).

- **Transitive Dependencies Identified**:
  - In `Matches_2NF`:
    - `match_id -> tournament_id -> tournament_name`
    - `match_id -> venue_id -> {venue_name, city}`
  - In `Players_2NF`:
    - `player_id -> team_id -> {team_name, sport_id}`
    - `team_id -> sport_id -> sport_name`

- **3NF Decomposition**:
  1. `Sports(sport_id [PK], sport_name, category, max_players_per_team, scoring_unit)`
  2. `Venues(venue_id [PK], venue_name, city, state, country, capacity, surface_type, venue_type)`
  3. `Tournaments(tournament_id [PK], tournament_name, sport_id [FK], season_year, start_date, end_date, format, prize_pool, status)`
  4. `Teams(team_id [PK], team_name, short_code, sport_id [FK], city, founded_year, home_venue_id [FK], team_status)`
  5. `Players(player_id [PK], first_name, last_name, ..., jersey_number, team_id [FK], player_status)`
  6. `Matches(match_id [PK], tournament_id [FK], venue_id [FK], match_date, start_time, round_name, match_status)`
  7. `Player_Performance(performance_id [PK], match_id [FK], player_id [FK], ...)`

---

### Stage 4: Boyce-Codd Normal Form (BCNF)
**Rule**: For every non-trivial functional dependency $X \to Y$, $X$ **must be a superkey** (even if $Y$ is a prime attribute).

- **Illustrative BCNF Violation Scenario in Sports Management**:
  Suppose we initially designed a combined coaching-eligibility table:
  `Coach_Team_Sport(coach_id, sport_id, team_id)`
  where:
  - A coach coaches at most one team per sport: $\{coach\_id, sport\_id\} \to team\_id$
  - Every team belongs to exactly one sport: $team\_id \to sport\_id$
  - **Candidate Keys**: $\{coach\_id, sport\_id\}$ and $\{coach\_id, team\_id\}$.
  - **3NF Status**: Satisfied! Because in $team\_id \to sport\_id$, $sport\_id$ is a prime attribute (part of candidate key $\{coach\_id, sport\_id\}$).
  - **BCNF Violation**: $team\_id \to sport\_id$ has determinant $team\_id$, which is **NOT a superkey**! This causes redundancy: if 5 coaches are attached to `BSFC`, `(BSFC, Football)` is stored 5 times.

- **BCNF Decomposition**:
  1. `Teams(team_id [PK], ..., sport_id [FK])` — captures $team\_id \to sport\_id$ (determinant `team_id` is PK/superkey).
  2. `Team_Coaches(team_coach_id [PK], team_id [FK], coach_id [FK], coaching_role, start_date, end_date, is_active)` — links coaches directly to teams without repeating `sport_id`.

All **12 tables** in the implemented `arenastats_db` schema have every non-trivial FD's determinant as a Candidate Key / Superkey, so the entire ArenaStats database is in **BCNF**.

---

## 2. Lossless Join & Lossy Decomposition

### A. Lossless Join Property
A decomposition of relation $R$ into $R_1$ and $R_2$ is **lossless** if and only if joining $R_1 \bowtie R_2$ produces the exact original relation $R$ with zero spurious tuples. Formally, at least one of the following holds in $F^+$:
- $(R_1 \cap R_2) \to R_1$, OR
- $(R_1 \cap R_2) \to R_2$.

**Practical ArenaStats Proof (3NF Decomposition of `Players_2NF`)**:
- Original 2NF relation: $R = \{player\_id, first\_name, jersey\_number, team\_id, team\_name, sport\_id\}$
- Decomposed into:
  - $R_1 = \text{Players}(player\_id, first\_name, jersey\_number, team\_id)$
  - $R_2 = \text{Teams}(team\_id, team\_name, sport\_id)$
- Common attribute: $R_1 \cap R_2 = \{team\_id\}$.
- Since $team\_id$ is the Primary Key of `Teams`, $team\_id \to \{team\_id, team\_name, sport\_id\} = R_2$.
- Therefore $(R_1 \cap R_2) \to R_2$ holds! Executing:
  ```sql
  SELECT p.player_id, p.first_name, p.jersey_number, p.team_id, t.team_name, t.sport_id
  FROM Players p INNER JOIN Teams t ON p.team_id = t.team_id;
  ```
  reconstructs $R$ cleanly with the exact same 26 rows and zero spurious tuples.

### B. Lossy Decomposition Counter-Example
Suppose instead we decomposed $R$ on `sport_id` rather than `team_id`:
- $R_A = (player\_id, first\_name, sport\_id)$
- $R_B = (team\_id, team\_name, sport\_id)$
- Common attribute: $R_A \cap R_B = \{sport\_id\}$.
- `sport_id` is **not** a key in either $R_A$ (multiple football players) or $R_B$ (multiple football teams: BSFC, KMFC, CTFC, MCFC).
- Joining $R_A \bowtie_{sport\_id} R_B$ produces a **Cartesian-like expansion** pairing every football player with all 4 football teams, generating invalid (spurious) tuples! Hence that decomposition is **lossy**.

---

## 3. Dependency Preservation

A decomposition $D = \{R_1, R_2, \dots, R_k\}$ of $R$ with FD set $F$ is **dependency-preserving** if:
$$(F_1 \cup F_2 \cup \dots \cup F_k)^+ = F^+$$
where $F_i$ is the projection of $F^+$ onto the attributes of $R_i$. Every FD can be checked inside a single relation without expensive cross-table joins.

**Verification on ArenaStats 3NF Decomposition**:
- Original $F$ on `Match_Player_1NF` decomposed into `Sports`, `Venues`, `Tournaments`, `Teams`, `Players`, `Matches`, `Player_Performance`:
  - $sport\_id \to sport\_name$ is preserved in `Sports`.
  - $venue\_id \to \{venue\_name, city\}$ is preserved in `Venues`.
  - $tournament\_id \to \{tournament\_name, sport\_id\}$ is preserved in `Tournaments`.
  - $team\_id \to \{team\_name, sport\_id\}$ is preserved in `Teams`.
  - $player\_id \to \{first\_name, jersey\_number, team\_id\}$ and $\{team\_id, jersey\_number\} \to player\_id$ are preserved in `Players`.
  - $match\_id \to \{match\_date, tournament\_id, venue\_id\}$ is preserved in `Matches`.
  - $\{match\_id, player\_id\} \to \{points\_scored, assists, \dots\}$ is preserved in `Player_Performance`.
- Every dependency in $F$ lives inside one of the decomposed tables, so $(F_{Sports} \cup F_{Venues} \cup F_{Tournaments} \cup F_{Teams} \cup F_{Players} \cup F_{Matches} \cup F_{Player\_Performance})^+ = F^+$. Thus, our 3NF/BCNF schema achieves **both Lossless Join and 100% Dependency Preservation**.
