-- Read-only examples demonstrating joins, nested queries, aggregates,
-- common table expressions, recursive CTEs and window functions.

-- 1. Join encounters to their attackers and defenders.
SELECT
    e.encounter_id,
    e.day_number,
    'attacker'::TEXT AS participant_role,
    w.warrior_id,
    w.full_name
FROM public.battlefield_encounter AS e
JOIN public.encounter_attackers AS p ON p.encounter_id = e.encounter_id
JOIN public.warrior AS w ON w.warrior_id = p.warrior_id
UNION ALL
SELECT
    e.encounter_id,
    e.day_number,
    'defender'::TEXT AS participant_role,
    w.warrior_id,
    w.full_name
FROM public.battlefield_encounter AS e
JOIN public.encounter_defenders AS p ON p.encounter_id = e.encounter_id
JOIN public.warrior AS w ON w.warrior_id = p.warrior_id
ORDER BY day_number NULLS LAST, encounter_id, participant_role, full_name;

-- 2. Nested query: attackers documented on the latest day for which a day is known.
SELECT DISTINCT w.warrior_id, w.full_name
FROM public.warrior AS w
JOIN public.encounter_attackers AS ea ON ea.warrior_id = w.warrior_id
JOIN public.battlefield_encounter AS e ON e.encounter_id = ea.encounter_id
WHERE e.day_number = (
    SELECT MAX(day_number)
    FROM public.battlefield_encounter
);

-- 3. Aggregate the number of encounters recorded for each known day.
SELECT day_number, COUNT(*) AS encounter_count
FROM public.battlefield_encounter
WHERE day_number IS NOT NULL
GROUP BY day_number
ORDER BY day_number;

-- 4. CTE: count each warrior's recorded attacker associations.
WITH attacker_totals AS (
    SELECT warrior_id, COUNT(*) AS recorded_attacker_count
    FROM public.encounter_attackers
    GROUP BY warrior_id
)
SELECT
    w.warrior_id,
    w.full_name,
    COALESCE(a.recorded_attacker_count, 0) AS recorded_attacker_count
FROM public.warrior AS w
LEFT JOIN attacker_totals AS a ON a.warrior_id = w.warrior_id
ORDER BY recorded_attacker_count DESC, w.full_name;

-- 5. Recursive CTE: walk each army-unit tree from its roots.
-- The path guard prevents an accidental hierarchy cycle from looping forever.
WITH RECURSIVE unit_tree AS (
    SELECT
        u.unit_id,
        u.parent_unit_id,
        u.unit_tier,
        0 AS depth,
        ARRAY[u.unit_id] AS path
    FROM public.akshohini_unit AS u
    WHERE u.parent_unit_id IS NULL

    UNION ALL

    SELECT
        child.unit_id,
        child.parent_unit_id,
        child.unit_tier,
        parent.depth + 1,
        parent.path || child.unit_id
    FROM public.akshohini_unit AS child
    JOIN unit_tree AS parent ON child.parent_unit_id = parent.unit_id
    WHERE NOT child.unit_id = ANY(parent.path)
)
SELECT unit_id, parent_unit_id, unit_tier, depth, path
FROM unit_tree
ORDER BY path;

-- 6. Window function: rank encounters by attacker count within each known day.
SELECT
    day_number,
    encounter_id,
    attacker_count,
    RANK() OVER (
        PARTITION BY day_number
        ORDER BY attacker_count DESC
    ) AS attacker_count_rank
FROM public.v_encounter_summary
WHERE day_number IS NOT NULL
ORDER BY day_number, attacker_count_rank, encounter_id;

-- 7. Source traceability lookup for a specific entity.
-- Replace the warrior ID with a known value after verified records are loaded.
SELECT
    s.source_name,
    s.edition,
    fs.reference_location,
    fs.version_notes,
    w.full_name
FROM public.fact_sources AS fs
JOIN public.sources AS s ON s.source_id = fs.source_id
JOIN public.warrior AS w ON w.warrior_id = fs.warrior_id
WHERE fs.warrior_id = 1
ORDER BY s.source_name, fs.reference_location;
