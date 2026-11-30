# EW-CID Architecture and Relational Schema

**Status:** Stage 2 PostgreSQL implementation applied and smoke-tested against PostgreSQL 19.0.  
**Scope:** Architecture overview and relational schema baseline. SQL files are in `database/`; this document records their alignment and remaining design caveats.

## 1. Design inputs and authority

The design follows `docs/ER_DIAGRAM.md`, which records the owner's supplied final ER specification, and `docs/PROJECT_MASTER.md`. The specification supplied for Stage 2 is authoritative for implementation. Its recursive M:N astra-counter relation and entity-specific FACT_SOURCES foreign keys supersede the earlier draft.

The final approved ER diagram remains authoritative. Before PostgreSQL implementation, compare this draft against a legible, final diagram and approve any discrepancy explicitly.

## 2. System architecture

EW-CID is planned as a source-aware polyglot application:

| Layer | Responsibility | Planned technology |
|---|---|---|
| User interface | Explore structured records, narratives, search results and relationship graphs | React, CSS, Cytoscape.js |
| API and application logic | Validate requests, coordinate data stores, prepare graph data and orchestrate the three innovations | Python, FastAPI |
| Structured data | Store normalized entities, relationships and source references | PostgreSQL |
| Narrative documents | Store source-specific narratives and textual variations | MongoDB |
| Local intelligent processing | Natural-language-to-SQL, embedding generation and graph analysis | Ollama, Sentence Transformers, pgvector, NetworkX |

PostgreSQL is the authority for structured identifiers. MongoDB document IDs referenced from PostgreSQL are external references, not PostgreSQL foreign keys. AI-generated answers and semantic-search results must retain source references; similarity is not evidence that a claim is true.

## 3. Relational schema conventions

- Table and column names below use lowercase `snake_case` in PostgreSQL; the uppercase table labels in the ER specification identify the corresponding entities.
- All surrogate identifiers use `BIGINT`. The implementation may use generated identity values, but identity syntax is intentionally left for the approved SQL stage.
- `TEXT` is used for names, descriptions and source-specific wording so that arbitrary length limits are not imposed before requirements are known.
- Numeric counts use `INTEGER`; day numbers and small ordered ratings use `SMALLINT`.
- Nullable means the value may be unknown, disputed or not applicable. A missing row or `NULL` must not be interpreted as proof that an event did not occur.
- No sample or epic facts are added by this design.
- SQL definitions have been written, but no PostgreSQL database objects have been created or tested in a live database in this workspace.

## 4. Relational schema and data dictionary

The dictionary lists every proposed column, type, key and nullability. `PK` means primary key; `FK` identifies the referenced table. Suggested checks are design requirements to validate during SQL implementation, not SQL already created.

### 4.1 `WARRIOR`

One row per warrior. Aliases and guru/disciple connections are represented in separate tables. A warrior's killer is not stored here because death attributions can be multiple or disputed.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `warrior_id` | BIGINT | No | PK |
| `full_name` | TEXT | No | Primary recorded name |
| `clan_dynasty` | TEXT | Yes | Clan or dynasty, if supported |
| `faction_side` | TEXT | Yes | Faction/side as represented by a source |
| `commander_rank` | TEXT | Yes | Rank or command description |
| `bow_name` | TEXT | Yes | Bow name retained from the existing master proposal |
| `charioteer_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id`; self-reference |
| `armor_type` | TEXT | Yes | Armor description |
| `standard_emblem` | TEXT | Yes | Standard/emblem description |
| `mortality_status` | TEXT | No | `ALIVE`, `DECEASED`, or `UNKNOWN` |
| `death_day_number` | SMALLINT | Yes | Known war day of death; 1–18 |
| `boon_protection` | TEXT | Yes | Source-supported description of boon/protection |

`spiritual_guru` is represented by `WARRIOR_RELATIONSHIPS`; aliases are in `WARRIOR_ALIASES`. `killer_id` and `total_kills_registered` are not stored here. The mortality status uses an explicit `UNKNOWN` value rather than treating a missing death record as survival. The confirmed-victim count is derived in a view from `DEATH_ATTRIBUTIONS`.

### 4.2 `WARRIOR_ALIASES`

