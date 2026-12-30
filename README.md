# Database_Course

Work for the **Database Design** course (course no. 40384) at the
**Sharif University of Technology**, Department of Computer Engineering,
first semester of 1405–06 (Fall 2026).

This repository serves two purposes, each on its own branch:

| Branch | Purpose |
| --- | --- |
| [`project`](../../tree/project) | The **group project**: specifications, design documents and implementation. |
| [`homeworks`](../../tree/homeworks) | A personal archive of the **homework submissions** (final PDFs and screenshots only). |

## The project

The course project is carried out in **4 phases** and is implemented on
**PostgreSQL** and **MongoDB**. The assignment comes from the Intelligent
Systems and Equipment R&D Center and starts with data requirements analysis
and semantic model design.

| Phase | Topic | Status |
| --- | --- | --- |
| I | Data requirements analysis and semantic model design | Done |
| II | Relational schema design | Done |
| III | SQL queries, views, function, procedure and trigger | Done |
| IV | See the project roadmap | Not started |

### Repository layout

```
project/
├── Phase 1/                     Phase I deliverables
│   ├── preprovided/             Phase I specification
│   ├── ER-EER-diagrams.pdf      ER/EER diagrams
│   ├── Phase1-Report.pdf        Short report
│   └── drawio/                  Editable diagrams (draw.io)
├── Phase 2/                     Phase II deliverables
│   ├── preprovided/             Phase II specification
│   ├── schema.sql               PostgreSQL schema (24 tables)
│   ├── relational-schema.pdf    Relational schema diagrams
│   ├── Phase2-Report.pdf        Short report
│   └── drawio/                  Editable diagrams (draw.io)
└── Phase 3/                     Phase III deliverables
    ├── preprovided/             Phase III specification, starter schema and sample data
    ├── queries.sql              Five PostgreSQL queries
    ├── objects.sql              Views, functions, procedure and trigger
    ├── tests.sql                Procedure and trigger tests
    └── report.pdf               Short report
```

New deliverables for each phase should be added under `project/`, for
example `project/Phase 1/`.

## Working with the repository

```bash
git clone https://github.com/MaximumAsp66915/Database_Course.git
cd Database_Course

# project work happens on the project branch
git switch project

# homework archive
git switch homeworks
```

## Conventions

- The project branch tracks **final deliverables** and course-provided materials.
  LaTeX sources and build files (`*.tex`, `*.aux`, `*.log`, …) are ignored.
- The `homeworks` branch is independent of `project` and shares no history with it.
- Releases are disabled for this repository.

## License

Copyright © 2026 Mohammad Sabzalian and project contributors.
**All rights reserved.** See [LICENSE](LICENSE) for details.
