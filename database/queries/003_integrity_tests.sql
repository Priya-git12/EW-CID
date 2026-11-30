-- Synthetic integrity tests. All inserted test rows are rolled back.
-- These are not Mahabharata records and must not be used as seed data.

BEGIN;

DO $ewcid_test$
DECLARE
    test_source_id BIGINT;
    driver_id BIGINT;
    warrior_id_value BIGINT;
    encounter_id_value BIGINT;
    astra_id_value BIGINT;
    counter_astra_id_value BIGINT;
    unit_id_value BIGINT;
    child_unit_id_value BIGINT;
    weapon_id_value BIGINT;
    alias_id_value BIGINT;
BEGIN
    INSERT INTO public.sources (source_name, source_type)
    VALUES ('__EW_CID_TEST_ONLY__', 'TEST')
    RETURNING source_id INTO test_source_id;

    INSERT INTO public.warrior (full_name, mortality_status)
    VALUES ('__EW_CID_TEST_DRIVER__', 'UNKNOWN')
    RETURNING warrior_id INTO driver_id;

    INSERT INTO public.warrior (full_name, mortality_status, charioteer_id)
    VALUES ('__EW_CID_TEST_WARRIOR__', 'UNKNOWN', driver_id)
    RETURNING warrior_id INTO warrior_id_value;

    INSERT INTO public.battlefield_encounter (day_number)
    VALUES (1)
    RETURNING encounter_id INTO encounter_id_value;

    INSERT INTO public.encounter_attackers (encounter_id, warrior_id)
    VALUES (encounter_id_value, warrior_id_value);

    INSERT INTO public.divine_astra (astra_name)
    VALUES ('__EW_CID_TEST_ASTRA__')
    RETURNING astra_id INTO astra_id_value;

    INSERT INTO public.divine_astra (astra_name)
    VALUES ('__EW_CID_TEST_COUNTER_ASTRA__')
    RETURNING astra_id INTO counter_astra_id_value;

    INSERT INTO public.astra_counter_relationships (astra_id, counter_astra_id)
    VALUES (astra_id_value, counter_astra_id_value);

    INSERT INTO public.akshohini_unit (side)
    VALUES ('__EW_CID_TEST_SIDE__')
    RETURNING unit_id INTO unit_id_value;

    INSERT INTO public.akshohini_unit (side, parent_unit_id)
    VALUES ('__EW_CID_TEST_SIDE__', unit_id_value)
    RETURNING unit_id INTO child_unit_id_value;

    INSERT INTO public.weapon (weapon_name, weapon_type)
    VALUES ('__EW_CID_TEST_WEAPON__', 'TEST')
    RETURNING weapon_id INTO weapon_id_value;

    INSERT INTO public.encounter_weapons (encounter_id, weapon_id, user_id)
    VALUES (encounter_id_value, weapon_id_value, warrior_id_value);

    INSERT INTO public.death_attributions (
        victim_id, killer_id, encounter_id, attribution_status
    )
    VALUES (warrior_id_value, driver_id, encounter_id_value, 'CONFIRMED');

    INSERT INTO public.warrior_aliases (warrior_id, alias_name)
    VALUES (warrior_id_value, '__EW_CID_TEST_ALIAS__')
    RETURNING alias_id INTO alias_id_value;

    INSERT INTO public.fact_sources (source_id, warrior_id)
    VALUES (test_source_id, warrior_id_value);

    INSERT INTO public.fact_sources (
        source_id,
        encounter_attacker_encounter_id,
        encounter_attacker_warrior_id
    )
    VALUES (test_source_id, encounter_id_value, warrior_id_value);

    IF NOT EXISTS (
        SELECT 1
        FROM public.v_confirmed_victim_attribution_counts
        WHERE warrior_id = driver_id
          AND confirmed_victim_count >= 1
    ) THEN
        RAISE EXCEPTION 'Confirmed-victim view test failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.v_unit_troop_strength
        WHERE unit_id = child_unit_id_value
          AND troop_strength IS NULL
    ) THEN
        RAISE EXCEPTION 'Unknown troop-strength handling test failed';
    END IF;

    BEGIN
        INSERT INTO public.battlefield_encounter (day_number) VALUES (19);
        RAISE EXCEPTION 'Expected a CHECK violation for invalid encounter day';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO public.warrior (full_name, mortality_status)
        VALUES ('__EW_CID_TEST_BAD_STATUS__', 'MAYBE');
        RAISE EXCEPTION 'Expected a CHECK violation for invalid mortality status';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO public.warrior_aliases (warrior_id, alias_name)
        VALUES (warrior_id_value, '__EW_CID_TEST_ALIAS__');
        RAISE EXCEPTION 'Expected a UNIQUE violation for a duplicate warrior alias';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO public.encounter_attackers (encounter_id, warrior_id)
        VALUES (-999999, warrior_id_value);
        RAISE EXCEPTION 'Expected a FOREIGN KEY violation for an unknown encounter';
    EXCEPTION WHEN foreign_key_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO public.fact_sources (source_id)
        VALUES (test_source_id);
        RAISE EXCEPTION 'Expected a CHECK violation when FACT_SOURCES has no target';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;

    BEGIN
        INSERT INTO public.fact_sources (source_id, warrior_id, encounter_id)
        VALUES (test_source_id, warrior_id_value, encounter_id_value);
        RAISE EXCEPTION 'Expected a CHECK violation when FACT_SOURCES has two targets';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
END;
$ewcid_test$;

ROLLBACK;
