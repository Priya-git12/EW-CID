-- Read-only analytical views. These views do not assert disputed facts.

BEGIN;

CREATE OR REPLACE VIEW public.v_encounter_summary AS
WITH attacker_counts AS (
    SELECT encounter_id, COUNT(*) AS attacker_count
    FROM public.encounter_attackers
    GROUP BY encounter_id
),
defender_counts AS (
    SELECT encounter_id, COUNT(*) AS defender_count
    FROM public.encounter_defenders
    GROUP BY encounter_id
),
witness_counts AS (
    SELECT encounter_id, COUNT(*) AS witness_count
    FROM public.encounter_witnesses
    GROUP BY encounter_id
),
astra_counts AS (
    SELECT encounter_id, COUNT(*) AS astra_count
    FROM public.encounter_astras
    GROUP BY encounter_id
),
weapon_counts AS (
    SELECT encounter_id, COUNT(*) AS weapon_use_count
    FROM public.encounter_weapons
    GROUP BY encounter_id
)
SELECT
    e.encounter_id,
    e.day_number,
    e.combat_outcome,
    COALESCE(a.attacker_count, 0) AS attacker_count,
    COALESCE(d.defender_count, 0) AS defender_count,
    COALESCE(w.witness_count, 0) AS witness_count,
    COALESCE(ast.astra_count, 0) AS astra_count,
    COALESCE(weap.weapon_use_count, 0) AS weapon_use_count
FROM public.battlefield_encounter AS e
LEFT JOIN attacker_counts AS a ON a.encounter_id = e.encounter_id
LEFT JOIN defender_counts AS d ON d.encounter_id = e.encounter_id
LEFT JOIN witness_counts AS w ON w.encounter_id = e.encounter_id
LEFT JOIN astra_counts AS ast ON ast.encounter_id = e.encounter_id
LEFT JOIN weapon_counts AS weap ON weap.encounter_id = e.encounter_id;

CREATE OR REPLACE VIEW public.v_unit_troop_strength AS
SELECT
    unit_id,
    side,
    chariots_count,
    elephants_count,
    horses_count,
    infantry_count,
    CASE
        WHEN chariots_count IS NOT NULL
         AND elephants_count IS NOT NULL
         AND horses_count IS NOT NULL
         AND infantry_count IS NOT NULL
        THEN chariots_count::BIGINT
           + elephants_count::BIGINT
           + horses_count::BIGINT
           + infantry_count::BIGINT
        ELSE NULL
    END AS troop_strength
FROM public.akshohini_unit;

CREATE OR REPLACE VIEW public.v_vyuha_deployment_summary AS
SELECT
    v.vyuha_id,
    v.vyuha_name,
    d.day_number,
    d.side_deployed,
    COUNT(*) AS deployment_count,
    COUNT(*) FILTER (WHERE d.successfully_breached_flag IS TRUE) AS breached_count,
    SUM(d.casualties_inflicted) AS reported_casualties
FROM public.vyuha AS v
JOIN public.vyuha_deployment AS d ON d.vyuha_id = v.vyuha_id
GROUP BY v.vyuha_id, v.vyuha_name, d.day_number, d.side_deployed;

-- Counts distinct victims with a CONFIRMED attribution for each named killer.
-- This is an analytical result, not a stored total or a claim beyond recorded status.
CREATE OR REPLACE VIEW public.v_confirmed_victim_attribution_counts AS
SELECT
    w.warrior_id,
    w.full_name,
    COUNT(DISTINCT da.victim_id) FILTER (
        WHERE da.attribution_status = 'CONFIRMED'
    ) AS confirmed_victim_count
FROM public.warrior AS w
LEFT JOIN public.death_attributions AS da
    ON da.killer_id = w.warrior_id
GROUP BY w.warrior_id, w.full_name;

COMMIT;
