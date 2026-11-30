# EW-CID – Project Master Document

## Epic Warfare & Character Intelligence Database – Polyglot Edition

---

## 1. Project Information

**Project Title:** Epic Warfare & Character Intelligence Database (EW-CID) – Polyglot Edition

**Domain:** Database Management Systems, Database Integration and Artificial Intelligence

**Course:** Database Management Systems (CD252IA)

**Institution:** RV College of Engineering, Bengaluru

**Team Members:**
- Samanvitha L
- Priyanka M Mundargi

**Project Status:** Stage 2 – PostgreSQL Implementation

---

## 2. Project Overview

EW-CID is a source-aware polyglot database system designed to digitally organize, analyze and explore the military ecosystem of the Mahabharata war.

The system models warriors, military units, divine astras, daily battle formations (Vyuhas), and documented battlefield encounters across the 18 days of the Kurukshetra war.

The project combines relational database management, document-oriented storage and artificial intelligence to create an interconnected knowledge system.

It integrates:

- **PostgreSQL:** Structured relational data and complex database operations.
- **MongoDB:** Flexible narrative information, transcripts and textual variations.
- **Python and FastAPI:** Backend development and database integration.
- **React:** Interactive frontend and data visualization.
- **AI technologies:** Natural-language database querying and semantic information retrieval.

The primary objective is to transform information scattered across different textual sources into an organized, searchable and interconnected database while maintaining historical and textual accuracy.

---

## 3. Problem Statement

Information about the Mahabharata war is distributed across different editions, translations and secondary references.

This creates several challenges:

- Information about warriors, weapons and battles is difficult to retrieve systematically.
- Warrior identities and aliases may be represented differently across sources.
- Relationships between warriors, weapons and battlefield encounters are difficult to track.
- Structured battle information and detailed narrative descriptions are stored separately.
- Different textual versions may contain conflicting accounts.
- Conventional keyword-based searching makes it difficult to retrieve information based on meaning and context.

EW-CID addresses these challenges through a source-aware polyglot database that integrates structured information with detailed narrative records and intelligent search capabilities.

---

## 4. Project Objectives

1. Design and implement a normalized relational database representing the Mahabharata military ecosystem.
2. Model relationships between warriors, weapons, battlefield encounters, military formations and army units.
3. Implement advanced DBMS concepts such as constraints, joins, views, triggers, indexes and transactions.
4. Integrate PostgreSQL and MongoDB for structured and unstructured information management.
5. Maintain source references and distinguish verified information from conflicting or unverified records.
6. Develop an interactive application for exploring the database.
7. Implement AI-powered natural-language querying of the relational database.
8. Implement semantic search over battlefield narratives.
9. Develop an interactive warrior relationship network for visualizing connections between characters.

---

## 5. Technology Stack

| Component | Technology |
|---|---|
| Relational Database | PostgreSQL |
| Document Database | MongoDB |
| Backend Language | Python |
| Backend Framework | FastAPI |
| Frontend | React |
| Frontend Styling | CSS |
| PostgreSQL Connectivity | psycopg / SQLAlchemy |
| MongoDB Connectivity | PyMongo |
| Local LLM | Ollama |
| SQL Validation | SQLGlot and read-only database permissions |
| Embedding Generation | Sentence Transformers |
| Vector Database Extension | pgvector |
| Graph Analysis | NetworkX |
| Graph Visualization | Cytoscape.js |
| Version Control | Git and GitHub |
| Development Environment | Visual Studio Code |

The project will prioritize free and locally executable technologies wherever practical to avoid dependence on paid APIs.

---

## 6. Proposed System Architecture

The application follows a layered architecture.

### 6.1 Frontend Layer

A React-based interactive interface that allows users to:

- Explore warriors and their attributes.
- View battlefield encounters.
- Browse divine astras and their associated information.
- Explore military formations.
- Examine army hierarchies.
- Ask questions using natural language.
- Search narrative information using semantic similarity.
- Visualize relationships between warriors.

### 6.2 Backend Layer

Python with FastAPI will handle:

- API requests and responses.
- PostgreSQL database operations.
- MongoDB document retrieval.
- Cross-database integration.
- Data validation.
- AI feature orchestration.
- Graph data preparation.

### 6.3 Database Layer

**PostgreSQL – Relational Database**

Responsible for storing:

- Warrior information.
- Battlefield encounters.
- Divine astras inventory.
- Military Vyuhas.
- Akshohini army units.
- Source metadata.
- Relationships and structured records.
- Semantic embeddings.

