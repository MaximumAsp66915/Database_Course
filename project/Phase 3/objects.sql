-- RDISE Phase III: views, function, procedure and trigger.
-- Definition order matters:
-- fn_run_passed -> v_run_results -> v_project_summary, then the trigger.
SET search_path TO rdise, public;

-- F01: pass/fail of one run. NULL for running/canceled runs; error for
-- a NULL or unknown run id. Read-only.
CREATE OR REPLACE FUNCTION rdise.fn_run_passed(p_run_id bigint)
RETURNS boolean
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_status        text;
    v_method_id     text;
    v_required      integer;
    v_recorded      integer;
    v_valid         integer;
BEGIN
    IF p_run_id IS NULL THEN
        RAISE EXCEPTION 'fn_run_passed: run id must not be NULL';
    END IF;

    SELECT status, method_id INTO v_status, v_method_id
    FROM rdise.test_run WHERE run_id = p_run_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'fn_run_passed: run % does not exist', p_run_id;
    END IF;

    IF v_status <> 'completed' THEN
        RETURN NULL;
    END IF;

    -- Required metrics of the method: how many, how many recorded, and how
    -- many recorded values are valid and inside the acceptance bounds.
    SELECT COUNT(*),
           COUNT(me.run_id),
           COUNT(me.run_id) FILTER (
               WHERE (m.numeric_kind = 'decimal' OR me.value = trunc(me.value))
                 AND (m.domain_min IS NULL OR me.value >= m.domain_min)
                 AND (m.domain_max IS NULL OR me.value <= m.domain_max)
                 AND (mm.accept_min IS NULL OR me.value >= mm.accept_min)
                 AND (mm.accept_max IS NULL OR me.value <= mm.accept_max))
    INTO v_required, v_recorded, v_valid
    FROM rdise.method_metric mm
    JOIN rdise.metric m ON m.metric_id = mm.metric_id
    LEFT JOIN rdise.measurement me
           ON me.run_id = p_run_id AND me.metric_id = mm.metric_id
    WHERE mm.method_id = v_method_id AND mm.is_required;

    RETURN v_required >= 1 AND v_recorded = v_required AND v_valid = v_required; -- however v_recorded = v_required is redundant
END;
$$;

-- V01: one row per run with required/recorded counts and pass result.
CREATE OR REPLACE VIEW rdise.v_run_results AS
SELECT tr.run_id,
       tr.prototype_id,
       tr.version_no,
       tr.method_id,
       tr.executed_by,
       tr.started_at,
       tr.ended_at,
       tr.status,
       (SELECT COUNT(*)
        FROM rdise.method_metric mm
        WHERE mm.method_id = tr.method_id AND mm.is_required) AS required_count,
       (SELECT COUNT(*)
        FROM rdise.method_metric mm
        JOIN rdise.measurement me
          ON me.metric_id = mm.metric_id AND me.run_id = tr.run_id
        WHERE mm.method_id = tr.method_id AND mm.is_required) AS recorded_required_count,
       rdise.fn_run_passed(tr.run_id) AS passed
FROM rdise.test_run tr;

-- V02: one row per project; every count is a separate subquery so that
-- joins cannot multiply rows.
CREATE OR REPLACE VIEW rdise.v_project_summary AS
SELECT p.project_id,
       p.title AS project_title,
       (SELECT COUNT(*)
        FROM rdise.prototype x
        WHERE x.project_id = p.project_id) AS prototype_count,
       (SELECT COUNT(*)
        FROM rdise.prototype x
        JOIN rdise.prototype_version pv ON pv.prototype_id = x.prototype_id
        WHERE x.project_id = p.project_id) AS version_count,
       (SELECT COUNT(*)
        FROM rdise.prototype x
        JOIN rdise.test_run tr ON tr.prototype_id = x.prototype_id
        WHERE x.project_id = p.project_id
          AND tr.status = 'completed') AS completed_run_count,
       (SELECT COUNT(*)
        FROM rdise.prototype x
        JOIN rdise.v_run_results rr ON rr.prototype_id = x.prototype_id
        WHERE x.project_id = p.project_id
          AND rr.passed IS TRUE) AS passed_run_count,
       (SELECT COUNT(*)
        FROM rdise.prototype x
        JOIN rdise.issue i ON i.prototype_id = x.prototype_id
        WHERE x.project_id = p.project_id
          AND i.status = 'open') AS open_issue_count
FROM rdise.project p;

