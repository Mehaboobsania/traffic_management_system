# traffic_management_system

A small **Oracle SQL** project for a Traffic Management System (a DBMS lab
project). There is **no compiled application and no build step**: the deliverable
is a single runnable SQL script, [`code`](./code). The original write-up is kept
as a read-only reference document; it is not part of any build.

## What's in this repo

- `code` — Oracle SQL script (UTF-8, `--` comments), in four parts:
  1. **DDL** — creates six tables (see [Schema](#schema)).
  2. **DML** — seeds five sample rows per table.
  3. **View** — `accident_details` (see [accident_details view](#accident_details-view)).
  4. **Example queries** — ready-to-run `SELECT` examples.
- `traffic management system[1][2][1].docx` — original lab report (background,
  ER diagram, schema notes, sample output). Documentation only.
- `README.md` — this file.

## Requirements

- An **Oracle Database** (any recent version). The script uses Oracle types
  `NUMBER`, `VARCHAR2`, `DATE` and the `TO_DATE(...)` function, so it is not
  portable to SQLite / MySQL / PostgreSQL as-is.
- A SQL client: **SQL\*Plus**, **SQLcl**, or **Oracle SQL Developer**. No client
  is bundled here. No compilers, package manager, or external libraries are
  needed, and no hardware is required.

## Build / run

There is no build artifact to produce; "building" means creating the schema and
loading the sample data. Connect to an Oracle schema/user that may create
objects and run the script, e.g.:

```sh
# SQL*Plus
sqlplus user/password@//host:1521/service @code

# SQLcl
sql user/password@host:1521/service @code
```

or open `code` in Oracle SQL Developer and run it (Run Script / F5). The script
targets your current schema; it does not `CREATE USER` or grant privileges.

**Re-running:** the script uses plain `CREATE TABLE` / `CREATE VIEW` (not
`CREATE OR REPLACE` or `IF EXISTS`). Drop the existing objects first if you run
it again, e.g. `DROP VIEW accident_details;` then `DROP TABLE ...` in
foreign-key order.

## Schema

Foreign keys are shown as `→`. All keys are `NUMBER`; strings are `VARCHAR2`;
dates are `DATE`.

- **traffic_zones** — `zone_id` PK; `zone_type`, `location`.
- **traffic_monitoring** — `zone_id` → `traffic_zones`, `occurred`; PK
  (`zone_id`, `occurred`).
- **traffic_signals** — `signal_id` PK; `zone_id` → `traffic_zones`; `type`.
- **drivers** — `driver_id` PK; `driver_name`, `contact_info`.
- **vehicles** — `vehicle_id` PK; `owner_id` → `drivers`; `contact_info`;
  `license_issued_date`.
- **accident** — `accident_id` PK; `zone_id` → `traffic_zones`; `location`,
  `date`, `description`, `severity`. (`location NUMBER` is stored as-is; it is
  not itself constrained to reference `traffic_zones`.)

## `accident_details` view

```sql
SELECT tz.zone_id, tz.zone_type, a.accident_id, a.severity,
       tm.occurred AS monitoring_time, ts.type AS signal_type, d.driver_name
FROM traffic_zones tz
LEFT JOIN traffic_monitoring tm ON tz.zone_id = tm.zone_id
LEFT JOIN traffic_signals    ts ON tz.zone_id = ts.zone_id
LEFT JOIN accident           a  ON tz.zone_id = a.zone_id
LEFT JOIN vehicles           v  ON v.owner_id IS NOT NULL
LEFT JOIN drivers            d  ON v.owner_id = d.driver_id;
```

> **Note (not changed, flagged for awareness):** `accident` has no key linking
> it to `vehicles` / `drivers`, and `vehicles` is joined on
> `v.owner_id IS NOT NULL`, so `driver_name` is not correlated to a specific
> accident and the view can return duplicate rows. A faithful one-row-per-
> accident version would need an accident→vehicle (or accident→driver) key in
> the schema. Left as-is to keep changes minimal; only the syntax was fixed
> (`LEFT JOIN vehicle` → `LEFT JOIN vehicles`, missing comma).

## Verification status

- **Build NOT verified on Oracle.** No Oracle database, `sqlplus`, or `sqlcl`
  is available in this environment, and the project has no build system.
- As a *syntax/execution sanity check only*, the script was run against an
  in-memory **SQLite** database with a `TO_DATE` shim: all statements executed
  without error. SQLite is not Oracle, so this does not guarantee Oracle
  acceptance; verify on a real Oracle instance before relying on it.

## Changes on this branch (`update/build-and-docs`)

Minimal, safe cleanups; original intent preserved:

- Converted bare section headers (`1. Create Tables:`, `2.Insert into ...`, …)
  into `--` comments so `code` runs as a script.
- Fixed a corrupted closing quote in `INSERT ... 'Maple Street'` (a stray
  U+2019 `’` → ASCII `'`), and normalized the file to UTF-8 with no BOM.
- Added a missing comma in `accident_details` (`tz.zone_type,`).
- `LEFT JOIN vehicle` → `LEFT JOIN vehicles`.
- Fixed example query selecting `license_issued_date` from `drivers`; it now
  joins `vehicles`.
- Comment typo `deivers` → `drivers`.
- Improved this README.
