# AVERGEO Fiber — ADR-012: Persistence, Spatial/Graph Capabilities and Migration Strategy

**Status:** Accepted at architectural-design level — D1–D30 and 30 cross-decision invariants approved on 2026-11-29; implementation validation deferred.  
**Decision owner:** Product Owner  
**Scope:** Primary persistence model, relational integrity, spatial persistence, graph representation and traversal, specialized graph capabilities, large geospatial data, tenant isolation at persistence boundaries, temporal/audit persistence, transaction consistency, schema evolution, product/data migration, upgrade, backup/restore requirements, and compatibility governance.  
**Related ADRs:** ADR-001–ADR-011  
**Implementation boundary:** Architecture and technology direction only. No database instance, schema, ORM, migration script, extension installation, benchmark, or runtime test is authorized by this ADR.

## 1. Context

AVERGEO Fiber has established technology-neutral domain semantics for asset identity and lifecycle (ADR-001), physical topology and installation (ADR-002), optical connectivity (ADR-003), logical circuits and resource allocation (ADR-004), tenant/security boundaries (ADR-005), temporal history and provenance (ADR-006), spatial representation and CRS (ADR-007), import/reconciliation (ADR-008), evidence storage (ADR-009), offline synchronization (ADR-010), and optional modules/entitlements (ADR-011).

Persistence must preserve these decisions rather than dictate them. The platform must support local/Pro installations, customer-controlled Enterprise environments, Dedicated/Private Cloud, and Cloud SaaS. It must remain operable in disconnected and air-gapped environments, protect tenant isolation, support spatial data and graph traversal, and allow safe evolution of data structures over long customer lifecycles.

Earlier source-study materials mention PostgreSQL, PostGIS, pgRouting, multiple PostgreSQL versions, database triggers, spatial indexes, and other implementation ideas. These are candidate evidence, not automatically binding requirements. In particular, the historical DAT contains references to PostgreSQL 14 and 16 in different sections; this ADR establishes a coherent reference direction and requires a maintained compatibility matrix rather than inheriting contradictory version mentions.

## 2. Decision drivers

1. Preserve canonical domain invariants and referential integrity across all modules.
2. Support transactional consistency for identity, topology, optical connections, allocations, history, evidence metadata, and security context.
3. Support CRS-aware geometry, spatial indexing, positional quality, and multiple spatial representations under ADR-007.
4. Represent physical network topology explicitly and support correct graph traversal without treating geometry as connectivity.
5. Keep the first product deployable on customer-owned infrastructure with open, documented, offline-capable components.
6. Avoid mandatory cloud services, proprietary database features, Kubernetes, or a separate graph database without evidence.
7. Support tenant isolation under ADR-005 across logical and physical deployment profiles.
8. Support selective temporal/bitemporal records and append-only audit/provenance without mandatory product-wide event sourcing.
9. Provide deterministic, versioned migrations with backup, restore, recovery, and offline package support.
10. Maintain compatibility across application, module, schema, extension, and offline-client versions.
11. Make performance claims only after representative workload benchmarks.
12. Separate transactional system-of-record data from large binary evidence and suitable analytical/read-optimized projections.

## 3. Options considered

### Option A — Relational primary store with spatial extension and explicit graph model (selected)
Use a mature open relational database as the canonical transactional system of record; add a spatial extension for geometry, spatial indexes, and spatial functions; represent graph nodes, edges, and relationships as explicit domain records; perform core traversal through governed domain/application queries. Add specialized graph extensions only where validated workloads justify them.

**Advantages:** strong relational integrity, transactions, spatial data in the same consistency boundary, portable SQL interfaces, mature backup/restore and migration ecosystem, and low operational complexity.  
**Costs:** complex graph analytics require deliberate query design and benchmarking; high-volume analytical workloads may need projections or specialized components.

### Option B — Relational database plus mandatory graph database
Keep relational records in one store and topology in a separate graph database.

**Rejected as the baseline:** creates distributed consistency, duplicated identity/relationships, extra backup/restore and upgrade burden, tenant-isolation complexity, and a second operational platform before evidence establishes necessity. A specialized graph store may be reconsidered for a proven workload through a future ADR.

### Option C — Graph database as primary system of record
Represent the majority of assets and relationships in a graph-first store.

**Rejected as the primary product baseline:** the domain includes strong typed relationships, transactional allocation, temporal history, evidence metadata, tenant authorization, and spatial representations that need relational integrity and spatial functions. Graph-first storage would not eliminate the need for relational consistency and may create dual models.