One row per recorded alias association. The surrogate key allows the same alias text to be recorded for different warriors or source contexts.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `alias_id` | BIGINT | No | PK |
| `warrior_id` | BIGINT | No | FK → `WARRIOR.warrior_id` |
| `alias_name` | TEXT | No | Alias or alternate name |

Alias provenance is attached through `FACT_SOURCES`. The exact (`warrior_id`, `alias_name`) pair is unique; multiple sources for that alias are recorded in `FACT_SOURCES`.

### 4.3 `WARRIOR_RELATIONSHIPS`

Each row records a typed, role-based connection between two warriors. `warrior_id` is the **Subject** and `related_warrior_id` is the **Related Warrior**.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `relationship_id` | BIGINT | No | PK |
| `warrior_id` | BIGINT | No | FK → `WARRIOR.warrior_id`; Subject role |
| `related_warrior_id` | BIGINT | No | FK → `WARRIOR.warrior_id`; Related Warrior role |
| `relationship_type` | TEXT | No | Documented type, such as guru-disciple, alliance or rivalry |

Suggested check: subject and related warrior must differ. The two role-based FKs replace separate, ambiguous relationship diamonds. Relationship direction and whether inverse rows are required remain decisions for Section 8.

### 4.4 `BATTLEFIELD_ENCOUNTER`

One row per documented encounter. Participants, witnesses, astras and ordinary weapons are stored in their respective association tables.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK |
| `day_number` | SMALLINT | Yes | Battle day; suggested check 1–18 when known |
| `strategic_context` | TEXT | Yes | Context, if documented |
| `combat_outcome` | TEXT | Yes | Outcome without imposing an unapproved vocabulary |
| `armor_destroyed_flag` | BOOLEAN | Yes | Whether armor destruction is documented |
| `divine_intervention_flag` | BOOLEAN | Yes | Whether divine intervention is documented |
| `intervening_deity` | TEXT | Yes | Deity name/description, if specified |
| `transcript_doc_id` | TEXT | Yes | External MongoDB document identifier; not an SQL FK |

The nullable flags distinguish “not known” from `FALSE`. A MongoDB document must not be assumed to exist just because an encounter row exists.

### 4.5 `ENCOUNTER_ATTACKERS`

Associates attackers with encounters (many-to-many).

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK part; FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `warrior_id` | BIGINT | No | PK part; FK → `WARRIOR.warrior_id` |

Composite PK: (`encounter_id`, `warrior_id`).

### 4.6 `ENCOUNTER_DEFENDERS`

Associates defenders with encounters (many-to-many).

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK part; FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `warrior_id` | BIGINT | No | PK part; FK → `WARRIOR.warrior_id` |

Composite PK: (`encounter_id`, `warrior_id`).

### 4.7 `ENCOUNTER_WITNESSES`

Associates witnesses with encounters (many-to-many).

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK part; FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `warrior_id` | BIGINT | No | PK part; FK → `WARRIOR.warrior_id` |

Composite PK: (`encounter_id`, `warrior_id`).

### 4.8 `DIVINE_ASTRA`

One row per divine astra. Current ownership is intentionally not duplicated here; ownership is represented by `ASTRA_OWNERSHIP_HISTORY`.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `astra_id` | BIGINT | No | PK |
| `astra_name` | TEXT | No | Recorded name |
| `element_type` | TEXT | Yes | Element/type, if documented |
| `creator_deity` | TEXT | Yes | Creator attribution, if documented |
| `mantra_required` | BOOLEAN | Yes | Whether a mantra requirement is documented |
| `destructive_scale_level` | SMALLINT | Yes | Ordered scale only if the project approves a scale |
| `max_usage_limit` | INTEGER | Yes | Maximum uses, if documented |
| `restriction_condition` | TEXT | Yes | Restriction description |
| `active_status` | BOOLEAN | Yes | Status, if documented |

### 4.9 `ENCOUNTER_ASTRAS`

Associates astras with encounters (many-to-many).

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK part; FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `astra_id` | BIGINT | No | PK part; FK → `DIVINE_ASTRA.astra_id` |

Composite PK: (`encounter_id`, `astra_id`). The current design records that an astra is associated with an encounter, not which warrior used it; see Section 8.

### 4.10 `ASTRA_COUNTER_RELATIONSHIPS`

