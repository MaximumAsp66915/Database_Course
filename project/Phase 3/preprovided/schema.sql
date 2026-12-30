-- RDISE course project: Phase III shared schema.
-- Target: PostgreSQL 16 or later. File encoding: UTF-8.
-- Run this file ONCE in a fresh database, then run insertion.sql.
-- Tables are in schema rdise. In later sessions, use rdise.table_name
-- or execute: SET search_path TO rdise, public;
-- This file installs tables, base constraints and supporting indexes only.
-- The views, application function, procedure and trigger of Phase III
-- are intentionally left for students to implement after loading the data.
-- No existing schema, table or data is dropped or overwritten.

BEGIN;
CREATE SCHEMA rdise;
SET LOCAL search_path TO rdise, public;

CREATE TABLE researcher (
    researcher_id text PRIMARY KEY,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL UNIQUE
);

CREATE TABLE researcher_phone (
    researcher_id text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    phone_number text NOT NULL,
    PRIMARY KEY (researcher_id, phone_number)
);

CREATE TABLE team (
    team_id text PRIMARY KEY,
    name text NOT NULL,
    activity_description text NOT NULL
);

CREATE TABLE team_membership (
    team_id text NOT NULL REFERENCES team ON DELETE RESTRICT,
    researcher_id text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    started_on date NOT NULL,
    role_name text NOT NULL,
    CONSTRAINT ck_membership_start_finite CHECK (isfinite(started_on)),
    PRIMARY KEY (team_id, researcher_id)
);

CREATE TABLE project (
    project_id text PRIMARY KEY,
    title text NOT NULL,
    objective text NOT NULL,
    started_on date NOT NULL,
    planned_end_on date,
    team_id text NOT NULL,
    scientific_lead_id text NOT NULL,
    CONSTRAINT ck_project_finite_dates CHECK (
        isfinite(started_on) AND (planned_end_on IS NULL OR isfinite(planned_end_on))
    ),
    CONSTRAINT ck_project_dates CHECK (
        planned_end_on IS NULL OR planned_end_on >= started_on
    ),
    CONSTRAINT fk_project_lead_membership
        FOREIGN KEY (team_id, scientific_lead_id)
        REFERENCES team_membership (team_id, researcher_id) ON DELETE RESTRICT
);

CREATE TABLE prototype (
    prototype_id text PRIMARY KEY,
    project_id text NOT NULL REFERENCES project ON DELETE RESTRICT,
    name text NOT NULL,
    purpose_description text NOT NULL
);

CREATE TABLE software_prototype (
    prototype_id text PRIMARY KEY REFERENCES prototype ON DELETE RESTRICT,
    repository_url text NOT NULL
);

CREATE TABLE physical_prototype (
    prototype_id text PRIMARY KEY REFERENCES prototype ON DELETE RESTRICT,
    physical_unit_id text NOT NULL UNIQUE,
    unit_description text NOT NULL
);

CREATE TABLE prototype_version (
    prototype_id text NOT NULL REFERENCES prototype ON DELETE RESTRICT,
    version_no integer NOT NULL,
    registered_at timestamp without time zone NOT NULL,
    registered_by text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    change_description text NOT NULL,
    package_uri text NOT NULL,
    PRIMARY KEY (prototype_id, version_no),
    CONSTRAINT ck_prototype_version_no CHECK (version_no > 0),
    CONSTRAINT ck_prototype_version_minute CHECK (
        isfinite(registered_at) AND registered_at = date_trunc('minute', registered_at)
    )
);

CREATE TABLE software_version (
    prototype_id text NOT NULL REFERENCES software_prototype ON DELETE RESTRICT,
    version_no integer NOT NULL,
    primary_language text NOT NULL,
    runtime_or_compiler text NOT NULL,
    operating_system text NOT NULL,
    target_architecture text NOT NULL,
    PRIMARY KEY (prototype_id, version_no),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version ON DELETE RESTRICT
);

CREATE TABLE physical_version (
    prototype_id text NOT NULL REFERENCES physical_prototype ON DELETE RESTRICT,
    version_no integer NOT NULL,
    hardware_configuration text NOT NULL,
    PRIMARY KEY (prototype_id, version_no),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version ON DELETE RESTRICT
);

CREATE TABLE dataset (
    dataset_id text PRIMARY KEY,
    name text NOT NULL,
    content_type text NOT NULL,
    description text NOT NULL,
    responsible_researcher_id text NOT NULL
        REFERENCES researcher ON DELETE RESTRICT
);

