-- Routines created by 005 pin `search_path` to `public, pg_temp`. That is
-- correct when the application tables live in `public`, but this project also
-- supports running them from a dedicated `classmate` schema (the database-level
-- default search_path is `classmate, public`). With the routines pinned to
-- `public`, calls such as get_attendance_summary() fail with
-- `relation "subjects" does not exist` (SQLSTATE 42P01).
--
-- Keep the routines pinned (for the same name-resolution safety as 005) but
-- include the application schema first, matching the database default. The
-- schema list is fixed so an untrusted session still cannot redirect lookups.
--
-- Idempotent: ALTER ... SET search_path can be re-applied safely.

SET LOCAL search_path = classmate, public, pg_temp;

ALTER FUNCTION get_attendance_summary(integer, numeric)
  SET search_path = classmate, public, pg_temp;

ALTER FUNCTION get_dashboard_classes(integer, smallint)
  SET search_path = classmate, public, pg_temp;

ALTER FUNCTION get_due_soon_works(integer, date, integer)
  SET search_path = classmate, public, pg_temp;

ALTER PROCEDURE mark_attendance(integer, integer, integer, date, text, text, integer, boolean)
  SET search_path = classmate, public, pg_temp;

ALTER PROCEDURE set_work_status(integer, integer, text, integer)
  SET search_path = classmate, public, pg_temp;