Models the recursive many-to-many counter relationship. It replaces the earlier single `counter_astra_id` column on `DIVINE_ASTRA`.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `astra_id` | BIGINT | No | PK part; FK → `DIVINE_ASTRA.astra_id`; countered astra |
| `counter_astra_id` | BIGINT | No | PK part; FK → `DIVINE_ASTRA.astra_id`; countering astra |

Composite PK: (`astra_id`, `counter_astra_id`). Suggested check: the two Astra IDs differ.

### 4.11 `ASTRA_OWNERSHIP_HISTORY`

One row per recorded ownership interval. Each row points to both the astra and the warrior, fixing the missing owner relationship. A repeated transfer back to the same warrior is a distinct history row.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `ownership_id` | BIGINT | No | PK |
| `astra_id` | BIGINT | No | FK → `DIVINE_ASTRA.astra_id` |
| `warrior_id` | BIGINT | No | FK → `WARRIOR.warrior_id`; owner during the recorded interval |
| `start_day` | SMALLINT | Yes | Start boundary when known |
| `end_day` | SMALLINT | Yes | End boundary when known; nullable boundary semantics need approval |

Suggested check: if both boundaries are known, `end_day` must not precede `start_day`. The project must decide whether these are limited to the war's 18 days. Do not infer a current owner merely from a null end day; the interval's meaning and temporal ordering must be known.

### 4.12 `WEAPON`

Catalog of ordinary weapons; this does not turn every weapon into an astra.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `weapon_id` | BIGINT | No | PK |
| `weapon_name` | TEXT | No | Recorded weapon name |
| `weapon_type` | TEXT | Yes | Type, such as bow, sword or mace |
| `description` | TEXT | Yes | Description, if documented |

### 4.13 `ENCOUNTER_WEAPONS`

Records ordinary weapon use by a warrior in an encounter. This is a three-way association, not merely an encounter/weapon pair.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `encounter_id` | BIGINT | No | PK part; FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `weapon_id` | BIGINT | No | PK part; FK → `WEAPON.weapon_id` |
| `user_id` | BIGINT | No | PK part; FK → `WARRIOR.warrior_id`; wielder |

Composite PK: (`encounter_id`, `weapon_id`, `user_id`). This permits one encounter to include multiple weapons and users. It records encounter-level association, not repeated individual strikes.

### 4.14 `DEATH_ATTRIBUTIONS`

One row per source-supported death attribution. Multiple rows can represent competing or collective attributions; an unknown killer is represented by `NULL`.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `attribution_id` | BIGINT | No | PK |
| `victim_id` | BIGINT | No | FK → `WARRIOR.warrior_id` |
| `killer_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id`; nullable for uncertain/unknown killer |
| `encounter_id` | BIGINT | Yes | FK → `BATTLEFIELD_ENCOUNTER.encounter_id`; nullable if the encounter is unknown |
| `attribution_details` | TEXT | Yes | Explanation of the attribution or disagreement |
| `attribution_status` | TEXT | No | `CONFIRMED`, `DISPUTED`, `TRADITIONAL`, or `UNCERTAIN` |

No single definitive killer is inferred from this table. Source/version distinctions belong in `FACT_SOURCES`.

### 4.15 `VYUHA`

One row per formation type/record. Repeated deployments are stored separately.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `vyuha_id` | BIGINT | No | PK |
| `vyuha_name` | TEXT | No | Recorded name |
| `formation_shape` | TEXT | Yes | Shape or arrangement description |
| `designed_by_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id`; designer, if documented |

### 4.16 `VYUHA_DEPLOYMENT`

Associative/event table recording a formation's deployment and its day/side-specific outcomes.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `deployment_id` | BIGINT | No | PK |
| `vyuha_id` | BIGINT | No | FK → `VYUHA.vyuha_id` |
| `day_number` | SMALLINT | Yes | Deployment day; suggested check 1–18 when known |
| `side_deployed` | TEXT | Yes | Deployed side, if known |
| `breach_difficulty_rating` | SMALLINT | Yes | Rating only if a scale is approved |
| `casualties_inflicted` | INTEGER | Yes | Reported count; suggested non-negative check |
| `successfully_breached_flag` | BOOLEAN | Yes | Whether a breach is documented |
| `breached_by_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id`; breacher, if documented |