-- P01: finalize a running run. All checks come first; the UPDATE is the
-- last statement, and any error aborts the call without changes.
-- No COMMIT/ROLLBACK here: the caller owns the transaction.
CREATE OR REPLACE PROCEDURE rdise.sp_finalize_run(
    p_run_id bigint,
    p_final_status text,
    p_ended_at timestamp without time zone
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status        text;
    v_method_id     text;
    v_started_at    timestamp without time zone;
    v_required      integer;
    v_valid         integer;
BEGIN
    IF p_run_id IS NULL OR p_final_status IS NULL OR p_ended_at IS NULL THEN
        RAISE EXCEPTION 'sp_finalize_run: no argument may be NULL';
    END IF;

    -- Lock the run so that its status and measurements cannot change meanwhile.
    SELECT status, method_id, started_at
    INTO v_status, v_method_id, v_started_at
    FROM rdise.test_run WHERE run_id = p_run_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'sp_finalize_run: run % does not exist', p_run_id;
    END IF;
    IF v_status <> 'running' THEN
        RAISE EXCEPTION 'sp_finalize_run: run % is % and cannot be finalized again',
            p_run_id, v_status;
    END IF;
    IF p_final_status NOT IN ('completed', 'cancelled') THEN
        RAISE EXCEPTION 'sp_finalize_run: final status must be completed or cancelled, got %',
            p_final_status;
    END IF;

    IF p_ended_at IN ('infinity', '-infinity') THEN
        RAISE EXCEPTION 'sp_finalize_run: end time must be finite';
    END IF;
    IF p_ended_at <> date_trunc('minute', p_ended_at) THEN
        RAISE EXCEPTION 'sp_finalize_run: end time % must have minute precision', p_ended_at;
    END IF;
    IF p_ended_at < v_started_at THEN
        RAISE EXCEPTION 'sp_finalize_run: end time % is before start time %',
            p_ended_at, v_started_at;
    END IF;

    IF p_final_status = 'completed' THEN
        -- Every required metric needs a valid measurement (type and domain, also
        -- acceptance bounds are not required to complete).
        SELECT COUNT(*),
               COUNT(me.run_id) FILTER (
                   WHERE (m.numeric_kind = 'decimal' OR me.value = trunc(me.value))
                     AND (m.domain_min IS NULL OR me.value >= m.domain_min)
                     AND (m.domain_max IS NULL OR me.value <= m.domain_max))
        INTO v_required, v_valid
        FROM rdise.method_metric mm
        JOIN rdise.metric m ON m.metric_id = mm.metric_id
        LEFT JOIN rdise.measurement me
               ON me.run_id = p_run_id AND me.metric_id = mm.metric_id
        WHERE mm.method_id = v_method_id AND mm.is_required;

        IF v_required = 0 THEN
            RAISE EXCEPTION 'sp_finalize_run: method % has no required metric', v_method_id;
        END IF;
        IF v_valid <> v_required THEN
            RAISE EXCEPTION 'sp_finalize_run: run % lacks valid measurements for % of % required metrics',
                p_run_id, v_required - v_valid, v_required;
        END IF;
    END IF;

    UPDATE rdise.test_run
    SET status = p_final_status, ended_at = p_ended_at
    WHERE run_id = p_run_id;
END;
$$;

-- T01: backing function of the measurement guard trigger.
CREATE OR REPLACE FUNCTION rdise.fn_measurement_guard()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_status      text;
    v_method_id   text;
    v_kind        text;
    v_min         numeric;
    v_max         numeric;
BEGIN
    IF TG_OP = 'DELETE' THEN
        SELECT status INTO v_status
        FROM rdise.test_run WHERE run_id = OLD.run_id FOR UPDATE;
        IF v_status <> 'running' THEN
            RAISE EXCEPTION 'measurement guard: run % is not running, its measurements cannot be deleted',
                OLD.run_id;
        END IF;
        RETURN OLD;
    END IF;

    IF TG_OP = 'UPDATE' AND (NEW.run_id IS NULL OR NEW.run_id <> OLD.run_id
            OR NEW.metric_id IS NULL OR NEW.metric_id <> OLD.metric_id) THEN
        RAISE EXCEPTION 'measurement guard: run_id and metric_id cannot be changed';
    END IF;

    -- INSERT and UPDATE: the run must exist and still be running.
    SELECT status, method_id INTO v_status, v_method_id
    FROM rdise.test_run WHERE run_id = NEW.run_id FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'measurement guard: run % does not exist', NEW.run_id;
    END IF;
    IF v_status <> 'running' THEN
        RAISE EXCEPTION 'measurement guard: run % is %, only running runs accept changes',
            NEW.run_id, v_status;
    END IF;

    -- The metric must be defined for the method of the run.
    SELECT m.numeric_kind, m.domain_min, m.domain_max
    INTO v_kind, v_min, v_max
    FROM rdise.method_metric mm
    JOIN rdise.metric m ON m.metric_id = mm.metric_id
    WHERE mm.method_id = v_method_id AND mm.metric_id = NEW.metric_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'measurement guard: metric % is not defined for method % of run %',
            NEW.metric_id, v_method_id, NEW.run_id;
    END IF;

    -- Value: finite, numeric kind and domain (acceptance bounds not checked).
    IF NEW.value = 'NaN' OR NEW.value IN ('Infinity', '-Infinity') THEN
        RAISE EXCEPTION 'measurement guard: value must be finite, got %', NEW.value;
    END IF;
    IF v_kind = 'integer' AND NEW.value <> trunc(NEW.value) THEN
        RAISE EXCEPTION 'measurement guard: metric % is integer-valued, got %',
            NEW.metric_id, NEW.value;
    END IF;
    IF (v_min IS NOT NULL AND NEW.value < v_min)
       OR (v_max IS NOT NULL AND NEW.value > v_max) THEN
        RAISE EXCEPTION 'measurement guard: value % is outside the domain of metric %',
            NEW.value, NEW.metric_id;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_measurement_guard ON rdise.measurement;
CREATE TRIGGER trg_measurement_guard
BEFORE INSERT OR UPDATE OR DELETE ON rdise.measurement
FOR EACH ROW EXECUTE FUNCTION rdise.fn_measurement_guard();
