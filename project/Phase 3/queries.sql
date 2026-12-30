-- RDISE Phase III: retrieval and analysis queries Q01-Q05.
SET search_path TO rdise, public;

-- Q01: every project with its team and scientific lead.
SELECT p.project_id,
       p.title AS project_title,
       t.team_id,
       t.name AS team_name,
       r.researcher_id AS scientific_lead_id,
       r.first_name,
       r.last_name
FROM project p
JOIN team t ON t.team_id = p.team_id
JOIN researcher r ON r.researcher_id = p.scientific_lead_id
ORDER BY p.project_id;

-- Q02: run counts per prototype version (versions without runs give zeros).
SELECT pv.prototype_id,
       pv.version_no,
       COUNT(tr.run_id) AS total_runs,
       (SELECT COUNT(*)
        FROM test_run t
        WHERE t.prototype_id = pv.prototype_id
          AND t.version_no = pv.version_no
          AND t.status = 'completed') AS completed_runs,
       (SELECT COUNT(*)
        FROM test_run t
        WHERE t.prototype_id = pv.prototype_id
          AND t.version_no = pv.version_no
          AND t.status = 'running') AS running_runs,
       (SELECT COUNT(*)
        FROM test_run t
        WHERE t.prototype_id = pv.prototype_id
          AND t.version_no = pv.version_no
          AND t.status = 'cancelled') AS cancelled_runs
FROM prototype_version pv
LEFT JOIN test_run tr
       ON tr.prototype_id = pv.prototype_id AND tr.version_no = pv.version_no
GROUP BY pv.prototype_id, pv.version_no
ORDER BY pv.prototype_id, pv.version_no;

-- Q03: required metrics with no measurement in running/cancelled runs
SELECT tr.run_id,
       tr.prototype_id,
       tr.version_no,
       tr.method_id,
       mm.metric_id,
       m.name AS metric_name
FROM test_run tr
JOIN method_metric mm ON mm.method_id = tr.method_id AND mm.is_required
JOIN metric m ON m.metric_id = mm.metric_id
WHERE tr.status IN ('running', 'cancelled')
  AND NOT EXISTS (SELECT 1
                  FROM measurement me
                  WHERE me.run_id = tr.run_id
                    AND me.metric_id = mm.metric_id)
ORDER BY tr.run_id, mm.metric_id;

-- Q04: per (method, required metric) over completed runs; keep groups with
-- at least two values outside the acceptance bounds (bounds are inclusive,
-- a NULL bound means no limit on that side).
SELECT mm.method_id,
       mm.metric_id,
       COUNT(*) AS completed_run_count,
       COUNT(*) FILTER (WHERE me.value < mm.accept_min
                           OR me.value > mm.accept_max) AS out_of_bounds_count,
       AVG(me.value) AS average_value,
       mm.accept_min,
       mm.accept_max
FROM method_metric mm
JOIN test_run tr ON tr.method_id = mm.method_id AND tr.status = 'completed'
JOIN measurement me ON me.run_id = tr.run_id AND me.metric_id = mm.metric_id
WHERE mm.is_required
GROUP BY mm.method_id, mm.metric_id, mm.accept_min, mm.accept_max
HAVING COUNT(*) FILTER (WHERE me.value < mm.accept_min
                           OR me.value > mm.accept_max) >= 2
ORDER BY mm.method_id, mm.metric_id;

-- Q05: processing time (M02) of consecutive completed runs of the same
-- prototype, version and method; previous run found with a subquery, ties on
-- ended_at broken by the smaller run_id first.
SELECT cur.prototype_id,
       cur.version_no,
       cur.method_id,
       cur.run_id,
       cur.ended_at,
       cm.value AS current_value,
       prev.run_id AS previous_run_id,
       pm.value AS previous_value,
       cm.value - pm.value AS value_change
FROM test_run cur
JOIN measurement cm
       ON cm.run_id = cur.run_id AND cm.metric_id = 'M02'
LEFT JOIN test_run prev
       ON prev.run_id = (
           SELECT p.run_id
           FROM test_run p
           JOIN measurement m
                  ON m.run_id = p.run_id AND m.metric_id = 'M02'
           WHERE p.status = 'completed'
             AND p.prototype_id = cur.prototype_id
             AND p.version_no = cur.version_no
             AND p.method_id = cur.method_id
             AND (p.ended_at < cur.ended_at
                  OR (p.ended_at = cur.ended_at AND p.run_id < cur.run_id))
           ORDER BY p.ended_at DESC, p.run_id DESC
           LIMIT 1
       )
LEFT JOIN measurement pm
       ON pm.run_id = prev.run_id AND pm.metric_id = 'M02'
WHERE cur.status = 'completed'
ORDER BY cur.prototype_id, cur.version_no, cur.method_id,
         cur.ended_at, cur.run_id;