The surrogate PK permits a deployment record when day or side is unknown. The ER specification permits a formation to have multiple deployments.

### 4.17 `AKSHOHINI_UNIT`

One row per unit or hierarchy node.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `unit_id` | BIGINT | No | PK |
| `commander_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id` |
| `side` | TEXT | Yes | Unit's side |
| `chariots_count` | INTEGER | Yes | Recorded chariot count; suggested non-negative check |
| `elephants_count` | INTEGER | Yes | Recorded elephant count; suggested non-negative check |
| `horses_count` | INTEGER | Yes | Recorded horse count; suggested non-negative check |
| `infantry_count` | INTEGER | Yes | Recorded infantry count; suggested non-negative check |
| `starting_strength` | INTEGER | Yes | Existing master-document field; definition needs confirmation |
| `surviving_strength` | INTEGER | Yes | Existing master-document field; definition needs confirmation |
| `parent_unit_id` | BIGINT | Yes | FK → `AKSHOHINI_UNIT.unit_id`; self-reference |
| `unit_tier` | TEXT | Yes | Unit hierarchy level |

`troop_strength` is a derived ER attribute equal to the sum of the four component counts; it is not stored as a column. Whether the component counts describe starting or surviving composition, and whether that makes either stored total redundant, remains unresolved.

### 4.18 `SOURCES`

One row per textual or other approved reference.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `source_id` | BIGINT | No | PK |
| `source_name` | TEXT | No | Source title/name |
| `edition` | TEXT | Yes | Edition/translation/version |
| `source_type` | TEXT | Yes | Type of source |
| `reference_details` | TEXT | Yes | Bibliographic/reference details |

### 4.19 `FACT_SOURCES`

One row links exactly one structured entity or relationship record to one source. The target uses real nullable foreign keys rather than a polymorphic `entity_type`/`entity_id` pair.

| Column | Type | Null? | Key / meaning |
|---|---|---:|---|
| `fact_source_id` | BIGINT | No | PK |
| `source_id` | BIGINT | No | FK → `SOURCES.source_id` |
| `reference_location` | TEXT | Yes | Parva/section/chapter/page or other locator |
| `version_notes` | TEXT | Yes | Version difference/context |
| `warrior_id` | BIGINT | Yes | FK → `WARRIOR.warrior_id` |
| `encounter_id` | BIGINT | Yes | FK → `BATTLEFIELD_ENCOUNTER.encounter_id` |
| `astra_id` | BIGINT | Yes | FK → `DIVINE_ASTRA.astra_id` |
| `vyuha_id` | BIGINT | Yes | FK → `VYUHA.vyuha_id` |
| `unit_id` | BIGINT | Yes | FK → `AKSHOHINI_UNIT.unit_id` |
| `warrior_alias_id` | BIGINT | Yes | FK → `WARRIOR_ALIASES.alias_id` |
| `warrior_relationship_id` | BIGINT | Yes | FK → `WARRIOR_RELATIONSHIPS.relationship_id` |
| `vyuha_deployment_id` | BIGINT | Yes | FK → `VYUHA_DEPLOYMENT.deployment_id` |
| `ownership_history_id` | BIGINT | Yes | FK → `ASTRA_OWNERSHIP_HISTORY.ownership_id` |
| `death_attribution_id` | BIGINT | Yes | FK → `DEATH_ATTRIBUTIONS.attribution_id` |
| `weapon_id` | BIGINT | Yes | FK → `WEAPON.weapon_id` |
| `encounter_attacker_encounter_id`, `encounter_attacker_warrior_id` | BIGINT | Yes | Composite FK → `ENCOUNTER_ATTACKERS(encounter_id, warrior_id)` |
| `encounter_defender_encounter_id`, `encounter_defender_warrior_id` | BIGINT | Yes | Composite FK → `ENCOUNTER_DEFENDERS(encounter_id, warrior_id)` |
| `encounter_witness_encounter_id`, `encounter_witness_warrior_id` | BIGINT | Yes | Composite FK → `ENCOUNTER_WITNESSES(encounter_id, warrior_id)` |
| `encounter_astra_encounter_id`, `encounter_astra_astra_id` | BIGINT | Yes | Composite FK → `ENCOUNTER_ASTRAS(encounter_id, astra_id)` |
| `encounter_weapon_encounter_id`, `encounter_weapon_weapon_id`, `encounter_weapon_user_id` | BIGINT | Yes | Composite FK → `ENCOUNTER_WEAPONS(encounter_id, weapon_id, user_id)` |
| `counter_astra_astra_id`, `counter_astra_counter_astra_id` | BIGINT | Yes | Composite FK → `ASTRA_COUNTER_RELATIONSHIPS(astra_id, counter_astra_id)` |

