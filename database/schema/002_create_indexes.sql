-- Supporting indexes for common joins, filters and source lookups.
-- Primary keys and UNIQUE constraints already create their own indexes.

BEGIN;

CREATE INDEX IF NOT EXISTS ix_warrior_charioteer_id
    ON public.warrior (charioteer_id);
CREATE INDEX IF NOT EXISTS ix_warrior_relationships_related_warrior_id
    ON public.warrior_relationships (related_warrior_id);
CREATE INDEX IF NOT EXISTS ix_warrior_relationships_type
    ON public.warrior_relationships (relationship_type);
CREATE INDEX IF NOT EXISTS ix_battlefield_encounter_day
    ON public.battlefield_encounter (day_number);
CREATE INDEX IF NOT EXISTS ix_encounter_attackers_warrior_id
    ON public.encounter_attackers (warrior_id);
CREATE INDEX IF NOT EXISTS ix_encounter_defenders_warrior_id
    ON public.encounter_defenders (warrior_id);
CREATE INDEX IF NOT EXISTS ix_encounter_witnesses_warrior_id
    ON public.encounter_witnesses (warrior_id);
CREATE INDEX IF NOT EXISTS ix_encounter_astras_astra_id
    ON public.encounter_astras (astra_id);
CREATE INDEX IF NOT EXISTS ix_astra_ownership_history_astra_start_day
    ON public.astra_ownership_history (astra_id, start_day DESC);
CREATE INDEX IF NOT EXISTS ix_astra_ownership_history_warrior_id
    ON public.astra_ownership_history (warrior_id);
CREATE INDEX IF NOT EXISTS ix_astra_counter_relationships_counter_astra_id
    ON public.astra_counter_relationships (counter_astra_id);
CREATE INDEX IF NOT EXISTS ix_weapon_name
    ON public.weapon (weapon_name);
CREATE INDEX IF NOT EXISTS ix_encounter_weapons_weapon_id
    ON public.encounter_weapons (weapon_id);
CREATE INDEX IF NOT EXISTS ix_encounter_weapons_user_id
    ON public.encounter_weapons (user_id);
CREATE INDEX IF NOT EXISTS ix_death_attributions_victim_id
    ON public.death_attributions (victim_id);
CREATE INDEX IF NOT EXISTS ix_death_attributions_killer_id
    ON public.death_attributions (killer_id);
CREATE INDEX IF NOT EXISTS ix_death_attributions_encounter_id
    ON public.death_attributions (encounter_id);
CREATE INDEX IF NOT EXISTS ix_vyuha_designed_by_id
    ON public.vyuha (designed_by_id);
CREATE INDEX IF NOT EXISTS ix_vyuha_deployment_vyuha_day_side
    ON public.vyuha_deployment (vyuha_id, day_number, side_deployed);
CREATE INDEX IF NOT EXISTS ix_vyuha_deployment_breached_by_id
    ON public.vyuha_deployment (breached_by_id);
CREATE INDEX IF NOT EXISTS ix_akshohini_unit_commander_id
    ON public.akshohini_unit (commander_id);
CREATE INDEX IF NOT EXISTS ix_akshohini_unit_parent_unit_id
    ON public.akshohini_unit (parent_unit_id);
CREATE INDEX IF NOT EXISTS ix_fact_sources_source_id
    ON public.fact_sources (source_id);

-- Partial indexes keep sparse entity-specific source references searchable.
CREATE INDEX IF NOT EXISTS ix_fact_sources_warrior_id
    ON public.fact_sources (warrior_id) WHERE warrior_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_id
    ON public.fact_sources (encounter_id) WHERE encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_astra_id
    ON public.fact_sources (astra_id) WHERE astra_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_vyuha_id
    ON public.fact_sources (vyuha_id) WHERE vyuha_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_unit_id
    ON public.fact_sources (unit_id) WHERE unit_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_warrior_alias_id
    ON public.fact_sources (warrior_alias_id) WHERE warrior_alias_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_warrior_relationship_id
    ON public.fact_sources (warrior_relationship_id) WHERE warrior_relationship_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_vyuha_deployment_id
    ON public.fact_sources (vyuha_deployment_id) WHERE vyuha_deployment_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_ownership_history_id
    ON public.fact_sources (ownership_history_id) WHERE ownership_history_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_death_attribution_id
    ON public.fact_sources (death_attribution_id) WHERE death_attribution_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_weapon_id
    ON public.fact_sources (weapon_id) WHERE weapon_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_attacker
    ON public.fact_sources (encounter_attacker_encounter_id, encounter_attacker_warrior_id)
    WHERE encounter_attacker_encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_defender
    ON public.fact_sources (encounter_defender_encounter_id, encounter_defender_warrior_id)
    WHERE encounter_defender_encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_witness
    ON public.fact_sources (encounter_witness_encounter_id, encounter_witness_warrior_id)
    WHERE encounter_witness_encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_astra
    ON public.fact_sources (encounter_astra_encounter_id, encounter_astra_astra_id)
    WHERE encounter_astra_encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_encounter_weapon
    ON public.fact_sources (
        encounter_weapon_encounter_id,
        encounter_weapon_weapon_id,
        encounter_weapon_user_id
    )
    WHERE encounter_weapon_encounter_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS ix_fact_sources_counter_astra
    ON public.fact_sources (counter_astra_astra_id, counter_astra_counter_astra_id)
    WHERE counter_astra_astra_id IS NOT NULL;

COMMIT;
