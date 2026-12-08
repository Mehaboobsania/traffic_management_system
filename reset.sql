-- Drop all project objects so `code` can be re-run on an existing schema.
-- Run first only when you no longer need the data. Foreign-key-safe order.

DROP VIEW accident_details;

DROP TABLE accident;       -- references traffic_zones + vehicles
DROP TABLE vehicles;       -- references drivers
DROP TABLE traffic_signals;   -- references traffic_zones
DROP TABLE traffic_monitoring;-- references traffic_zones
DROP TABLE drivers;        -- referenced by vehicles (now dropped)
DROP TABLE traffic_zones;  -- referenced by accident/signals/monitoring

-- Re-run:  @reset.sql   then   @code    (SQL*Plus / SQLcl)
-- On a clean schema, just run `code` directly. Oracle has no DROP ... IF EXISTS;
-- ignore "object does not exist" errors from DROPs when objects aren't present.