### Option D — Document database as primary system of record
Store domain records as flexible documents and infer relationships at application level.

**Rejected as the primary baseline:** risks weakening cross-record constraints, explicit relationship semantics, temporal integrity, and concurrent allocation guarantees. Document storage may be evaluated for isolated read models or module-specific payloads if justified, not as a substitute for the canonical relational model.

### Option E — Current-state relational tables with generic event sourcing for all entities
Store every change as an event and rebuild all current state from event streams.

**Rejected as a universal requirement:** ADR-006 requires selective temporal semantics and attributable history, not product-wide event sourcing. Event-oriented records may be used for specific workflows when they have a justified lifecycle and recovery model.

## 4. Approved architectural decisions

### D1 — Establish one canonical transactional system of record
The product shall use a relational database as the primary transactional system of record for canonical domain entities, relationships, authorization-relevant records, temporal assertions, and metadata required for domain integrity. The primary store is authoritative for committed product state.

External files, caches, indexes, analytical stores, graph projections, and offline replicas are not independent authorities for canonical domain facts. Their provenance, freshness, and rebuild/reconciliation rules must be explicit.

### D2 — Select PostgreSQL as the reference relational platform
PostgreSQL is selected as the reference relational database platform for the initial product implementation and validation baseline. It is open source, deployable locally and in customer-controlled environments, supports transactions and constraints, and has a mature ecosystem for spatial data and operational tooling.

This selection does not authorize installation or schema implementation. Before implementation, the engineering owner must publish a supported version/extension/operating-system matrix and verify current security support, package availability, licensing, backup/restore behavior, and compatibility for every target deployment profile.

### D3 — Select PostGIS as the reference spatial database extension
PostGIS is selected as the reference spatial extension for the PostgreSQL baseline. It provides spatial data types, spatial indexing, and spatial query/processing functions suitable for the platform's vector geometry requirements.

The required baseline is the core PostGIS extension. Raster, topology, SFCGAL/3D, and other extension families are optional capabilities that require explicit use-case, dependency, licensing, packaging, and deployment evaluation. Installing PostGIS does not mean every optional PostGIS extension must be installed.

### D4 — Use a maintained compatibility matrix, not stale version assumptions
The supported database matrix shall identify PostgreSQL major/minor versions, PostGIS versions, dependent libraries (including PROJ and GEOS where relevant), operating systems/architectures, optional extensions, application releases, and support/end-of-life dates.

At the date of this ADR, the official PostgreSQL versioning policy states a five-year support period for major releases. The official release table lists PostgreSQL 18, 17, 16, and 15 as supported, while PostgreSQL 14 reaches final release on 2026-11-12. PostGIS 3.7.0 was released in October 2026 and documents PostgreSQL 14–19 compatibility. These facts are a dated planning input, not a permanent support promise.

For initial validation planning, PostgreSQL 18 with a compatible stable PostGIS 3.7.x release is the preferred reference target, subject to a fresh compatibility/security review when implementation begins. PostgreSQL 17 may be retained as a secondary compatibility target only if it adds material customer value and passes the same evidence. No support claim is made before installation, extension, migration, and workload tests.

### D5 — Keep canonical graph truth in explicit relational domain records
Network Nodes, Network Segments, cable traversals/installations, and typed graph relationships remain explicit domain records governed by ADR-002. Graph truth is not inferred from geometry, proximity, shared coordinates, spatial intersections, or a derived graph cache.

The relational representation shall preserve stable identity, endpoint references, relationship type, lifecycle/acceptance state, sequence/direction where applicable, temporal history, provenance, and tenant scope. Constraints and domain services jointly enforce the approved graph invariants.

### D6 — Use relational/application traversal as the baseline graph engine
Core graph traversal and validation shall initially be implemented using explicit relational queries and domain/application services, including recursive SQL where appropriate. Query behavior must be bounded, deterministic, tenant-scoped, and tested against the domain graph semantics.

The graph engine is an implementation service over canonical records; it does not own a second authoritative topology model. Derived adjacency tables, caches, and projections must be rebuildable and carry source/version provenance.

### D7 — Treat pgRouting as an optional evaluated extension
pgRouting may be evaluated as an optional database extension for selected routing, path, or network-analysis workloads. It is not mandatory for the canonical graph model, asset connectivity, optical continuity, or product installation.

