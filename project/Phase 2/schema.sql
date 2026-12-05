BEGIN;

CREATE SCHEMA rdise;
SET LOCAL search_path TO rdise, public;

CREATE TABLE researcher (
    researcher_id text PRIMARY KEY,
    first_name    text NOT NULL,
    last_name     text NOT NULL,
    email         text NOT NULL UNIQUE
);

CREATE TABLE researcher_phone (
    researcher_id text NOT NULL REFERENCES researcher(researcher_id) ON DELETE CASCADE,
    phone_number  text NOT NULL,
    PRIMARY KEY (researcher_id, phone_number)
);

CREATE TABLE team (
    team_id              text PRIMARY KEY,
    name                 text NOT NULL,
    activity_description text NOT NULL
);

CREATE TABLE team_membership (
    researcher_id text NOT NULL REFERENCES researcher(researcher_id) ON DELETE CASCADE,
    team_id       text NOT NULL REFERENCES team(team_id) ON DELETE CASCADE,
    role_name     text NOT NULL,
    started_on    date NOT NULL,
    PRIMARY KEY (researcher_id, team_id)
);

CREATE TABLE project (
    project_id         text PRIMARY KEY,
    title              text NOT NULL,
    objective          text NOT NULL,
    started_on         date NOT NULL,
    planned_end_on     date,
    scientific_lead_id text NOT NULL,
    team_id            text NOT NULL,
    FOREIGN KEY (scientific_lead_id, team_id)
        REFERENCES team_membership(researcher_id, team_id) ON DELETE RESTRICT,
    CHECK (planned_end_on IS NULL OR planned_end_on >= started_on)
);

CREATE TABLE prototype (
    prototype_id        text PRIMARY KEY,
    project_id          text NOT NULL REFERENCES project(project_id) ON DELETE RESTRICT,
    name                text NOT NULL,
    purpose_description text NOT NULL
);

CREATE TABLE software_prototype (
    prototype_id   text PRIMARY KEY REFERENCES prototype(prototype_id) ON DELETE CASCADE,
    repository_url text NOT NULL
);

CREATE TABLE physical_prototype (
    prototype_id     text PRIMARY KEY REFERENCES prototype(prototype_id) ON DELETE CASCADE,
    physical_unit_id text NOT NULL UNIQUE,
    unit_description text NOT NULL
);

CREATE TABLE prototype_version (
    prototype_id       text NOT NULL REFERENCES prototype(prototype_id) ON DELETE CASCADE,
    version_no         integer NOT NULL,
    registered_at      timestamp NOT NULL,
    change_description text NOT NULL,
    package_uri        text NOT NULL,
    registered_by      text NOT NULL REFERENCES researcher(researcher_id) ON DELETE RESTRICT,
    PRIMARY KEY (prototype_id, version_no),
    CHECK (version_no > 0)
);

CREATE TABLE software_version (
    prototype_id        text NOT NULL REFERENCES software_prototype(prototype_id) ON DELETE CASCADE,
    version_no          integer NOT NULL,
    primary_language    text NOT NULL,
    runtime_or_compiler text NOT NULL,
    operating_system    text NOT NULL,
    target_architecture text NOT NULL,
    PRIMARY KEY (prototype_id, version_no),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE CASCADE
);

CREATE TABLE physical_version (
    prototype_id           text NOT NULL REFERENCES physical_prototype(prototype_id) ON DELETE CASCADE,
    version_no             integer NOT NULL,
    hardware_configuration text NOT NULL,
    PRIMARY KEY (prototype_id, version_no),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE CASCADE
);

CREATE TABLE dataset (
    dataset_id                text PRIMARY KEY,
    name                      text NOT NULL,
    content_type              text NOT NULL,
    description               text NOT NULL,
    responsible_researcher_id text NOT NULL REFERENCES researcher(researcher_id) ON DELETE RESTRICT
);

CREATE TABLE dataset_version (
    dataset_id    text NOT NULL REFERENCES dataset(dataset_id) ON DELETE CASCADE,
    version_no    integer NOT NULL,
    registered_at timestamp NOT NULL,
    record_count  bigint NOT NULL,
    files_uri     text NOT NULL,
    PRIMARY KEY (dataset_id, version_no),
    CHECK (version_no > 0),
    CHECK (record_count > 0)
);

CREATE TABLE test_method (
    method_id                text PRIMARY KEY,
    title                    text NOT NULL,
    procedure_text           text NOT NULL,
    tested_aspect            text NOT NULL CHECK (tested_aspect IN ('software', 'physical')),
    input_dataset_id         text,
    input_dataset_version_no integer,
    CHECK ((input_dataset_id IS NULL) = (input_dataset_version_no IS NULL)),
    FOREIGN KEY (input_dataset_id, input_dataset_version_no)
        REFERENCES dataset_version(dataset_id, version_no) ON DELETE SET NULL
);

CREATE TABLE metric (
    metric_id    text PRIMARY KEY,
    name         text NOT NULL,
    unit         text NOT NULL,
    numeric_kind text NOT NULL CHECK (numeric_kind IN ('integer', 'decimal')),
    domain_min   numeric,
    domain_max   numeric,
    CHECK (domain_min IS NULL OR domain_max IS NULL OR domain_min <= domain_max),
    CHECK (numeric_kind <> 'integer' OR domain_min IS NULL OR domain_max IS NULL OR ceil(domain_min) <= floor(domain_max))
);

