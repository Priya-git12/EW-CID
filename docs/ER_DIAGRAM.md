# EW-CID Final ER Diagram Specification

**Status:** Textual reference transcribed from the project owner's supplied final ER specification. This document is the working authority for relational implementation; it is not a rendered Chen-notation image.

## 1. Modeling rules

- Use Chen notation for a visual diagram: rectangles for entities, diamonds for relationships, ovals for attributes, underlined primary keys, dashed ovals for derived attributes, role names for recursive relationships, and labeled cardinalities.
- Keep the five core entities separate from supporting and junction entities.
- Do not put repeating values (aliases, encounter participants, or weapon uses) into a single column.
- Use source-backed facts, preserve conflicting accounts, and represent unavailable information as `NULL` or an explicit unknown status.
- PostgreSQL owns structured identifiers. A MongoDB transcript ID is an external reference, not a PostgreSQL foreign key.
- No fabricated Mahabharata data is permitted.

## 2. Core entities

### `WARRIOR`

| Attribute | Key / rule |
|---|---|
| `Warrior_ID` | PK |
| `Full_Name` | Required |
| `Clan_Dynasty` | Nullable |
| `Faction_Side` | Nullable; documented affiliation |
| `Commander_Rank` | Nullable |
| `Bow_Name` | Nullable |
| `Charioteer_ID` | Nullable self-FK to `WARRIOR` |
| `Armor_Type` | Nullable |
| `Standard_Emblem` | Nullable |
| `Mortality_Status` | `ALIVE`, `DECEASED`, or `UNKNOWN` |
| `Death_Day_Number` | Nullable; war day 1–18 |
| `Boon_Protection` | Nullable |

`Alias` is stored in `WARRIOR_ALIASES`; guru/disciple is a typed `WARRIOR_RELATIONSHIPS` record; `Killer_ID` is not stored here. `Total_Kills_Registered` is derived from confirmed death attribution records and is not stored as a warrior column.

### `BATTLEFIELD_ENCOUNTER`

`Encounter_ID` (PK), `Day_Number` (nullable, 1–18 when known), `Strategic_Context`, `Combat_Outcome`, `Armor_Destroyed_Flag`, `Divine_Intervention_Flag`, `Intervening_Deity`, and `Transcript_Doc_ID` (external MongoDB reference). Attacker, defender, witness, astra, and weapon associations are not stored as repeated columns.

### `DIVINE_ASTRA`

`Astra_ID` (PK), `Astra_Name`, `Element_Type`, `Creator_Deity`, `Mantra_Required`, `Destructive_Scale_Level`, `Max_Usage_Limit`, `Restriction_Condition`, and `Active_Status`. Ownership is in `ASTRA_OWNERSHIP_HISTORY`. Counter relationships are many-to-many and use `ASTRA_COUNTER_RELATIONSHIPS`, not a single `Counter_Astra_ID` column.

### `VYUHA`

`Vyuha_ID` (PK), `Vyuha_Name`, and `Formation_Shape`. A nullable `Designed_By_ID` references `WARRIOR`. Deployment-specific properties are stored in `VYUHA_DEPLOYMENT`.

### `AKSHOHINI_UNIT`

`Unit_ID` (PK), `Side`, `Unit_Tier`, `Starting_Strength`, `Surviving_Strength`, `Chariots_Count`, `Elephants_Count`, `Horses_Count`, `Infantry_Count`, nullable self-FK `Parent_Unit_ID`, and nullable FK `Commander_ID` to `WARRIOR`.

`Troop_Strength` is derived as the sum of the four component counts when all are known; it is not stored. A parent unit may contain many child units.

## 3. Supporting entities

### `WARRIOR_ALIASES`

`Alias_ID` (PK), `Warrior_ID` (FK), `Alias_Name`. Relationship: `WARRIOR` 1:N aliases.

### `WARRIOR_RELATIONSHIPS`

`Relationship_ID` (PK), `Warrior_ID` (Subject FK), `Related_Warrior_ID` (Related Warrior FK), `Relationship_Type`. Example types: `GURU_DISCIPLE`, `ALLIANCE`, `RIVALRY`, `BROTHER`, `FAMILY`, `OTHER`. Both warrior IDs reference `WARRIOR`; a warrior may appear in either role many times.

### `VYUHA_DEPLOYMENT`

`Deployment_ID` (PK), `Vyuha_ID` (FK), `Day_Number`, `Side_Deployed`, `Breach_Difficulty_Rating`, `Casualties_Inflicted`, `Successfully_Breached_Flag`, nullable `Breached_By_ID` (FK to `WARRIOR`). `VYUHA` 1:N deployments; `WARRIOR` 1:N deployments through the breacher role.

### `ASTRA_OWNERSHIP_HISTORY`