CREATE TABLE dataset_version (
    dataset_id text NOT NULL REFERENCES dataset ON DELETE RESTRICT,
    version_no integer NOT NULL,
    registered_at timestamp without time zone NOT NULL,
    record_count integer NOT NULL,
    files_uri text NOT NULL,
    PRIMARY KEY (dataset_id, version_no),
    CONSTRAINT ck_dataset_version_no CHECK (version_no > 0),
    CONSTRAINT ck_dataset_record_count CHECK (record_count > 0),
    CONSTRAINT ck_dataset_version_minute CHECK (
        isfinite(registered_at) AND registered_at = date_trunc('minute', registered_at)
    )
);

CREATE TABLE test_method (
    method_id text PRIMARY KEY,
    title text NOT NULL,
    procedure_text text NOT NULL,
    tested_aspect text NOT NULL,
    input_dataset_id text,
    input_dataset_version_no integer,
    CONSTRAINT ck_method_aspect CHECK (tested_aspect IN ('software', 'physical')),
    CONSTRAINT fk_method_dataset_version
        FOREIGN KEY (input_dataset_id, input_dataset_version_no)
        REFERENCES dataset_version (dataset_id, version_no) MATCH FULL
        ON DELETE RESTRICT
);

CREATE TABLE metric (
    metric_id text PRIMARY KEY,
    name text NOT NULL,
    unit text NOT NULL,
    numeric_kind text NOT NULL,
    domain_min numeric,
    domain_max numeric,
    CONSTRAINT ck_metric_kind CHECK (numeric_kind IN ('integer', 'decimal')),
    CONSTRAINT ck_metric_domain_order CHECK (
        domain_min IS NULL OR domain_max IS NULL OR domain_min <= domain_max
    ),
    CONSTRAINT ck_metric_min_finite CHECK (
        domain_min IS NULL OR (domain_min > '-Infinity'::numeric
                              AND domain_min < 'Infinity'::numeric)
    ),
    CONSTRAINT ck_metric_max_finite CHECK (
        domain_max IS NULL OR (domain_max > '-Infinity'::numeric
                              AND domain_max < 'Infinity'::numeric)
    ),
    CONSTRAINT ck_metric_integer_domain_nonempty CHECK (
        numeric_kind <> 'integer' OR domain_min IS NULL OR domain_max IS NULL
        OR ceil(domain_min) <= floor(domain_max)
    )
);

CREATE TABLE method_metric (
    method_id text NOT NULL REFERENCES test_method ON DELETE RESTRICT,
    metric_id text NOT NULL REFERENCES metric ON DELETE RESTRICT,
    is_required boolean NOT NULL,
    accept_min numeric,
    accept_max numeric,
    PRIMARY KEY (method_id, metric_id),
    CONSTRAINT ck_method_metric_has_bound CHECK (
        accept_min IS NOT NULL OR accept_max IS NOT NULL
    ),
    CONSTRAINT ck_method_metric_bound_order CHECK (
        accept_min IS NULL OR accept_max IS NULL OR accept_min <= accept_max
    ),
    CONSTRAINT ck_method_metric_min_finite CHECK (
        accept_min IS NULL OR (accept_min > '-Infinity'::numeric
                              AND accept_min < 'Infinity'::numeric)
    ),
    CONSTRAINT ck_method_metric_max_finite CHECK (
        accept_max IS NULL OR (accept_max > '-Infinity'::numeric
                              AND accept_max < 'Infinity'::numeric)
    )
);

CREATE TABLE version_method (
    prototype_id text NOT NULL,
    version_no integer NOT NULL,
    method_id text NOT NULL REFERENCES test_method ON DELETE RESTRICT,
    PRIMARY KEY (prototype_id, version_no, method_id),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version ON DELETE RESTRICT
);

CREATE TABLE equipment (
    equipment_id text PRIMARY KEY,
    name text NOT NULL,
    equipment_type text NOT NULL,
    location_text text NOT NULL
);

CREATE TABLE test_run (
    run_id bigint PRIMARY KEY,
    prototype_id text NOT NULL,
    version_no integer NOT NULL,
    method_id text NOT NULL,
    executed_by text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    started_at timestamp without time zone NOT NULL,
    ended_at timestamp without time zone,
    status text NOT NULL DEFAULT 'running',
    notes text,
    CONSTRAINT fk_run_assigned_method
        FOREIGN KEY (prototype_id, version_no, method_id)
        REFERENCES version_method ON DELETE RESTRICT,
    CONSTRAINT uq_run_version UNIQUE (run_id, prototype_id, version_no),
    CONSTRAINT ck_run_status CHECK (status IN ('running', 'completed', 'cancelled')),
    CONSTRAINT ck_run_end_state CHECK (
        (status = 'running' AND ended_at IS NULL)
        OR (status IN ('completed', 'cancelled') AND ended_at IS NOT NULL)
    ),
    CONSTRAINT ck_run_time_order CHECK (ended_at IS NULL OR ended_at >= started_at),
    CONSTRAINT ck_run_start_minute CHECK (
        isfinite(started_at) AND started_at = date_trunc('minute', started_at)
    ),
    CONSTRAINT ck_run_end_minute CHECK (
        ended_at IS NULL OR (isfinite(ended_at) AND ended_at = date_trunc('minute', ended_at))
    )
);