Any adoption must demonstrate compatibility with the supported PostgreSQL/PostGIS matrix, correctness against ADR-002/003/004 constraints, performance at representative scale, tenant-safe execution, offline packaging, extension upgrade/rollback/recovery, and a fallback or replacement strategy. A pgRouting path result is a candidate analysis result, not proof of optical feasibility, capacity, physical diversity, or operational approval.

### D8 — Do not introduce a separate graph database without evidence
A separate graph database is not part of the initial mandatory product stack. It may be considered only when representative benchmarks demonstrate a material unmet workload that cannot be addressed reasonably through relational query design, indexes, caching, partitioning, or asynchronous projections.

A future graph store must be a derived or explicitly governed bounded context unless a separate ADR approves a change to system-of-record authority. It must define identity mapping, consistency, replay/rebuild, tenant isolation, temporal semantics, failure recovery, backup, migration, and operational cost.

### D9 — Preserve spatial semantics under ADR-007
Spatial persistence must preserve multiple representations, purpose, authority/acceptance, source CRS metadata, coordinate operation provenance, epoch where applicable, dimensionality, units, positional quality/uncertainty, and lineage. A database SRID value alone is not sufficient CRS metadata.

The database may store geometry in a chosen native representation, but that implementation must not erase original source coordinates, transformation metadata, or the distinction between source, accepted, derived, display, and generalized representations.

### D10 — Keep geometry and topology independent
Spatial geometry is not graph connectivity. A geometry intersection, coincident coordinate, shared line, proximity threshold, or spatial index result cannot create Network Node relationships, cable installation, splice, termination, logical circuit, or service continuity.

Spatial operations may identify candidates for review or validate spatial conditions under ADR-007. Connectivity is established only by explicit domain relationships and approved workflows under ADR-002/003/004.

### D11 — Separate large geospatial and binary payload storage appropriately
Large raster datasets, point clouds, imagery, CAD/BIM files, 3D assets, measurement files, and general evidence binaries shall use the storage abstraction and lifecycle governed by ADR-009. The relational database stores canonical metadata, identity, scope, references, checksums, CRS/quality metadata, lineage, and searchable attributes as appropriate.

PostGIS raster or database-resident binary storage may be used only where workload, size, backup/restore, indexing, portability, and operational evidence justify it. No assumption is made that all raster/point-cloud bytes belong in the primary transactional database.

### D12 — Apply tenant isolation at every persistence boundary
Persistence design shall implement the isolation profile required by ADR-005. Tenant isolation must cover primary tables, spatial indexes/queries, graph traversal, materialized views, caches, background jobs, exports, staging, search, analytics, evidence references, backups, and derived stores.

PostgreSQL row-level security may be used as one defense layer where appropriate, but it does not replace server-side authorization, trusted context, tenant-aware query design, privileged access governance, or isolation testing. No single physical database/schema/partition strategy is mandated for every deployment profile.

### D13 — Keep module-owned data within explicit ownership boundaries
Modules under ADR-011 own their data contracts and lifecycle. A module may use shared relational infrastructure but cannot modify another module's private tables or bypass its commands/queries. Cross-module references use stable identifiers and explicit contracts.

Optional module data may share the primary database where appropriate, but module absence or deactivation must not make core data unreadable, violate referential integrity, or require destructive table removal. Module migrations are versioned and coordinated with product-level migration governance.

### D14 — Apply database constraints and domain validation together
Use database constraints for invariants that can be expressed reliably at the persistence boundary, such as uniqueness, foreign-key integrity, nullability, check constraints, and appropriate exclusion/concurrency constraints. Use domain/application services for multi-step business rules, authority checks, approval workflows, and complex cross-aggregate validation.

Critical integrity must not depend solely on UI validation or a preflight query vulnerable to concurrency. Where a rule spans concurrent transactions, use appropriate database-enforced constraints, transaction isolation, locking, or serializable/atomic command patterns selected and tested during implementation.

Database triggers are an implementation option for narrowly justified persistence invariants, not the default location for all business logic. Trigger behavior must be documented, versioned, testable, and visible to migration tooling.

### D15 — Preserve temporal semantics without universal event sourcing
Persistence shall support the selective temporal/bitemporal requirements and provenance defined by ADR-006. Critical records and relationships retain valid-time and transaction-time semantics where required. Corrections preserve prior assertions and attribution subject to retention/erasure policy.

Append-only audit/provenance records and current-state projections may be combined with versioned relational records, temporal tables, event records, or snapshots. No single storage pattern is mandated for every entity. Generic product-wide event sourcing is not selected.