**MongoDB – Document Database**

Responsible for storing:

- Detailed battlefield narratives.
- Astra lore and descriptions.
- Sanskrit mantras.
- Source-specific textual variations.
- Encounter transcripts.

### 6.4 Intelligent Processing Layer

Responsible for the three innovative features:

1. AI-powered Natural Language to SQL.
2. Semantic Search using pgvector.
3. Interactive Warrior Relationship Network.

---

## 7. Core Relational Database Entities

The five core entities remain WARRIOR, BATTLEFIELD_ENCOUNTER, DIVINE_ASTRA, VYUHA and AKSHOHINI_UNIT. Their proposed normalized relational design, including column types, nullability, keys and normalization review, is documented in [ARCHITECTURE.md](./ARCHITECTURE.md).

The design separates repeating or time-dependent information into supporting tables. In particular:

- Warrior aliases and warrior-to-warrior relationships are represented separately.
- Encounter attackers, defenders, witnesses and astras are represented by junction tables; ordinary weapons use WEAPON and ENCOUNTER_WEAPONS.
- Astra ownership is represented by ASTRA_OWNERSHIP_HISTORY with both Astra_ID and Warrior_ID. DIVINE_ASTRA does not also store Current_Owner_ID.
- Recursive many-to-many Astra counter relationships are represented by ASTRA_COUNTER_RELATIONSHIPS, not a single counter-astra column.
- Death records are represented by DEATH_ATTRIBUTIONS, which permits a nullable Killer_ID and multiple source-specific or disputed attributions.
- Vyuha deployment details are represented separately from the VYUHA description.
- AKSHOHINI_UNIT.Troop_Strength is a derived ER attribute (Chariots + Elephants + Horses + Infantry), not a stored PostgreSQL column.

The owner's supplied final ER specification is recorded in [ER_DIAGRAM.md](./ER_DIAGRAM.md) and is the Stage 2 implementation authority. The corresponding 19-table schema, indexes, views and integrity checks have been applied and smoke-tested against PostgreSQL 19.0.

---

## 8. Supporting Database Structures

Supporting tables are WARRIOR_ALIASES, WARRIOR_RELATIONSHIPS, VYUHA_DEPLOYMENT, ASTRA_OWNERSHIP_HISTORY, ASTRA_COUNTER_RELATIONSHIPS, ENCOUNTER_ATTACKERS, ENCOUNTER_DEFENDERS, ENCOUNTER_WITNESSES, ENCOUNTER_ASTRAS, DEATH_ATTRIBUTIONS, SOURCES, FACT_SOURCES, WEAPON and ENCOUNTER_WEAPONS.

FACT_SOURCES uses Fact_Source_ID as its primary key and nullable entity-specific foreign keys. A CHECK constraint requires exactly one entity target, avoiding an unenforceable polymorphic Entity_Type/Entity_ID reference. Composite junction targets are linked through all columns of their composite keys.

The complete data dictionary, PK/FK list, relationship cardinalities, normalization report and unresolved design decisions are in [ARCHITECTURE.md](./ARCHITECTURE.md). The final ER diagram remains authoritative; the project folder did not contain a diagram file during this review, and the separately supplied image was not legible enough to verify all labels.

---

## 9. MongoDB Collections

MongoDB will store flexible and detailed narrative information that does not naturally fit into fixed relational structures.

### 9.1 Astra_Lore_and_Mantras_Collection

Stores:

- Astra identifiers.
- Astra names.
- Sanskrit mantras.
- Devanagari text.
- IAST transliteration.
- Origin stories.
- Invocation descriptions.
- Usage conditions.
- Restriction conditions.
- Source references.
- Textual variations.

### 9.2 Battlefield_Encounter_Transcripts_Collection

Stores:

- Encounter identifiers.
- Battle day.
- Participants.
- Detailed narrative descriptions.
- Combat events.
- Witness accounts.
- Source edition and location.
- Alternative textual versions.

### Database Integration Strategy

PostgreSQL will remain the primary authority for structured entity identifiers.

MongoDB documents will reference the corresponding PostgreSQL identifiers through stable shared IDs.

FastAPI will coordinate requests between both databases.

For example, when a user opens a battlefield encounter, the application can retrieve:

1. Structured encounter details from PostgreSQL.
2. Detailed narrative transcripts from MongoDB.
3. Supporting textual references from the source records.

---

## 10. Source and Data Accuracy Policy

The project will follow a source-aware approach to preserve textual accuracy.

### Primary Reference

**BORI Critical Edition of the Mahabharata**