`Ownership_ID` (PK), `Astra_ID` (FK), `Warrior_ID` (FK), `Start_Day`, `End_Day`. `DIVINE_ASTRA` 1:N ownership records and `WARRIOR` 1:N ownership records. `End_Day` may be unknown or ongoing; exclusive ownership intervals must not contradict source evidence. Do not duplicate a current-owner field.

### Encounter participation junctions

Each has the stated composite primary key and both columns are foreign keys:

- `ENCOUNTER_ATTACKERS(Encounter_ID, Warrior_ID)`
- `ENCOUNTER_DEFENDERS(Encounter_ID, Warrior_ID)`
- `ENCOUNTER_WITNESSES(Encounter_ID, Warrior_ID)`

Each is 1:N from its encounter and 1:N from its warrior; together, each models an encounter/warrior M:N relationship for its role.

### `ENCOUNTER_ASTRAS`

Composite PK `(Encounter_ID, Astra_ID)`; both are FKs. It records encounter/astra M:N usage.

### `DEATH_ATTRIBUTIONS`

`Attribution_ID` (PK), required `Victim_ID` (FK), nullable `Killer_ID` (FK), nullable `Encounter_ID` (FK), `Attribution_Details`, and `Attribution_Status`. Status distinguishes `CONFIRMED`, `DISPUTED`, `TRADITIONAL`, and `UNCERTAIN`. A victim, killer, or encounter may appear in multiple attribution records. Do not infer a single definitive killer from disputed or collective evidence.

### `SOURCES`

`Source_ID` (PK), `Source_Name`, `Edition`, `Source_Type`, `Reference_Details`. Store sufficient bibliographic detail to identify the exact source/edition; do not invent locators.

### `FACT_SOURCES`

`Fact_Source_ID` (PK), `Source_ID` (FK), `Reference_Location`, `Version_Notes`, and nullable entity-specific foreign keys. Exactly one entity target must be populated per row.

This implementation uses real nullable FKs and a check constraint rather than an unenforceable generic `(Entity_Type, Entity_ID)` reference. The entity-specific targets include the core entities and source-bearing supporting/junction records; composite junction targets use all columns of their referenced composite key.

### `WEAPON`

`Weapon_ID` (PK), `Weapon_Name`, `Weapon_Type`, `Description`. Ordinary weapons remain distinct from divine astras.

### `ENCOUNTER_WEAPONS`

Composite PK `(Encounter_ID, Weapon_ID, User_ID)`, with each column an FK to `BATTLEFIELD_ENCOUNTER`, `WEAPON`, and `WARRIOR` respectively. This ternary association records encounter-level weapon use by a warrior.

### `ASTRA_COUNTER_RELATIONSHIPS`

Composite PK `(Astra_ID, Counter_Astra_ID)`; both columns reference `DIVINE_ASTRA`. This models the recursive M:N counter relationship: one astra may counter many astras, and one astra may be countered by many astras.

## 4. Relationship and cardinality checklist

| Relationship | Cardinality |
|---|---|
| Warrior has aliases | 1:N |
| Warrior drives chariot for warrior | 1:N recursive |
| Warrior is Subject in warrior relationship | 1:N |
| Warrior is Related Warrior in warrior relationship | 1:N |
| Warrior commands army units | 1:N |
| Army unit is part of army unit | 1:N recursive |
| Warrior designs Vyuha | 1:N |
| Vyuha has deployments | 1:N |
| Warrior breaches deployment | 1:N |
| Astra has ownership records | 1:N |
| Warrior has ownership records | 1:N |
| Astra counters Astra | M:N recursive |
| Encounter has attackers / defenders / witnesses | 1:N to each junction |
| Warrior participates as attacker / defender / witness | 1:N to each junction |
| Encounter uses Astra | 1:N to junction |
| Astra appears in encounter | 1:N to junction |
| Warrior is victim / attributed killer | 1:N to death attributions |
| Encounter has death attributions | 1:N |
| Source supports source link | 1:N |
| Encounter uses weapon | 1:N to junction |
| Weapon appears in encounters | 1:N to junction |
| Warrior uses weapon in encounter | 1:N to junction |

## 5. Relational implementation notes

- There are 19 relational entities when the 18 listed entities plus `ASTRA_COUNTER_RELATIONSHIPS` are counted.
- Simple entity tables use surrogate primary keys; simple junction tables use composite primary keys.
- `FACT_SOURCES` has one nullable FK target group per supported entity. A check constraint enforces exactly one target group, while composite target groups must be all-null or all-populated.
- Controlled values include faction/side, mortality status, attribution status, and battle day. Define checks from this specification without inventing extra values.
- `Death_Day_Number` and `BATTLEFIELD_ENCOUNTER.Day_Number` can be cross-checked from source data, but do not add a trigger that chooses among disputed attributions.
- Ownership `End_Day` does not distinguish “ongoing” from “unknown”; do not claim a current owner unless a documented rule can determine one.
- Keep identifiers and SQL object names unquoted lowercase `snake_case` in PostgreSQL to avoid case-sensitive quoted identifiers.