A `CHECK` requires exactly one entity target per source link. For a composite-key target, all of its FK columns must be populated together or all be `NULL`. This makes the target referentially enforceable without a generic polymorphic ID.

## 5. Primary-key and foreign-key relationship list

### 5.1 Primary keys

Surrogate PKs: `WARRIOR.warrior_id`, `WARRIOR_ALIASES.alias_id`, `WARRIOR_RELATIONSHIPS.relationship_id`, `BATTLEFIELD_ENCOUNTER.encounter_id`, `DIVINE_ASTRA.astra_id`, `ASTRA_OWNERSHIP_HISTORY.ownership_id`, `WEAPON.weapon_id`, `DEATH_ATTRIBUTIONS.attribution_id`, `VYUHA.vyuha_id`, `VYUHA_DEPLOYMENT.deployment_id`, `AKSHOHINI_UNIT.unit_id`, `SOURCES.source_id`, and `FACT_SOURCES.fact_source_id`.

Composite PKs: `ENCOUNTER_ATTACKERS(encounter_id, warrior_id)`, `ENCOUNTER_DEFENDERS(encounter_id, warrior_id)`, `ENCOUNTER_WITNESSES(encounter_id, warrior_id)`, `ENCOUNTER_ASTRAS(encounter_id, astra_id)`, `ENCOUNTER_WEAPONS(encounter_id, weapon_id, user_id)`, and `ASTRA_COUNTER_RELATIONSHIPS(astra_id, counter_astra_id)`.

### 5.2 Foreign keys and cardinalities