This will serve as the primary reference wherever relevant material is available.

### Supplementary Reference

**K. M. Ganguli translation of the Mahabharata**

This will be used as a supplementary reference for interpretation and cross-verification.

Other reputable translations and secondary references may be consulted when necessary, but their use must be explicitly documented.

### Data Management Rules

1. Important factual records must have traceable source references.
2. Relevant Parva, section, chapter or page information should be recorded wherever available.
3. Information from different textual versions must not be silently merged.
4. Conflicting accounts must be stored as separate source-specific variations.
5. Unknown information must remain NULL or be explicitly marked as unknown.
6. Unverified information must not be presented as established fact.
7. AI-generated responses must preserve relevant source references.
8. No fictional or fabricated battle events, weapon ownership details or death records will be introduced to increase dataset size.

Data verification and source traceability will take priority over the number of records.

---

## 11. Advanced DBMS Implementation

The project will demonstrate the following database concepts.

### Database Design

- Entity Relationship Modeling.
- Relational Schema Design.
- Primary Keys.
- Foreign Keys.
- Self-referencing Foreign Keys.
- One-to-One Relationships.
- One-to-Many Relationships.
- Many-to-Many Relationships.

### Constraints

- PRIMARY KEY.
- FOREIGN KEY.
- UNIQUE.
- NOT NULL.
- CHECK.
- DEFAULT.

### Normalization

The database will be analyzed and normalized up to Third Normal Form (3NF).

### SQL Operations

- Basic SELECT queries.
- INSERT, UPDATE and DELETE.
- INNER JOIN.
- LEFT JOIN.
- Multiple-table JOINs.
- Aggregate functions.
- GROUP BY and HAVING.
- Nested queries.
- Correlated subqueries.
- Set operations.
- Common Table Expressions.
- Recursive CTEs.
- Window functions.

### Advanced Database Features

- Views.
- Triggers.
- Indexes.
- Transactions.
- Query optimization.
- EXPLAIN ANALYZE.

### Trigger Implementation

The current relational design does not require triggers: derived kill counts and troop strength are exposed through views rather than stored redundantly. Do not infer a single definitive killer from collective, disputed or uncertain attributions.

If a future approved design stores derived values and adds triggers, the trigger logic must correctly handle:

- New encounter insertion.
- Encounter updates.
- Encounter deletion.
- Changes in attacker or defender.
- Prevention of duplicate counting.

Collective attacks and uncertain attribution must be handled without inventing a single confirmed killer.

---

## 12. Three Innovative Features

The project will implement exactly three major innovative features.

### Innovation 1: AI-Powered Natural Language to SQL

**Objective:**

Allow users to interact with the relational database using ordinary English instead of manually writing SQL queries.

**Example user queries:**

- Which warriors belonged to the Pandava faction?
- Show the warriors who participated in battles on Day 14.
- Which warriors have the highest number of registered kills?
- List the weapons used by Karna.
- Show the warriors who survived the war.

**Implementation Workflow:**

1. The user enters a natural-language question.
2. The backend receives the question.
3. Relevant database schema information is provided to a local LLM.
4. The LLM generates an appropriate PostgreSQL SELECT query.
5. The generated query is validated.
6. Only permitted read-only queries are executed.
7. The query results are returned to the frontend.
8. The application displays the generated SQL and the resulting data.

**Safety and Validation Requirements:**

- Reject INSERT, UPDATE, DELETE and other write operations.
- Reject multiple SQL statements.
- Validate table and column references.
- Use a separate read-only database account.
- Apply query execution limits and timeouts.
- Prevent SQL injection and unsafe query execution.
- Never execute arbitrary AI-generated SQL without validation.

**Expected Outcome:**

An interactive AI query assistant capable of converting ordinary English questions into valid database queries and displaying actual database results.

### Innovation 2: Semantic Search Using pgvector

**Objective:**

Allow users to search battlefield narratives based on meaning and context rather than relying only on exact keyword matching.

**Example searches:**

- Who sacrificed himself during the night battle?
- Describe the encounter involving the destruction of a warrior's chariot.
- Which battle involved the use of divine weapons?
- Find the narrative describing Abhimanyu's final battle.

**Implementation Workflow:**

1. Retrieve narrative information from MongoDB.
2. Extract and preprocess the textual content.
3. Divide lengthy narratives into smaller meaningful chunks.
4. Generate vector embeddings using Sentence Transformers.
5. Store the embeddings in PostgreSQL using pgvector.
6. Convert the user's search query into an embedding.
7. Retrieve semantically similar narrative chunks.
8. Display the matching passages with their source references.