### D16 — Keep audit, domain history, and diagnostics distinct
Security audit under ADR-005, domain history/provenance under ADR-006, integration/synchronization records under ADR-008/010, and ordinary diagnostics/telemetry remain logically distinct even if stored on the same platform.

Each class has separate access, integrity, retention, archival, legal-hold, export, and deletion rules. A database log or application log alone is not a substitute for a governed domain history or security audit record.

### D17 — Define transaction boundaries around domain invariants
A single logical domain command must commit or fail in a way that preserves all required relationships, history, provenance, audit references, and derived-state consistency. Multi-record operations such as asset merge/split, splice/reconnection, allocation, As-Built acceptance, and reconciliation require explicit atomicity or governed staged workflows.

When an operation crosses a separate storage system or asynchronous process, use durable operation identity, explicit state transitions, outbox/inbox or equivalent delivery guarantees where appropriate, idempotent processing, and reconciliation. Distributed two-phase commit is not assumed as a universal solution.

### D18 — Use explicit concurrency and allocation protection
Concurrent writes to identity, topology, optical continuity, resource allocation, capacity, tenant/security policy, and accepted representations must preserve the corresponding ADR invariants. Application-level "check then write" without atomic protection is insufficient for scarce resource allocation or uniqueness.

Implementation may use unique/exclusion constraints, optimistic version checks, row/advisory locks, serializable transactions, or other database mechanisms where justified. The selected mechanism must be documented per invariant and validated under realistic concurrent workloads.

### D19 — Make derived data rebuildable and version-aware
Search indexes, graph adjacency projections, tile caches, materialized views, denormalized read models, analytical aggregates, and performance caches are derived data unless explicitly designated otherwise. They carry source version/watermark, generation time, algorithm/configuration version, and freshness state where needed.

Derived data must be rebuildable or recoverable from authoritative records and governed evidence. Stale or incomplete projections must not be presented as authoritative. Failure to refresh a projection must not silently corrupt canonical transactions.

### D20 — Separate OLTP from analytical workloads deliberately
The primary database is optimized first for safe transactional domain operations. Heavy reporting, forecasting, spatial heatmaps, large raster processing, and broad network analytics may use asynchronous jobs, read replicas, materialized views, or separate analytical stores after workload evidence justifies them.

Analytical results must disclose source scope, freshness, algorithm/configuration version, and limitations. They cannot silently write back authoritative topology, allocation, or service state.

### D21 — Govern schema and data migrations as versioned product artifacts
Every schema, reference-data, module-data, and required data-transformation migration shall have a unique identifier, source/target compatibility, ordering/dependency, preconditions, transaction behavior, expected duration/lock impact, idempotency/recovery behavior, validation queries, and recorded outcome.

Migration history is durable and attributable. A migration must not be considered complete merely because a process returned success; postconditions and required integrity checks must be verified.

### D22 — Use expand–migrate–validate–contract for compatible evolution
The default production migration pattern is:
1. **Expand:** add compatible structures or fields without immediately removing old representations.
2. **Migrate:** backfill or transform data in bounded, restartable, observable batches.
3. **Validate:** compare counts, relationships, checksums/aggregates, constraints, temporal/provenance semantics, and application compatibility.
4. **Switch:** move reads/writes to the new representation under a controlled release boundary.
5. **Contract:** remove obsolete structures only after all supported application/offline clients and dependent modules have moved beyond the compatibility window.

A direct destructive replacement is exceptional and requires explicit downtime, backup, restore rehearsal, customer communication, and a separately approved migration plan.

### D23 — Prefer forward corrective migrations over assumed rollback
Production schema/data migrations should normally be corrected by a new forward migration rather than relying on a generic down migration that may lose or ambiguously reconstruct customer data. Reversible migrations may be supplied for development/test or strictly reversible changes, but rollback guarantees must be stated per migration.

For failures, the recovery plan identifies whether to resume, repair forward, restore from a verified backup, or perform a controlled data correction. No migration may silently delete customer records to restore an earlier schema shape.

### D24 — Support bounded, resumable, observable data transformations
Large backfills and data conversions shall be chunked where appropriate, restartable, idempotent, checkpointed, rate/lock controlled, and observable. They must preserve identity, relationships, source provenance, temporal semantics, spatial metadata, evidence references, and tenant scope.

A partially completed transformation must have a detectable state and documented recovery. Concurrent application writes during backfill require an explicit consistency strategy; blind dual-write is not assumed safe.

