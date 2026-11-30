-- Read-only installation checks. Empty "missing" results mean the listed tables exist.

WITH expected_tables(table_name) AS (
    VALUES
        ('sources'),
        ('warrior'),
        ('warrior_aliases'),
        ('warrior_relationships'),
        ('battlefield_encounter'),
        ('encounter_attackers'),
        ('encounter_defenders'),
        ('encounter_witnesses'),
        ('divine_astra'),
        ('astra_counter_relationships'),
        ('encounter_astras'),
        ('astra_ownership_history'),
        ('weapon'),
        ('encounter_weapons'),
        ('death_attributions'),
        ('vyuha'),
        ('vyuha_deployment'),
        ('akshohini_unit'),
        ('fact_sources')
)
SELECT e.table_name AS missing_table
FROM expected_tables AS e
LEFT JOIN information_schema.tables AS t
    ON t.table_schema = 'public'
   AND t.table_name = e.table_name
   AND t.table_type = 'BASE TABLE'
WHERE t.table_name IS NULL
ORDER BY e.table_name;

-- List table constraints, including primary, foreign, unique and check constraints.
SELECT
    c.conrelid::REGCLASS AS table_name,
    c.conname AS constraint_name,
    CASE c.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'c' THEN 'CHECK'
        ELSE c.contype::TEXT
    END AS constraint_type,
    pg_get_constraintdef(c.oid) AS definition
FROM pg_constraint AS c
WHERE c.connamespace = 'public'::REGNAMESPACE
ORDER BY table_name, constraint_type, constraint_name;

-- List project views.
SELECT schemaname, viewname
FROM pg_views
WHERE schemaname = 'public'
  AND viewname IN (
      'v_encounter_summary',
      'v_unit_troop_strength',
      'v_vyuha_deployment_summary',
      'v_confirmed_victim_attribution_counts'
  )
ORDER BY viewname;

-- List project-created indexes.
SELECT schemaname, tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND indexname LIKE 'ix_%'
ORDER BY tablename, indexname;

-- This design intentionally defines no user triggers.
SELECT
    tg.tgname AS unexpected_user_trigger,
    format('%I.%I', ns.nspname, cls.relname) AS table_name
FROM pg_trigger AS tg
JOIN pg_class AS cls ON cls.oid = tg.tgrelid
JOIN pg_namespace AS ns ON ns.oid = cls.relnamespace
WHERE NOT tg.tgisinternal
  AND ns.nspname = 'public'
ORDER BY table_name, unexpected_user_trigger;