**Important Considerations:**

- Embeddings must be generated using a consistent model.
- Each narrative chunk must retain its original source metadata.
- Semantic similarity must not be treated as factual verification.
- Search results should display the relevant textual source.
- Different textual versions must remain distinguishable.

**Expected Outcome:**

A meaning-based narrative retrieval system that allows users to discover relevant information even when their search wording differs from the original text.

### Innovation 3: Interactive Warrior Relationship Network

**Objective:**

Create an interactive network visualization that represents relationships and connections between warriors, weapons and battlefield events.

**Possible Relationship Networks:**

- Killer-to-victim relationships.
- Guru-to-disciple relationships.
- Warrior-to-Astra ownership relationships.
- Command and army hierarchy relationships.
- Alliance and rivalry relationships, wherever supported by sources.

**Implementation Workflow:**

1. Retrieve verified relationships from PostgreSQL.
2. Convert the relational information into graph nodes and edges.
3. Process and analyze the graph using NetworkX.
4. Generate network data for the frontend.
5. Visualize the network using Cytoscape.js.
6. Allow users to explore connections interactively.

**Possible Graph Analytics:**

- Degree Centrality.
- Betweenness Centrality.
- Relationship counts.
- Connected components.
- Network connectivity.

**Expected Outcome:**

An interactive visual representation of the Mahabharata warrior ecosystem, allowing users to explore character connections and analyze the relationships between different entities.

### Excluded Feature

NER + OCR is excluded from the current implementation scope.

It may be considered as a future enhancement but will not be part of the three implemented innovations.

---

## 13. Frontend Modules

The React application will contain the following modules.

### 13.1 Dashboard

Displays:

- Overall database statistics.
- Warrior counts.
- Battle encounter statistics.
- Faction distribution.
- Day-wise battle information.

### 13.2 Warrior Explorer

Allows users to:

- Search for warriors.
- View warrior profiles.
- Explore aliases.
- View faction and affiliations.
- Examine weapons and battle history.
- Explore documented relationships.

### 13.3 Battlefield Encounter Explorer

Allows users to:

- Browse encounters.
- Filter by battle day.
- Search by participants.
- View combat outcomes.
- Access detailed narratives.

### 13.4 Divine Astra Library

Allows users to:

- Browse divine astras.
- Explore weapon properties.
- View documented owners.
- Examine counter-astras.
- Access related lore and textual references.

### 13.5 Vyuha Explorer

Allows users to:

- Browse military formations.
- Explore formation characteristics.
- View their deployment days.
- Examine documented breaches.

### 13.6 Army Hierarchy

Displays the hierarchical organization of military units and their commanders.

### 13.7 AI Query Assistant

Provides natural-language interaction with the PostgreSQL database.

### 13.8 Semantic Narrative Search

Provides meaning-based search across stored battlefield narratives.

### 13.9 Warrior Relationship Network

Provides interactive graph-based exploration of warrior relationships.

---

## 14. Development Roadmap

The project will be developed in the following order.

### Phase 1: Repository and Documentation Setup

- Create GitHub repository.
- Add team collaborators.
- Clone repository in VS Code.
- Prepare project master document.
- Create basic project folder structure.
- Configure Git and .gitignore.

### Phase 2: Database Design Finalization

- Review and finalize ER diagram.
- Identify entities and attributes.
- Resolve relationship cardinalities.
- Finalize primary and foreign keys.
- Design supporting tables.
- Prepare relational schema.
- Verify normalization up to 3NF.

### Phase 3: PostgreSQL Implementation

- Install and configure PostgreSQL.
- Create the project database.
- Implement relational tables.
- Add constraints.
- Insert verified sample data.
- Test relationships and integrity.

### Phase 4: Advanced SQL Implementation

- Implement complex SQL queries.
- Create analytical views.
- Implement triggers.
- Create indexes.
- Test recursive queries.
- Perform query optimization.

### Phase 5: MongoDB Implementation

- Configure MongoDB.
- Create the required collections.
- Design document structures.
- Insert narrative information.
- Implement source references.
- Test document retrieval.

### Phase 6: Backend Integration

- Configure FastAPI.
- Connect PostgreSQL.
- Connect MongoDB.
- Implement API routes.
- Implement CRUD operations.
- Develop cross-database retrieval.

### Phase 7: Frontend Development

- Initialize React.
- Design dashboard.
- Implement warrior and encounter pages.
- Develop Astra and Vyuha modules.
- Implement search and filtering.
- Integrate frontend with backend.