| FK relationship | Cardinality / role |
|---|---|
| `WARRIOR.charioteer_id` → `WARRIOR.warrior_id` | One warrior may be the charioteer of many warriors; each warrior has zero or one recorded charioteer |
| `WARRIOR_ALIASES.warrior_id` → `WARRIOR.warrior_id` | One warrior to many aliases |
| `WARRIOR_RELATIONSHIPS.warrior_id` → `WARRIOR.warrior_id` | Subject role; one warrior may be subject in many relationships |
| `WARRIOR_RELATIONSHIPS.related_warrior_id` → `WARRIOR.warrior_id` | Related Warrior role; one warrior may be related in many relationships |
| `ENCOUNTER_ATTACKERS.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Encounter to many attacker associations |
| `ENCOUNTER_ATTACKERS.warrior_id` → `WARRIOR.warrior_id` | Warrior to many attacker associations |
| `ENCOUNTER_DEFENDERS.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Encounter to many defender associations |
| `ENCOUNTER_DEFENDERS.warrior_id` → `WARRIOR.warrior_id` | Warrior to many defender associations |
| `ENCOUNTER_WITNESSES.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Encounter to many witness associations |
| `ENCOUNTER_WITNESSES.warrior_id` → `WARRIOR.warrior_id` | Warrior to many witness associations |
| `ENCOUNTER_ASTRAS.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Encounter to many astra associations |
| `ENCOUNTER_ASTRAS.astra_id` → `DIVINE_ASTRA.astra_id` | Astra to many encounter associations |
| `ASTRA_OWNERSHIP_HISTORY.astra_id` → `DIVINE_ASTRA.astra_id` | One astra to many historical ownership records |
| `ASTRA_OWNERSHIP_HISTORY.warrior_id` → `WARRIOR.warrior_id` | One warrior to many historical astra ownership records |
| `ASTRA_COUNTER_RELATIONSHIPS.astra_id` → `DIVINE_ASTRA.astra_id` | One astra may have many counter-relationship rows |
| `ASTRA_COUNTER_RELATIONSHIPS.counter_astra_id` → `DIVINE_ASTRA.astra_id` | One astra may counter many astras |
| `ENCOUNTER_WEAPONS.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Encounter to many weapon-use records |
| `ENCOUNTER_WEAPONS.weapon_id` → `WEAPON.weapon_id` | Weapon to many encounter-use records |
| `ENCOUNTER_WEAPONS.user_id` → `WARRIOR.warrior_id` | Warrior to many encounter weapon-use records |
| `DEATH_ATTRIBUTIONS.victim_id` → `WARRIOR.warrior_id` | Victim role; a warrior may have multiple attribution records |
| `DEATH_ATTRIBUTIONS.killer_id` → `WARRIOR.warrior_id` | Nullable killer role; a warrior may be named in multiple attributions |
| `DEATH_ATTRIBUTIONS.encounter_id` → `BATTLEFIELD_ENCOUNTER.encounter_id` | Nullable encounter role; one encounter may have many attribution records |
| `VYUHA.designed_by_id` → `WARRIOR.warrior_id` | One warrior may design many recorded vyuhas |
| `VYUHA_DEPLOYMENT.vyuha_id` → `VYUHA.vyuha_id` | One vyuha to many deployments |
| `VYUHA_DEPLOYMENT.breached_by_id` → `WARRIOR.warrior_id` | One warrior may breach many deployments |
| `AKSHOHINI_UNIT.commander_id` → `WARRIOR.warrior_id` | One warrior may command multiple units |
| `AKSHOHINI_UNIT.parent_unit_id` → `AKSHOHINI_UNIT.unit_id` | One unit may have many child units |
| `FACT_SOURCES.source_id` → `SOURCES.source_id` | One source to many source-link records |
| `FACT_SOURCES` entity-target columns → their target entities/junctions | Exactly one nullable FK target group is populated; composite targets reference their full PK |

`BATTLEFIELD_ENCOUNTER.transcript_doc_id` intentionally has no PostgreSQL FK because its target resides in MongoDB.

## 6. Recursive and many-to-many relationships

### Recursive relationships

- `WARRIOR.charioteer_id` references another `WARRIOR`.
- `WARRIOR_RELATIONSHIPS` connects two role-named `WARRIOR` FKs (Subject and Related Warrior).
- `ASTRA_COUNTER_RELATIONSHIPS` has two role-based FKs to `DIVINE_ASTRA` and models the recursive M:N counter relation.
- `AKSHOHINI_UNIT.parent_unit_id` references another `AKSHOHINI_UNIT`.
- `DEATH_ATTRIBUTIONS` has two role-named FKs to `WARRIOR` (Victim and optional Killer); it is not a recursive FK from that table to itself.

### Many-to-many relationships and associative tables

- Encounter ↔ warrior as attackers: `ENCOUNTER_ATTACKERS`.
- Encounter ↔ warrior as defenders: `ENCOUNTER_DEFENDERS`.
- Encounter ↔ warrior as witnesses: `ENCOUNTER_WITNESSES`.
- Encounter ↔ astra: `ENCOUNTER_ASTRAS`.
- Encounter ↔ ordinary weapon ↔ warrior user: `ENCOUNTER_WEAPONS` (ternary association).
- Warrior ↔ warrior, with role and relationship type: `WARRIOR_RELATIONSHIPS`.
- Astra ↔ counter-astra: `ASTRA_COUNTER_RELATIONSHIPS` (recursive M:N with a composite PK).
- Astra ↔ warrior ownership over time: `ASTRA_OWNERSHIP_HISTORY` (temporal association with its own surrogate key).
- Vyuha ↔ day/side deployment: `VYUHA_DEPLOYMENT` (deployment event with a surrogate key so unknown day/side values can remain `NULL`).
- Structured entity/junction ↔ source: `FACT_SOURCES` (one source link to exactly one FK-enforced target).

The encounter junction tables use composite keys to prevent duplicate associations. History, source-link and deployment tables use surrogate keys because intervals, references or deployment details can recur and some temporal/context values may be unknown.

## 7. Normalization report

This is a design-level review; it should be rechecked against the supplied final ER specification and actual constraints during PostgreSQL execution.

### First Normal Form (1NF)

- Each proposed column holds one value, not a list or repeating group.
- Aliases, encounter participants, witnesses, astras, weapons and source references are represented as separate rows in related tables rather than delimited lists.
- Narrative passages and source excerpts are individual text values; a narrative document itself remains in MongoDB.

### Second Normal Form (2NF)

- Tables with a single-column surrogate PK have no partial dependency on a portion of that key.
- In the composite-key encounter associations, the association is identified by the complete encounter/participant, encounter/astra, encounter/weapon/user, or astra/counter-astra key.
- In `ENCOUNTER_WEAPONS`, all three key parts identify the encounter-level weapon user association.
- `VYUHA_DEPLOYMENT` has a surrogate key; its attributes describe one deployment record. Any uniqueness rule for known vyuha/day/side combinations remains to be approved.

### Third Normal Form (3NF)

- Descriptive warrior, weapon, astra, source and vyuha attributes reside with their own entity keys.
- Alias values, guru/disciple connections, death attributions, ownership intervals and deployment-specific facts are not repeated as multivalued columns on parent entities.
- `current_owner_id` is omitted from `DIVINE_ASTRA`; ownership must not be independently stored both there and in history.
- `troop_strength` is a derived ER attribute and is not stored.
- Kill totals are derived in a view from attribution rows marked `CONFIRMED`; `death_day_number` and `mortality_status` are retained because the final ER specification explicitly includes them.
- `death_day_number` and `mortality_status` must remain source-traceable and are not automatically overwritten from potentially disputed attribution rows.
- `FACT_SOURCES` uses entity-specific foreign keys and an exactly-one-target check, avoiding the polymorphic-FK limitation.
- `starting_strength` and `surviving_strength` may be redundant depending on the meaning/time basis of the four component counts. Their definitions must be resolved before claiming the implemented unit table is fully normalized.
- `WARRIOR.bow_name` is retained from the existing proposal, but its relationship to the `WEAPON` catalog must be decided before implementation to avoid inconsistent duplicate weapon descriptions.

## 8. Unresolved design decisions requiring approval

1. **Astra ownership time model:** `End_Day` may mean ongoing or unknown. Define how current ownership is derived without treating an unknown end as current, and prevent contradictory overlaps where a source establishes exclusivity. Do not store `current_owner_id` independently.
2. **Astra user in encounters:** `ENCOUNTER_ASTRAS` links encounter and astra but does not identify a wielder. Confirm whether that role is intentionally out of scope.
3. **Relationship semantics:** Define whether symmetrical relationships use one canonical row or two directed rows. Avoid silently creating inverse rows.
4. **Encounter weapon rules:** Confirm whether `user_id` must also occur in `ENCOUNTER_ATTACKERS` or `ENCOUNTER_DEFENDERS`, and whether repeated use events need finer granularity than one encounter-level association.
5. **Akshohini measures:** Define whether component counts are starting or surviving counts and how `starting_strength`/`surviving_strength` relate to them. `troop_strength` is never stored.
6. **Domain vocabularies:** Confirm faction/side, combat outcome, relationship type, source type, unit tier and rating scales before adding further `CHECK` constraints.
7. **Death reporting:** `Attribution_Status` has the four values specified in `ER_DIAGRAM.md`. Confirm whether multiple confirmed killers for one victim should each contribute to the derived count.
8. **MongoDB identifier contract:** Select the stable representation of `transcript_doc_id` and specify how API/import code validates references across PostgreSQL and MongoDB.
9. **Warrior bow and weapon catalog:** Confirm whether `bow_name` is only a source-backed profile description or should reference a row in `WEAPON`.

## 9. Stage 2 implementation boundary

The PostgreSQL scripts under `database/schema/`, `database/views/`, `database/queries/`, `database/triggers/` and `database/seed_data/` follow `docs/ER_DIAGRAM.md` and do not insert sample facts. They were applied to `ewcid` on PostgreSQL 19.0. The integrity test completed and rolled back its synthetic rows; installation verification reported zero missing tables, all four views, and zero unexpected user triggers. Example queries ran successfully against the intentionally empty database. No trigger is needed because derived statistics are computed in views. Consult `database/README.md` for repeatable execution and verification commands.

The remaining decisions in Section 8 are not silently resolved by these scripts. In particular, there is no current-owner view, no stored kill total or trigger, and no fabricated data. A confirmed-victim count is derived in a view from attribution rows marked `CONFIRMED`. Confirm the temporal ownership rule and other open decisions before treating the baseline as final for deployment.