### D25 — Treat database major upgrades as separate operational events
A PostgreSQL major-version upgrade is distinct from an application schema migration. It requires compatibility review for PostGIS and all installed extensions, drivers, operating systems, backup tools, and application releases; pre-upgrade backup; restore/upgrade rehearsal; capacity and downtime plan; post-upgrade integrity checks; and rollback/recovery decision.

The PostgreSQL project documents that major-version upgrades require a dump/reload or pg_upgrade because the data directory is not maintained in a backward-compatible format. The chosen path must be validated for the exact source/target versions and extension matrix. Minor-version updates follow the relevant release guidance and must not be confused with major upgrades.

### D26 — Make backup and restore part of migration correctness
A backup is acceptable only when its scope, consistency, encryption/access, retention, location, dependencies, and restore procedure are documented. Snapshots alone are not assumed to be an independent backup. Restore drills must verify relational integrity, extensions, spatial metadata, evidence references, tenant isolation, and temporal/audit records.

Before destructive or high-risk migrations, a verified recovery point and tested restore path are mandatory. RPO/RTO values are deployment/service objectives established from workload and customer commitments; this ADR does not invent universal targets.

### D27 — Support tenant-safe migration and deployment isolation profiles
Migration execution must preserve ADR-005 tenant boundaries. Where tenants share a database, migration and backfill jobs must bind trusted tenant context and prevent cross-tenant reads/writes. Where a deployment uses separate databases or instances, the migration orchestrator must track each target independently and report partial fleet outcomes.

A shared schema migration is not permission to bypass tenant-level data authorization. Platform operators and support personnel use governed privileged access and audit.

### D28 — Preserve offline-client and module compatibility
Database and API evolution must account for ADR-010 offline clients, queued operations, reference-data snapshots, schema/policy versions, and delayed synchronization. Old clients may be rejected, deferred, or required to upgrade under explicit policy, but stale operations cannot bypass current server validation.

Module migrations follow ADR-011 dependency and entitlement rules. Disabling an optional module cannot skip required preservation/export migrations or destroy module data still referenced by core records.

### D29 — Provide portable, repeatable installation and migration packages
The product shall support reproducible installation, extension setup, schema migration, reference-data initialization, backup/restore, and upgrade using documented packages suitable for connected, customer-controlled, and air-gapped deployments.

Packages declare exact product/database/extension compatibility, checksums/signatures as selected, required dependencies, offline prerequisites, and expected operations. No mandatory outbound service, cloud control plane, or vendor-specific managed database is assumed for the core product.

### D30 — Require evidence before scaling or adding persistence technologies
Partitioning, sharding, read replicas, distributed SQL, separate graph databases, document stores, event brokers, and specialized analytical databases are not baseline requirements. Each addition requires representative workload evidence, failure/recovery analysis, tenant-isolation proof, data consistency contract, operational cost assessment, portability review, and a separate decision where it changes system-of-record boundaries.

## 5. Cross-decision invariants

The following 30 invariants are part of the approved architectural baseline:

1. Canonical committed domain state has one clearly identified authoritative persistence boundary.
2. PostgreSQL is the reference relational platform; support claims require a maintained, tested compatibility matrix.
3. PostGIS is the reference spatial extension; optional extension families are evaluated independently.
4. Database and extension versions are selected from current support and compatibility evidence, not stale source-study references.
5. Canonical graph truth is stored as explicit typed domain relationships.
6. Geometry, proximity, and spatial intersection never create network or optical connectivity.
7. Core traversal uses canonical graph semantics and cannot treat a derived projection as authority.
8. A separate graph database is not mandatory and requires workload evidence and a separate governance decision.
9. Spatial persistence preserves CRS, purpose, authority, quality, provenance, dimensionality, and lineage.
10. Large binary/geospatial payloads follow ADR-009 unless database storage is justified by evidence.
11. Every persisted and derived data path preserves ADR-005 tenant isolation.
12. Module-owned data is accessed through explicit contracts and does not expose private persistence structures.
13. Database constraints and domain validation jointly protect invariants; critical concurrency is not left to UI/prechecks.
14. Temporal storage follows ADR-006 selectively; product-wide event sourcing is not required.
15. Security audit, domain history, integration/sync records, and diagnostics remain distinct record classes.
16. Logical domain commands preserve atomicity or use explicit staged/reconciliation workflows.
17. Concurrent allocation, identity, topology, and connection changes use tested atomic integrity mechanisms.
18. Derived indexes/projections/caches carry provenance/freshness and are rebuildable or recoverable.
19. Analytical workloads do not silently mutate authoritative domain facts.
20. Every migration is versioned, attributable, ordered, preconditioned, and postcondition-validated.
21. Expand–migrate–validate–contract is the default compatible schema-evolution strategy.
22. Production recovery does not assume a data-lossy generic down migration.
23. Long transformations are bounded, resumable, idempotent, and observable.
24. Database major upgrades are distinct from application schema migrations.
25. Destructive migrations require a verified backup and tested recovery path.
26. Migration jobs preserve tenant scope across shared and isolated deployments.
27. Offline clients and queued operations are handled under explicit compatibility and server-revalidation rules.
28. Optional module deactivation does not discard data or bypass preservation migrations.
29. Installation, extension, backup, restore, and migration packages support customer-controlled and air-gapped environments.
30. New persistence technologies require workload, consistency, isolation, recovery, portability, and operational evidence.

