================================================================================
ArenaStats - Sports Statistics and Performance Management System
University DBMS Project (MySQL 8.0 / MySQL Workbench / SQL Only)
================================================================================

1. TECHNOLOGY STACK (STRICT)
   - Database Engine : MySQL 8.0+ (tested on MySQL Community Server 8.0.46)
   - Client Tool     : MySQL Workbench 8.0 CE
   - Language        : Standard SQL / MySQL DDL, DML, DQL, Views, Transactions
   - Note            : No frontend, backend, or external programming framework is
                       used, in strict compliance with assignment guidelines.

2. DIRECTORY STRUCTURE
   ArenaStats_DBMS_Project/
   ├── SQL/
   │   ├── 01_Create_Database.sql
   │   ├── 02_Create_Tables.sql
   │   ├── 03_Insert_Sample_Data.sql
   │   ├── 04_Alter_Update_Delete.sql
   │   ├── 05_Basic_SQL_Queries.sql
   │   ├── 06_Aggregate_GroupBy.sql
   │   ├── 07_Joins.sql
   │   ├── 08_Subqueries_Union.sql
   │   ├── 09_Views.sql
   │   └── 10_Validation_Testing.sql
   ├── Documentation/
   │   ├── Project_Report.docx
   │   ├── ER_Diagram.png
   │   ├── ER_Diagram.md
   │   ├── Relational_Schema.md
   │   ├── Data_Dictionary.md
   │   ├── Functional_Dependencies.md
   │   └── Normalization_Report.md
   └── README.txt

3. HOW TO EXECUTE IN MYSQL WORKBENCH
   Step 1: Open MySQL Workbench and connect to your local MySQL 8.0 instance.
   Step 2: Open and run SQL scripts in numerical order (01 through 09) using
           the Lightning Bolt (Execute All) button:
             1) 01_Create_Database.sql    (Creates & selects arenastats_db)
             2) 02_Create_Tables.sql      (Creates 12 BCNF tables + constraints)
             3) 03_Insert_Sample_Data.sql (Populates multi-sport sample data)
             4) 04_Alter_Update_Delete.sql(ALTER TABLE, safe DROP TABLE, DML)
             5) 05_Basic_SQL_Queries.sql  (SELECT, WHERE, ORDER BY, DISTINCT, LIMIT)
             6) 06_Aggregate_GroupBy.sql  (COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING)
             7) 07_Joins.sql              (INNER, LEFT, RIGHT, FULL OUTER via UNION)
             8) 08_Subqueries_Union.sql   (Nested/Correlated, UNION, INTERSECT, MINUS)
             9) 09_Views.sql              (CREATE, SELECT, UPDATE, DROP VIEW)
   Step 3: For 10_Validation_Testing.sql, disable "Stop on Errors" or run each
           test case block individually to observe the expected constraint error
           codes (1062, 1048, 1452, 3819, 1451) and transaction rollbacks.
           From MySQL CLI, you can run:
             mysql -u root -p --table --force < SQL/10_Validation_Testing.sql

4. DATABASE HIGHLIGHTS
   - 12 Normalized Tables (BCNF): Sports, Venues, Teams, Coaches, Team_Coaches,
     Players, Tournaments, Tournament_Teams, Matches, Match_Teams, Match_Results,
     Player_Performance.
   - Relationship Coverage: 1:1 (Matches <-> Match_Results), 1:M, and M:N resolved
     via 4 junction tables.
   - Business Rule Enforcement: Unique jersey numbers per team, prevention of
     self-matches via UNIQUE(match_id, team_id), non-negative scores/stats,
     valid tournament date ranges, and ON DELETE RESTRICT referential integrity.
================================================================================