CREATE TABLE run_equipment (
    run_id bigint NOT NULL REFERENCES test_run ON DELETE RESTRICT,
    equipment_id text NOT NULL REFERENCES equipment ON DELETE RESTRICT,
    PRIMARY KEY (run_id, equipment_id)
);

CREATE TABLE measurement (
    run_id bigint NOT NULL REFERENCES test_run ON DELETE RESTRICT,
    metric_id text NOT NULL REFERENCES metric ON DELETE RESTRICT,
    value numeric NOT NULL,
    PRIMARY KEY (run_id, metric_id),
    CONSTRAINT ck_measurement_finite CHECK (
        value > '-Infinity'::numeric AND value < 'Infinity'::numeric
    )
);

CREATE TABLE issue (
    issue_id text PRIMARY KEY,
    prototype_id text NOT NULL,
    version_no integer NOT NULL,
    title text NOT NULL,
    description text NOT NULL,
    reported_at timestamp without time zone NOT NULL,
    reported_by text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    related_run_id bigint,
    status text NOT NULL DEFAULT 'open',
    closed_at timestamp without time zone,
    closed_by text REFERENCES researcher ON DELETE RESTRICT,
    closing_note text,
    fixed_version_no integer,
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version ON DELETE RESTRICT,
    CONSTRAINT fk_issue_run_same_version
        FOREIGN KEY (related_run_id, prototype_id, version_no)
        REFERENCES test_run (run_id, prototype_id, version_no) ON DELETE RESTRICT,
    CONSTRAINT fk_issue_fix_same_prototype
        FOREIGN KEY (prototype_id, fixed_version_no)
        REFERENCES prototype_version (prototype_id, version_no) ON DELETE RESTRICT,
    CONSTRAINT ck_issue_status CHECK (status IN ('open', 'closed')),
    CONSTRAINT ck_issue_closing_fields CHECK (
        (status = 'open' AND closed_at IS NULL AND closed_by IS NULL
                         AND closing_note IS NULL)
        OR (status = 'closed' AND closed_at IS NOT NULL AND closed_by IS NOT NULL
                             AND closing_note IS NOT NULL)
    ),
    CONSTRAINT ck_issue_time_order CHECK (
        closed_at IS NULL OR closed_at >= reported_at
    ),
    CONSTRAINT ck_issue_fix_newer CHECK (
        fixed_version_no IS NULL OR fixed_version_no > version_no
    ),
    CONSTRAINT ck_issue_report_minute CHECK (
        isfinite(reported_at) AND reported_at = date_trunc('minute', reported_at)
    ),
    CONSTRAINT ck_issue_close_minute CHECK (
        closed_at IS NULL OR (isfinite(closed_at) AND closed_at = date_trunc('minute', closed_at))
    )
);

CREATE TABLE review (
    review_id text PRIMARY KEY,
    prototype_id text NOT NULL,
    version_no integer NOT NULL,
    reviewed_by text NOT NULL REFERENCES researcher ON DELETE RESTRICT,
    reviewed_at timestamp without time zone NOT NULL,
    decision text NOT NULL,
    explanation text NOT NULL,
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version ON DELETE RESTRICT,
    CONSTRAINT ck_review_decision CHECK (
        decision IN ('approved', 'needs_revision')
    ),
    CONSTRAINT ck_review_minute CHECK (
        isfinite(reviewed_at) AND reviewed_at = date_trunc('minute', reviewed_at)
    )
);

CREATE TABLE review_evidence (
    review_id text NOT NULL REFERENCES review ON DELETE RESTRICT,
    run_id bigint NOT NULL REFERENCES test_run ON DELETE RESTRICT,
    PRIMARY KEY (review_id, run_id)
);

-- Two supporting indexes for the main lookup paths. PK/UNIQUE indexes are
-- supplied automatically by PostgreSQL; these do not change the logical model.
CREATE INDEX ix_run_latest_completed ON test_run
    (prototype_id, version_no, method_id, ended_at DESC, run_id DESC)
    WHERE status = 'completed';
CREATE INDEX ix_issue_version ON issue (prototype_id, version_no);

COMMENT ON TABLE measurement IS
    'One measured numeric value per run and metric. A missing row is not zero.';
COMMENT ON TABLE review_evidence IS
    'Stored historical evidence; never infer it from the latest runs today.';
COMMENT ON COLUMN metric.domain_min IS
    'Inclusive domain bound; NULL means unbounded below, not missing measurement.';
COMMENT ON COLUMN method_metric.accept_min IS
    'Inclusive method-specific acceptance bound. Not an attribute of Metric.';
COMMIT;