## 6. Reference implementation direction

This is the approved technology direction for future implementation planning, not an implementation specification:

| Concern | Reference direction | Status/boundary |
|---|---|---|
| Primary transactional store | PostgreSQL | Selected reference platform; exact supported major/minor matrix requires validation. |
| Spatial database capability | PostGIS core | Selected reference extension; optional raster/topology/3D extensions not mandatory. |
| Canonical topology | Relational nodes/edges/typed relationships | Required by domain semantics; no geometry-derived connectivity. |
| Core graph traversal | Domain/application services and relational queries | Baseline; workload benchmarks required. |
| Advanced graph routing/analysis | Evaluate pgRouting selectively | Optional; no adoption or version commitment yet. |
| Separate graph database | Not in baseline | Requires a new evidence-backed ADR. |
| Temporal persistence | Selective versioned/bitemporal records plus append-only audit/provenance where appropriate | Follows ADR-006; no universal event sourcing. |
| Large evidence and geospatial binaries | ADR-009 storage adapters | Database stores metadata/references; payload placement is policy/workload-dependent. |
| Tenant isolation | ADR-005 deployment isolation profiles | Logical invariants mandatory; physical strategy profile-specific. |
| Migrations | Versioned, expand–migrate–validate–contract | Required governance; exact tool not selected. |
| ORM/query layer | Not selected | Must preserve SQL/database constraints and avoid leaking persistence models into domain contracts. |
| Backup/restore | Deployment-specific supported process with tested recovery | Tooling, RPO/RTO, and service tiers remain open. |

## 7. Migration and release governance

### 7.1 Required migration manifest
Each migration package shall declare:
- unique migration ID and immutable checksum;
- product, module, schema, and extension compatibility;
- dependency/order and preconditions;
- affected tenant/deployment scope;
- expected data volume, lock behavior, and operational window;
- transactionality and restart/resume behavior;
- backup/recovery point requirement;
- progress/checkpoint strategy;
- validation and postcondition queries;
- failure classification and recovery action;
- actor, execution time, outcome, and evidence references.

### 7.2 Release compatibility
The release process shall publish a compatibility matrix covering application version, schema version, database major/minor version, PostGIS/optional extension versions, module versions, entitlement catalogue version, API versions, and offline client compatibility. Support windows and end-of-life dates must be explicit.

### 7.3 Migration ordering
The product shall distinguish:
1. database engine/extension upgrade;
2. core schema migration;
3. module schema/data migration;
4. reference-data/catalogue migration;
5. customer-data transformation;
6. offline client/reference snapshot compatibility;
7. external evidence/storage migration.

These may be coordinated but must not be conflated into one opaque "upgrade" action.

### 7.4 Customer-controlled and air-gapped execution
A deployment must be upgradeable without a permanent outbound connection. Offline packages include required binaries/dependencies or documented prerequisites, signatures/checksums, migration manifests, and verification instructions. Execution records and results are retained locally and can be exported for support without exposing tenant data beyond authorization.

## 8. Future validation requirements — not executed

The following PM-001–PM-030 requirements define future validation evidence. They are not executed tests and do not authorize database installation, schema work, migrations, benchmarks, or runtime testing.

