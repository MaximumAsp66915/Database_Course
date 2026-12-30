-- RDISE Phase III: tests for sp_finalize_run (P01) and trg_measurement_guard (T01).
-- Run in psql after objects.sql, WITHOUT ON_ERROR_STOP
-- Every test is its own transaction and ends with ROLLBACK
SET search_path TO rdise, public;

------------------------------------------------------------------ P01
\echo '--- P01-a (valid): finalize run 1029 as completed'
-- Expected: CALL succeeds
BEGIN;
CALL sp_finalize_run(1029, 'completed', '2026-11-03 18:30');
SELECT run_id, status, ended_at, passed FROM v_run_results WHERE run_id = 1029;
ROLLBACK;

\echo '--- P01-b (valid): cancel incomplete run 1006'
-- Expected: succeeds although no measurement exists
BEGIN;
CALL sp_finalize_run(1006, 'cancelled', '2026-11-03 18:30');
SELECT run_id, status, ended_at, passed FROM v_run_results WHERE run_id = 1006;
ROLLBACK;

\echo '--- P01-c (invalid): complete run 1006 without required measurements'
-- EXPECTED ERROR: run 1006 lacks valid measurements for 2 of 2 required metrics.
BEGIN;
SAVEPOINT s;
CALL sp_finalize_run(1006, 'completed', '2026-11-03 18:30');
ROLLBACK TO s;
SELECT run_id, status, ended_at FROM test_run WHERE run_id = 1006;
ROLLBACK;

\echo '--- P01-d (invalid): finalize an already completed run'
-- EXPECTED ERROR: run 1000 is completed and cannot be finalized again.
BEGIN;
SAVEPOINT s;
CALL sp_finalize_run(1000, 'cancelled', '2026-11-03 18:30');
ROLLBACK TO s;
ROLLBACK;

------------------------------------------------------------------ T01
\echo '--- T01-a (valid): insert, update and delete on running run 1006'
-- Expected: all three succeed
BEGIN;
INSERT INTO measurement VALUES (1006, 'M01', 95), (1006, 'M02', 80);
UPDATE measurement SET value = 70 WHERE run_id = 1006 AND metric_id = 'M02';
DELETE FROM measurement WHERE run_id = 1006 AND metric_id = 'M01';
SELECT * FROM measurement WHERE run_id = 1006;
ROLLBACK;

\echo '--- T01-b (invalid): changes on completed or cancelled runs'
-- EXPECTED ERRORS: insert into completed run 1000; update of run 1001;
-- delete from canceled run 1005
BEGIN;
SAVEPOINT s;
INSERT INTO measurement VALUES (1000, 'M03', 1);
ROLLBACK TO s;
UPDATE measurement SET value = 99 WHERE run_id = 1001 AND metric_id = 'M01';
ROLLBACK TO s;
DELETE FROM measurement WHERE run_id = 1005;
ROLLBACK TO s;
SELECT run_id, status FROM test_run WHERE run_id IN (1000, 1001, 1005);
ROLLBACK;

\echo '--- T01-c (invalid): metric not defined for the method of the run'
-- EXPECTED ERROR: metric M03 is not defined for method TM01 of run 1006.
BEGIN;
SAVEPOINT s;
INSERT INTO measurement VALUES (1006, 'M03', 1);
ROLLBACK TO s;
SELECT metric_id FROM method_metric
                 WHERE method_id = (SELECT tr.method_id FROM test_run tr
                                                        WHERE run_id = 1006);
ROLLBACK;

\echo '--- T01-d (invalid): NaN, Infinity, non-integer value'
-- EXPECTED ERRORS (one each): finite value (NaN); finite value (Infinity);
BEGIN;
SAVEPOINT s;
INSERT INTO measurement VALUES (1006, 'M01', 'NaN');
ROLLBACK TO s;
INSERT INTO measurement VALUES (1006, 'M01', 'Infinity');
ROLLBACK TO s;
INSERT INTO measurement VALUES (1006, 'M01', 100.5);
ROLLBACK TO s;
ROLLBACK;