### Phase 8: Innovation 1 – Text-to-SQL

- Configure local LLM.
- Prepare schema context.
- Implement SQL generation.
- Implement query validation.
- Execute read-only queries.
- Display generated SQL and results.

### Phase 9: Innovation 2 – Semantic Search

- Configure Sentence Transformers.
- Implement text preprocessing and chunking.
- Install pgvector.
- Generate embeddings.
- Store vector representations.
- Implement similarity search.
- Display source-linked results.

### Phase 10: Innovation 3 – Warrior Network

- Extract verified relationships.
- Build graph representation.
- Implement NetworkX analytics.
- Integrate Cytoscape.js.
- Develop interactive graph exploration.

### Phase 11: Testing and Validation

- Test database constraints.
- Test trigger behavior.
- Test cross-database integration.
- Test API functionality.
- Test AI query validation.
- Evaluate semantic search relevance.
- Validate graph relationships.
- Fix implementation errors.

### Phase 12: Final Documentation and Demonstration

- Prepare project report.
- Finalize diagrams.
- Document SQL queries and outputs.
- Prepare screenshots.
- Record implementation results.
- Prepare final project demonstration.

---

## 15. Testing and Validation Strategy

The application must be tested at different levels.

### Database Testing

- Invalid foreign key references.
- Duplicate records.
- Invalid day numbers.
- Invalid faction and outcome values.
- Missing mandatory attributes.
- Self-referencing relationship integrity.

### Trigger Testing

- Encounter insertion.
- Encounter updates.
- Encounter deletion.
- Changes in attackers and defenders.
- Prevention of double counting.

### Database Integration Testing

- PostgreSQL connectivity.
- MongoDB connectivity.
- Cross-database reference consistency.
- Retrieval of structured and narrative information together.

### AI Feature Testing

- Natural-language query accuracy.
- SQL syntax validation.
- Rejection of unsafe queries.
- Read-only execution enforcement.
- Semantic search relevance.
- Source attribution.
- Graph relationship correctness.

### API and Frontend Testing

- API response correctness.
- Error handling.
- Search and filtering.
- Data display.
- Cross-module navigation.

---

## 16. Expected Outcome

The expected outcome is a functional source-aware polyglot database application capable of organizing, retrieving and analyzing information related to the Mahabharata war.

The system will demonstrate:

1. Strong relational database design and normalization.
2. Advanced SQL operations and database automation.
3. Integration of PostgreSQL and MongoDB.
4. Interactive data exploration through a React application.
5. AI-powered natural-language database querying.
6. Semantic retrieval of narrative information.
7. Interactive graph-based relationship analysis.
8. Traceable and source-aware information management.

The project aims to demonstrate how database technologies and carefully implemented AI capabilities can be combined to create a meaningful digital knowledge system.

---

## 17. Project Development Principles

The following principles will guide the entire implementation.

1. Database correctness takes priority over frontend complexity.
2. Every proposed feature must have a working implementation.
3. Important factual records must have traceable sources.
4. Information from different textual versions must not be silently combined.
5. Unknown and disputed information must be represented honestly.
6. No fabricated data will be introduced to meet dataset-size targets.
7. No passwords, credentials or API keys will be committed to GitHub.
8. AI-generated database queries must undergo validation before execution.
9. Semantic similarity must not be presented as factual verification.
10. Graph relationships must be supported by documented data.
11. Both team members must understand the complete system architecture.
12. All major implementation decisions and changes must be documented.

---

## 18. Initial Project Status

**Current Stage:** Stage 2 – PostgreSQL Database Implementation — complete. The `ewcid` database was created; all 19 tables, 40 indexes and four views were applied. The synthetic integrity test completed and rolled back, and installation verification reported zero missing tables and zero unexpected user triggers. No trigger is required by the approved design; derived statistics are provided by views. No epic seed data was inserted.

**Next Milestone:** Proceed to Stage 3 only after agreeing on its scope; resolve the outstanding design decisions in `docs/ARCHITECTURE.md` before deployment.

**Implementation Priority:**

1. Database design and normalization.
2. PostgreSQL implementation.
3. Advanced SQL operations.
4. MongoDB integration.
5. Backend and frontend development.
6. Three innovative features.
7. Testing and final documentation.

**Document Version:** 1.3

**Last Updated:** 30 November 2026

---

*EW-CID – Preserving, Organizing and Exploring the Military Knowledge of the Mahabharata Through Modern Database Technologies.*