| ID | Scenario | Required outcome |
|---|---|---|
| PM-001 | Install supported PostgreSQL/PostGIS reference combination offline | Reproducible install; versions/extensions recorded; no mandatory outbound access. |
| PM-002 | Unsupported or end-of-life database version | Installer/upgrade preflight blocks or clearly warns according to published support policy. |
| PM-003 | Core relational constraints under invalid references | Invalid writes rejected at the appropriate persistence/domain boundary. |
| PM-004 | Concurrent duplicate identity/external identifier creation | Uniqueness and ADR-001 namespace semantics preserved atomically. |
| PM-005 | Concurrent resource allocation to the same scarce resource | No over-allocation; deterministic conflict outcome. |
| PM-006 | Concurrent splice/termination changes on one FiberEnd | ADR-003 connection exclusivity preserved. |
| PM-007 | Topology traversal on branching graph | Traversal follows explicit node/edge semantics and path constraints. |
| PM-008 | Geometries intersect without graph relationship | No connectivity or optical path is inferred. |
| PM-009 | Graph edge/node is changed while a derived adjacency cache is stale | Staleness is detected; authoritative query does not trust old projection. |
| PM-010 | Same network path queried across tenants | No cross-tenant graph disclosure or traversal. |
| PM-011 | Spatial queries with multiple CRS and axis-order metadata | Results respect ADR-007 semantics and explicit coordinate operations. |
| PM-012 | Geometry source and transformed representation are persisted | Original source, operation provenance, quality, and lineage remain resolvable. |
| PM-013 | Large raster/point-cloud/evidence object stored through ADR-009 | Database metadata and external content remain integrity-linked and tenant-safe. |
| PM-014 | Optional PostGIS extension absent | Core product remains operational within its declared capability set. |
| PM-015 | pgRouting enabled for a candidate workload | Correctness, compatibility, tenant isolation, and performance are demonstrated; no domain truth is delegated to it. |
| PM-016 | Graph workload benchmark at representative scale | p50/p95/p99, dataset size, concurrency, plan, hardware, and correctness are recorded. |
| PM-017 | Temporal backdated correction | ADR-006 valid-time/transaction-time reconstruction remains correct. |
| PM-018 | Domain command commits with audit/provenance references | Atomicity or governed staged outcome preserves consistency. |
| PM-019 | Derived index/materialized view is lost | Rebuild from authoritative state succeeds and freshness is reported. |
| PM-020 | Migration interrupted during bounded backfill | Resume/recovery avoids duplicate or missing transformations. |
| PM-021 | Expand migration with old and new application versions | Supported compatibility window works without inconsistent writes. |
| PM-022 | Contract migration while stale offline clients remain | Old clients are handled under ADR-010 policy; no silent data loss or bypass. |
| PM-023 | Migration fails after partial tenant fleet completion | Per-tenant outcomes are explicit; no false global success. |
| PM-024 | Destructive migration with invalid/missing backup | Migration is blocked before destructive execution. |
| PM-025 | Restore after migration failure | Database, extensions, tenant boundaries, temporal history, and evidence references pass integrity checks. |
| PM-026 | PostgreSQL major upgrade | Exact source/target and PostGIS/extension combination passes rehearsal and post-upgrade validation. |
| PM-027 | Air-gapped upgrade package | Signatures/checksums, prerequisites, manifests, and execution evidence are verified offline. |
| PM-028 | Tenant data migration under shared database | No cross-tenant reads/writes; trusted context and audit remain intact. |
| PM-029 | Optional module deactivated before upgrade | Core data remains readable/exportable; module data follows retention and migration policy. |
| PM-030 | New graph or analytical store proposed | Evidence includes workload need, consistency, recovery, tenant isolation, portability, and operational cost before approval. |

## 9. Consequences and risks

### Benefits
- One strong transactional authority for domain integrity.
- Spatial and relational data can share a transaction and access-control boundary.
- Canonical graph semantics remain explicit and portable.
- No mandatory second graph database or cloud service.
- Migration governance becomes repeatable across local, Enterprise, Dedicated, Cloud, and air-gapped environments.
- Database and extension versions are managed through a support matrix rather than accidental inheritance.

### Costs and trade-offs
- Relational graph traversal needs careful indexing and query design.
- PostgreSQL/PostGIS packaging and extension compatibility must be maintained across operating systems.
- Complex analytical workloads may need asynchronous projections or optional specialized engines.
- Safe migrations require release engineering, compatibility windows, customer communication, and restore rehearsals.
- Selective temporal history adds data and query complexity.

### Principal risks and mitigations

