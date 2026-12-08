# traffic_management_system

A **complete, runnable Oracle SQL** project for a Traffic Management System, built
from the repo's original `code` + the bundled lab report
`traffic management system[1][2][1].docx`. No compiled application or external
library is required; the deliverable is SQL.

> **Completeness / corrections:** this version keeps the original tables, seed
> data, view, and all original + report queries, while fixing every known
> inconsistency found in the original `code`, report SQL, and `accident_details`
> view. See [Corrections](#corrections). Originals remain in git history; the
> `.docx` is a read-only reference document. Original detailed report contents
> (schema notes, ER diagram, claimed sample output) informed this build; the
> claimed `accident_details` output is reproduced + verified on SQLite (see
> [Verification](#verification)).

---

## Contents

- **`code`** — complete Oracle SQL script:
  1. **DDL** — six tables + added `accident.vehicle_id`.
  2. **DML** — five sample rows per table; accident `location` set to `zone_id`
     (original placeholder numbers removed); one accident per zone + vehicle in
     the sample data.
  3. **View** — corrected `accident_details` (one row per accident; driver
     resolves accident→vehicle→driver).
  4. **Examples** — all original + report `SELECT`s, corrected; plus
     zone/accident/driver/vehicle/accident analysis queries.
- **`reset.sql`** — drop all project objects in FK-safe order for re-running.
- **`traffic management system[1][2][1].docx`** — original lab report
  (background, ER diagram, schema, sample output). Documentation only.
- **`README.md`** — this file.

## Requirements

- **Oracle Database** + SQL client (**SQL\*Plus**, **SQLcl**, or **Oracle SQL
  Developer**), or any Oracle-compatible engine. Oracle types `NUMBER`,
  `VARCHAR2`, `DATE`, `TO_DATE`, views; no external libraries. **No Oracle
  server is bundled.**

## Build / run

```sh
# fresh schema
sqlplus user/password@//host:1521/service @code
#   or SQLcl:   sql user/password@host:1521/service @code
#   or SQL Developer: open `code`, Run Script (F5)

# re-run on existing schema
sqlplus user/password@//host:1521/service @reset.sql   # then run `code`
```

Runs against your current schema; it does not `CREATE USER` or grant
privileges. **Re-running** requires `@reset.sql` first (or manual `DROP`s):
`CREATE TABLE` / `CREATE VIEW` are not `CREATE OR REPLACE`. `reset.sql` prints
harmless "object does not exist" notices if nothing exists yet. Because SQL\*
Plus/SQLcl stop or error on failed `DROP`s by default depending on settings,
drop existing objects first on a reused schema.

Sample output for `SELECT * FROM accident_details ORDER BY zone_id;`:

| zone_id | zone_type | accident_id | severity | monitoring_time | signal_type | driver_name |
|---|---|---|---|---|---|---|
| 101 | School Zone | 107 | Medium | 2025-07-08 07:45 | Pedestrian Crossing | Aman Verma |
| 102 | Junction | 108 | Low | 2025-07-08 08:30 | Red Light | Priya Nair |
| 103 | Expressway | 109 | High | 2025-07-08 09:00 | Sensor-Based | Ravi Singh |
| 104 | Commercial Area | 110 | Medium | 2025-07-08 09:30 | Smart LED Signal | Sneha Das |
| 105 | Residential Zone | 111 | Low | 2025-07-08 10:00 | Roundabout Stop | Karthik Rao |

## Schema

**traffic_zones** — `zone_id` PK; `zone_type`, `location`.  
**traffic_monitoring** — `zone_id` FK→`traffic_zones`; `occurred`; PK
(`zone_id`, `occurred`).  
**traffic_signals** — `signal_id` PK; `zone_id` FK→`traffic_zones`; `type`.  
**drivers** — `driver_id` PK; `driver_name`, `contact_info`.  
**vehicles** — `vehicle_id` PK; `owner_id` FK→`drivers`; `contact_info`;
`license_issued_date`.  
**accident** — `accident_id` PK; `zone_id` FK→`traffic_zones`; `location`
(NUMBER); `date`; `description`; `severity`; **`vehicle_id`
FK→`vehicles`** *(added)*.

Foreign keys are `→`. All keys are `NUMBER`; strings `VARCHAR2`; dates `DATE`.
The `location NUMBER` column in `accident` retains the original type; it holds
`zone_id` in sample data and is separate from `zone_id`. (The `.docx` schema
notes variously call accident time `accident_date`/`date`, location
`location`, and a `PORTFOLIO_VIEW` name; the actual original schema uses
`accident.date`, `accident.location`, `zone_id`, and `accident_details`.)

## `accident_details` view

```sql
SELECT tz.zone_id, tz.zone_type, a.accident_id, a.severity,
       tm.occurred AS monitoring_time, ts.type AS signal_type, d.driver_name
FROM accident a
JOIN traffic_zones tz ON tz.zone_id = a.zone_id
LEFT JOIN traffic_monitoring tm ON tm.zone_id = a.zone_id
   AND tm.occurred = (SELECT MIN(tm2.occurred) FROM traffic_monitoring tm2
                      WHERE tm2.zone_id = a.zone_id)
LEFT JOIN traffic_signals ts ON ts.zone_id = a.zone_id
   AND ts.signal_id = (SELECT MIN(ts2.signal_id) FROM traffic_signals ts2
                       WHERE ts2.zone_id = a.zone_id)
LEFT JOIN vehicles v ON v.vehicle_id = a.vehicle_id
LEFT JOIN drivers d ON d.driver_id = v.owner_id;
```

- **One row per accident.** `monitoring_time` + `signal_type` pick the earliest
  monitoring event + lowest `signal_id` in the accident's zone; `driver_name`
  follows accident→vehicle→driver. Zones with multiple accidents,
  monitoring events, or signals no longer fan out accident rows.
- Requires `accident.vehicle_id` → `vehicles.vehicle_id`. Accidents without a
  vehicle (if added) still appear with `driver_name = NULL`.

## Corrections

Fixed in original `code` + report SQL, intent preserved; originals in git
history; `.docx` unmodified. Nothing invented beyond what's needed to make the
claimed `accident_details` output reproduce.

1. Bare section headers converted to `--` comments.
2. Corrupted `'Maple Street’` quote → ASCII `'`; file UTF-8, no BOM.
3. Missing comma in `accident_details` (`tz.zone_type,`).
4. `LEFT JOIN vehicle` → `vehicles`.
5. `vehicles` was joined on `owner_id IS NOT NULL` (no-op, fans out every
   driver per accident); replaced with `a.vehicle_id → v.vehicle_id → d`.
   **Added `accident.vehicle_id`.**
6. Accident placeholder `location` numbers (329/333/337/342/346) → `zone_id`;
   `location NUMBER` type unchanged. (Separate `zone_id` already holds the FK.)
7. `license_issued_date` example read from `drivers` → `vehicles`. *(A second
   example selecting `vehicle_id, contact_info FROM vehicles` retained.)*
8. `deivers` → `drivers`.
9. Broken examples corrected; original `'Major'/'Fatal'` query retained +
   separate query matching seeded `'Medium'/'High'`.
10. Fan-out from `traffic_monitoring` / `traffic_signals` (multiple per zone)
    removed in `accident_details`; deterministic picks chosen.
11. **`reset.sql`** added for re-runnable clean builds.
12. Original `PORTFOLIO_VIEW` name in `.docx`; actual view name
    `accident_details` (original `code` name) used.

**Not changed** (preserved): table + column names (except added `vehicle_id`),
data types, seed values except corrected accident `location` + sample links,
five-row samples, all original query intent, `.docx`. No renaming `accident.date`
or `accident.location`, no real-time IoT/AI features — `.docx` abstract /
appendix marketing text is background, not implementable requirements. (Findings
in my earlier notes about `accident.location NUMBER` + `accident.date` naming
vs `.docx` `accident_date` are reconciled here; `.docx` internal inconsistencies
are documented, not blindly applied.)

## Verification

- **Oracle:** *not run on real Oracle.* No Oracle server, `sqlplus`, `sqlcl`,
  or SQL Developer in this environment. Build NOT claimed verified on Oracle.
- **Oracle syntax parse:** `sqlfluff` (Oracle dialect) parsed `code` with **0
  violations**; this is parse-check only, not runtime. *(Does not prove Oracle
  server acceptance of every reserved identifier; run `@reset.sql` + `@code`
  + sample queries on a scratch Oracle schema.)*
- **Output reproduction:** corrected `accident_details` view + seed data run
  against in-memory **SQLite** (with Oracle schema translated) and **exactly
  reproduces** the report's claimed `accident_details` 5-row sample output +
  one row per accident. SQLite ≠ Oracle; Oracle runtime still unverified.
- **Original SQLite check** (earlier minimal version) also executed without
  error; superseded by this corrected version.
- **Syntax errors fixed:** original script would not run (bare headers,
  corrupted quote, missing comma, `vehicle` vs `vehicles`, broken view joins,
  broken examples); corrected version passes checks above.

## Known remaining (documented, not silently changed)

- `.docx` contains internally inconsistent schema notes (`accident_date` vs
  actual `date`, `PORTFOLIO_VIEW` vs actual `accident_details`, claimed
  accident `location FK` vs actual `zone_id`, `VARCHAR2`/`NUMBER` details for
  accident `location`, `Major/Fatal` vs seeded `Medium/Low/High`, `Maple Street’`
  corrupted quote, incomplete `CREATE TABLE` + `CREATE VIEW` SQL in the report).
  We correct what's needed for a runnable build + matching the claimed
  `accident_details` output, not rewrite the original report.
- Accident→driver linkage uses **vehicle ownership**; no separate
  accident→driver key exists in the original `.docx`. Added `vehicle_id`
  is my minimal correction, not a restoration of an original key.
- Real hardware traffic data, IoT, AI analytics, pgvector, real-time alerts,
  access control, GUI, dashboards, deployment: out of scope; `.docx`
  abstract/future-work claims are not requirements in source.

---

## Changes on branch `update/complete-builds`

See `git log` + `git diff main...update/complete-builds`. `main` receives these
changes when merged. No secrets or generated artifacts committed; original
`.docx` unmodified; no tests on `main` overwritten.