CREATE TABLE method_metric (
    method_id   text NOT NULL REFERENCES test_method(method_id) ON DELETE CASCADE,
    metric_id   text NOT NULL REFERENCES metric(metric_id) ON DELETE RESTRICT,
    is_required boolean NOT NULL,
    accept_min  numeric,
    accept_max  numeric,
    PRIMARY KEY (method_id, metric_id),
    CHECK (accept_min IS NULL OR accept_max IS NULL OR accept_min <= accept_max),
    CHECK (accept_min IS NOT NULL OR accept_max IS NOT NULL)
);

CREATE TABLE version_method (
    prototype_id text NOT NULL,
    version_no   integer NOT NULL,
    method_id    text NOT NULL REFERENCES test_method(method_id) ON DELETE RESTRICT,
    PRIMARY KEY (prototype_id, version_no, method_id),
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE CASCADE
);

CREATE TABLE equipment (
    equipment_id   text PRIMARY KEY,
    name           text NOT NULL,
    equipment_type text NOT NULL,
    location_text  text NOT NULL
);

CREATE TABLE test_run (
    run_id       bigint PRIMARY KEY,
    prototype_id text NOT NULL,
    version_no   integer NOT NULL,
    method_id    text NOT NULL,
    started_at   timestamp NOT NULL,
    ended_at     timestamp,
    status       text NOT NULL DEFAULT 'running' CHECK (status IN ('running', 'completed', 'cancelled')),
    notes        text,
    executed_by  text NOT NULL REFERENCES researcher(researcher_id) ON DELETE RESTRICT,
    UNIQUE (run_id, prototype_id, version_no),
    FOREIGN KEY (prototype_id, version_no, method_id)
        REFERENCES version_method(prototype_id, version_no, method_id) ON DELETE RESTRICT,
    CHECK (ended_at IS NULL OR ended_at >= started_at),
    CHECK ((status = 'running' AND ended_at IS NULL)
        OR (status IN ('completed', 'cancelled') AND ended_at IS NOT NULL))
);

CREATE TABLE run_equipment (
    run_id       bigint NOT NULL REFERENCES test_run(run_id) ON DELETE CASCADE,
    equipment_id text NOT NULL REFERENCES equipment(equipment_id) ON DELETE RESTRICT,
    PRIMARY KEY (run_id, equipment_id)
);

CREATE TABLE measurement (
    run_id    bigint NOT NULL REFERENCES test_run(run_id) ON DELETE CASCADE,
    metric_id text NOT NULL REFERENCES metric(metric_id) ON DELETE RESTRICT,
    value     numeric NOT NULL,
    PRIMARY KEY (run_id, metric_id)
);

CREATE TABLE issue (
    issue_id           text PRIMARY KEY,
    title              text NOT NULL,
    description        text NOT NULL,
    reported_at        timestamp NOT NULL,
    status             text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    closed_at          timestamp,
    closing_note       text,
    prototype_id       text NOT NULL,
    version_no         integer NOT NULL,
    fixed_prototype_id text,
    fixed_version_no   integer,
    reported_by        text NOT NULL REFERENCES researcher(researcher_id) ON DELETE RESTRICT,
    closed_by          text REFERENCES researcher(researcher_id) ON DELETE RESTRICT,
    related_run_id     bigint,
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE RESTRICT,
    FOREIGN KEY (prototype_id, fixed_version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE RESTRICT,
    FOREIGN KEY (related_run_id, prototype_id, version_no)
        REFERENCES test_run(run_id, prototype_id, version_no) ON DELETE RESTRICT,
    CHECK (fixed_prototype_id IS NULL OR
        (fixed_version_no IS NOT NULL AND fixed_prototype_id = prototype_id)),
    CHECK (fixed_version_no IS NULL OR fixed_version_no > version_no),
    CHECK ((status = 'open' AND closed_at IS NULL AND closed_by IS NULL AND closing_note IS NULL)
        OR (status = 'closed' AND closed_at IS NOT NULL AND closed_by IS NOT NULL AND closing_note IS NOT NULL)),
    CHECK (closed_at IS NULL OR closed_at >= reported_at)
);

CREATE TABLE review (
    review_id    text PRIMARY KEY,
    prototype_id text NOT NULL,
    version_no   integer NOT NULL,
    reviewed_at  timestamp NOT NULL,
    decision     text NOT NULL CHECK (decision IN ('approved', 'needs_revision')),
    explanation  text,
    reviewed_by  text NOT NULL REFERENCES researcher(researcher_id) ON DELETE RESTRICT,
    FOREIGN KEY (prototype_id, version_no)
        REFERENCES prototype_version(prototype_id, version_no) ON DELETE RESTRICT,
    CHECK (decision = 'approved' OR explanation IS NOT NULL)
);

CREATE TABLE review_evidence (
    review_id text NOT NULL REFERENCES review(review_id) ON DELETE CASCADE,
    run_id    bigint NOT NULL REFERENCES test_run(run_id) ON DELETE RESTRICT,
    PRIMARY KEY (review_id, run_id)
);

COMMIT;