| Risk | Mitigation |
|---|---|
| Graph traversal becomes slow | Representative benchmarks, query plans, indexes, bounded traversal, optional specialized engine only after evidence. |
| Geometry mistaken for connectivity | Separate explicit graph records and tests; ADR-002/003 rules. |
| Tenant leak through spatial/graph query | ADR-005 security context, tenant-aware query boundaries, isolation tests. |
| Extension version mismatch | Published compatibility matrix and preflight validation. |
| Data loss during migration | Expand–migrate–validate–contract, verified backups, restore rehearsals. |
| Stale offline client breaks schema | ADR-010 compatibility/version checks and server-side validation. |
| Optional module data stranded | ADR-011 preservation/export and module decommission rules. |
| Temporal facts rewritten | ADR-006 temporal semantics and append-only correction/provenance. |
| Derived graph/index data treated as authority | Explicit source version, rebuildability, and freshness state. |

## 10. Standards and official technical references

The following official references informed the selected technology direction. They do not certify the product, prescribe its domain model, or prove that the selected stack has been installed or tested.

1. **PostgreSQL Versioning Policy** — major releases receive five years of support; upgrade guidance distinguishes major and minor releases. Official page: https://www.postgresql.org/support/versioning/
2. **PostGIS 3.7.0 Release Notes (2026-10-29)** — documents PostgreSQL 14–19 and dependency requirements for that release; compatibility must still be checked against the chosen operating-system packages and extensions. Official page: https://postgis.net/docs/en/release_notes.html
3. **PostGIS Manual** — documents geometry/geography, spatial indexes, spatial functions, and the extension family; optional components have separate dependencies and should not be assumed installed. Official manual: https://postgis.net/docs/en/
4. **PostGIS Compatibility & Support** — version matrix and support status must be checked at implementation and each release. Official page: https://www.postgis.net/development/compatibility/
5. **pgRouting documentation** — describes a PostGIS-dependent extension for routing/network analysis. It is an optional candidate, not the source of canonical network truth. Official documentation: https://docs.pgrouting.org/
6. **OGC Simple Feature Access** and **ISO 19107/19111/19157** inform geometry, CRS, and spatial quality concepts as applicable; ADR-007 owns their domain interpretation.
7. **W3C PROV-O** informs provenance representation; it does not mandate an event store or graph database.

Exact version compatibility, extension support, licensing, and published status must be verified from official project documentation before a product release. No certification, conformance, or successful benchmark is claimed.

## 11. Explicit non-goals and implementation boundary

This ADR does not:
- define SQL tables, columns, indexes, constraints, partition keys, RLS policies, ORM entities, or application repositories;
- authorize database installation, extension activation, schema creation, migrations, data conversion, or production configuration;
- select an ORM, migration framework, query builder, backup vendor, cloud provider, hosting service, or monitoring platform;
- mandate pgRouting, a separate graph database, event sourcing, message broker, sharding, Kubernetes, or microservices;
- set universal dataset sizes, latency targets, concurrency targets, RPO/RTO, or customer retention periods;
- claim PostgreSQL 18/PostGIS 3.7 compatibility has been validated in AVERGEO Fiber;
- authorize PM-001–PM-030 execution or declare any runtime, benchmark, integration, migration, or recovery test passed.

Implementation requires a separately approved scope, current support matrix, representative data/workloads, security and tenant-isolation design, migration tooling decision, backup/restore plan, and evidence-based acceptance criteria.

## 12. Decision summary

AVERGEO Fiber adopts PostgreSQL as its reference relational system of record and PostGIS as its reference spatial extension. Canonical topology remains explicit relational domain data; core traversal uses governed relational/application logic. pgRouting is optional and evidence-dependent; a separate graph database is not part of the baseline. Large binary and geospatial payloads follow ADR-009. Temporal persistence remains selective under ADR-006. Schema and data evolution use versioned, tenant-safe, observable expand–migrate–validate–contract migrations with verified backup and restore. The reference planning target is PostgreSQL 18 with a compatible stable PostGIS 3.7.x release, subject to fresh compatibility review and implementation validation.

## 13. Approval record

- **Approved scope:** D1–D30 and 30 cross-decision invariants, architectural-design level.
- **Approval date:** 2026-11-29.
- **Decision owner:** Product Owner.
- **Reference technology direction:** PostgreSQL + PostGIS; pgRouting optional/evidence-dependent; no separate graph database in baseline.
- **Validation status:** PM-001–PM-030 are future validation requirements; not executed.
- **Implementation authorization:** Not granted.
- **ADR closure:** Remains open pending separately authorized implementation validation and evidence review.
