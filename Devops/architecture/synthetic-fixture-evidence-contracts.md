# AVERGEO Fiber — Synthetic Fixture & Evidence Contracts

**Status:** Specification v1.0.0; Product Owner-approved as a pack-level contract on 2026-12-06; no fixture datasets have been instantiated or executed.  
**Applies to:** F-01–F-11 in the Implementation Readiness & Validation Plan.  
**Authority:** The owning ADR remains authoritative for domain semantics. This document defines repeatable fixture boundaries and evidence expectations; it does not approve validation scenarios or authorize implementation/test execution.

## 1. Contract rules

Every fixture pack must be versioned independently and published with:
- a stable pack ID, semantic version, immutable manifest, and content digest;
- deterministic seed order and stable synthetic identifiers;
- explicit tenant, organization, actor, permission, deployment-profile, and time context where relevant;
- declared prerequisites and references to the exact ADR, invariant, and candidate scenario IDs;
- positive, negative, conflict, unknown/incomplete-data, and authorization cases where applicable;
- expected authoritative state and explicit no-change/rejection behavior;
- evidence manifest, expected artifact types, integrity metadata, and retention classification;
- reset/isolation instructions and a deterministic replay procedure.

Fixture data is synthetic. Coordinates must be invented test coordinates and must not identify real customer assets or people. No customer-study records, personal data, production credentials, or copied customer identifiers may be included.

A fixture pack is a reusable data contract, not a test case. Scenario approval, test implementation, test execution, and acceptance remain separate gates. All scenarios referenced below remain at their previously recorded approval state and execution state **Not Run**.

## 2. Common manifest contract

Each future fixture release must provide a machine-readable manifest containing at least:

| Field | Requirement |
|---|---|
| fixture_pack_id / version | Stable ID (F-01…F-11) and immutable semantic version |
| manifest_digest | SHA-256 or a later explicitly approved integrity algorithm |
| created_at / generator_version | Reproducible generation provenance; timestamp is descriptive, not an ordering authority |
| source_decisions | ADR IDs and exact decision/invariant references |
| candidate_scenarios | Existing scenario IDs only; links do not imply approval |
| synthetic_scope | Confirmation that all records, names, IDs, and coordinates are synthetic |
| tenant_context | Tenant and organization partitions, or explicit not-applicable rationale |
| seed_order | Deterministic ordering and dependency list |
| expected_outcomes | Positive, rejection, conflict, and no-change expectations |
| evidence_requirements | Artifact type, subject, digest, actor, policy/version, time context, and retention class |
| reset_contract | Isolation boundary and repeatable reset/rebuild instructions |
| compatibility | Declared fixture format/version and any required capability profile |

Evidence must identify the tested fixture version, scenario version, build/configuration, actor, environment, execution run, and result. A screenshot alone is insufficient for claims about integrity, authorization, concurrency, migration, or recovery.

## 3. Fixture pack contracts

### F-01 — Identity, identifiers, organizations and tenant boundaries

**Purpose:** Exercise stable asset identity and external identifier namespaces without conflating tenant security, organization hierarchy, ownership, or source-system identity.

**Synthetic seed:** Two isolated tenants; multiple organizations within each tenant; assets with opaque internal IDs; overlapping external identifier values issued by different source systems/namespaces; aliases; duplicate candidates; one ambiguous match; ownership/operator/maintainer roles; and a cross-tenant lookalike record.

**Required cases:** Same external value in distinct namespaces remains distinct; repeated source assertion is idempotently recognized; supported alias resolves to its established asset; ambiguous matching remains unresolved pending authorized review; geometry/proximity alone does not merge assets; merge/split lineage preserves predecessor/successor identities; organization membership does not grant access; cross-tenant lookup/mutation is denied without leaking protected data.

**Expected state:** Identity decisions are explicit and attributable; no silent merge, overwrite, or cross-tenant disclosure; ownership and operational roles remain independently represented.

**Evidence contract:** Before/after identity graph; internal and external identifier namespace records; match rationale/confidence and reviewer decision where applicable; tenant/membership/policy context; actor and authorization decision; lineage events; rejected/no-change proof; audit correlation ID.

**Primary references:** ADR-001, ADR-005, ADR-006, ADR-008; ID-001–ID-018 and DM-001–DM-005 are candidate references, not newly approved scenarios.

### F-02 — Physical network topology, routes and installation

**Purpose:** Separate graph connectivity, route geometry, cable traversal, physical installation, and containment.

**Synthetic seed:** Linear path; branch and loop; disconnected component; dangling segment; geometric crossing without a shared node; shared route; alternate route; distinct design/construction/as-built representations; and a cable associated with multiple segments through explicit installation records.

**Required cases:** Only explicit node/segment relations establish topology; geometric crossing and coincident coordinates do not; path ordering is continuous and has no implicit internal branch; shared route/duct/containment does not imply connectivity; alternative route does not imply active/installed state; design or construction representation is not operational baseline; only accepted As-Built state can serve as operational baseline under its acceptance scope.

**Expected state:** Graph, route, installation/traversal, containment, and representation versions remain independently inspectable; invalid or incomplete path is rejected or marked unresolved, not silently repaired.

**Evidence contract:** Node/edge adjacency export; ordered path and route-group records; geometry and representation version IDs; installation/traversal orientation; As-Built submission/QA/acceptance decision with actor, scope, timestamp, and evidence; no-inferred-connectivity result.

**Primary references:** ADR-002, ADR-007, ADR-001; DM-006–DM-011 candidate references.

### F-03 — Cable construction and optical plant connectivity

**Purpose:** Validate the distinction between cable construction, individually identified fibers, typed connection points, splices, mating, patching, and passive internal paths.

**Synthetic seed:** Multiple versioned cable construction profiles (for example tube/ribbon/bundle variants); individually identified fibers with A/B ends; compatible and incompatible endpoint types; splice; termination; connector interfaces; direct and adapter-mediated mating; patch cord; passive panel/component ports; splitter/WDM internal paths; and intentionally invalid endpoint occupancy.

**Required cases:** Fiber identity is independent of color/position; a ribbon is not one fiber; splice connects exactly two compatible FiberEnds; mass-splice operation groups individual splices; a FiberEnd cannot have simultaneous active splice and termination; connector mating is not splice; patch connection is an aggregate over the two end matings and is not a third tracing edge; passive paths differ from splices; physical continuity does not activate a logical service; measurements do not create connectivity.

**Expected state:** Trace results follow typed physical relationships only; incompatible or over-occupied endpoints are rejected; historical reconnection creates new attributable records without erasing prior state.

**Evidence contract:** Versioned construction profile and instantiated structure; typed endpoint/port graph; splice and mating records; patch-cord identity and both end matings; passive component port/path specification; time-scoped trace; rejected pairing and endpoint-occupancy proof; measurement record kept separate.

**Primary references:** ADR-003, ADR-006, ADR-009; DM-012–DM-016 and DM-040–DM-048 candidate references. Existing approval remains limited to DM-012–DM-016 and DM-040–DM-047.

### F-04 — Logical circuits, allocation, capacity and protection

**Purpose:** Separate logical circuit/service lifecycle, physical mapping, resource reservation/allocation, capacity derivation, protection, and change impact.

**Synthetic seed:** Circuits with valid, invalid, incomplete, and stale physical mappings; resources with exclusive and policy-governed shared allocation; reservations; working/protection paths; known and unknown SRLG/diversity facts; capacity units and policy versions; and competing allocation requests.

**Required cases:** Circuit endpoints and logical paths are explicit; mapping requires physical continuity evidence; unknown diversity is not treated as disjoint; reservation is not allocation; capacity values are time- and policy-scoped with no double counting; concurrent conflicting allocations cannot both over-allocate a protected resource; physical change marks dependent logical mappings for revalidation without silently rewriting them; service activation requires its separate technical, operational, and commercial conditions.

**Expected state:** Allocation commits are atomic under the declared scope; failed/conflicting attempts leave authoritative allocation unchanged; derived capacity reports disclose inputs, units, time, and policy.

**Evidence contract:** Circuit/path version; physical mapping proof; resource allocation/reservation ledger; transaction/concurrency outcomes; capacity calculation inputs and policy; protection/SRLG assessment including Unknown; change-impact and revalidation records.

**Primary references:** ADR-004, ADR-003, ADR-005, ADR-006; DM-017–DM-023 candidate references.

### F-05 — Spatial reference systems, geometry and positional quality

**Purpose:** Validate spatial representation and CRS semantics without allowing geometry to create asset identity or network connectivity.

**Synthetic seed:** Synthetic geometries in at least two declared CRSs; axis-order-sensitive coordinates; 2D and 3D features; source and derived representations; explicit coordinate-operation metadata; valid and invalid geometries; positional-quality metadata with known/unknown uncertainty; and a geometric crossing near but not connected to a graph node.

**Required cases:** CRS assignment is distinct from coordinate transformation; axis order and units are explicit; transformations record operation/pipeline and provenance; 2D/3D and vertical reference semantics are not silently discarded; geometry validity is distinct from graph topology; quality metadata does not imply universal accuracy thresholds; derived geometry retains lineage; spatial corrections preserve temporal history.

**Expected state:** Every geometry is interpreted only with declared CRS/dimensional metadata; unsupported or ambiguous operations fail safely or remain unresolved; topology and connectivity are unchanged by geometry-only edits.

**Evidence contract:** Source/target CRS identifiers and versions; coordinate operation definition/version; before/after coordinates and geometry digests; axis/unit/dimension declarations; positional-quality values and provenance; geometry validation report; proof that graph relations did not change.

**Primary references:** ADR-007, ADR-006, ADR-008, ADR-012; SP-001–SP-030 and DM-030–DM-034 candidate references.

### F-06 — Temporal history, provenance, correction and retention

**Purpose:** Verify valid-time versus transaction-time semantics, correction lineage, historical reconstruction, and governed retention.

**Synthetic seed:** Facts with effective dates distinct from recording dates; late-arriving source assertions; superseded relationships; correction/reversal chains; actor/source provenance; multiple temporal versions; retention schedule; and a legal-hold case.

**Required cases:** Backdated correction does not rewrite transaction history; queries distinguish what was valid at a time from what was known/recorded at a time; correction references prior assertion and reason; historical reconstruction is reproducible; retention and legal hold are explicit and auditable; domain audit and security audit remain distinguishable.

**Expected state:** Prior records remain reconstructable subject to approved retention/erasure rules; corrections create attributable history; no silent destructive overwrite.

**Evidence contract:** Valid-time and transaction-time query outputs; provenance chain; source/actor and policy versions; correction reason and supersession links; audit events; retention/hold decision and disposition evidence.

**Primary references:** ADR-006, ADR-001, ADR-005, ADR-009; TH-001–TH-024 and DM-035 candidate references.

### F-07 — Import, validation and reconciliation packages

**Purpose:** Validate staged ingestion, source authority, identity matching, layered validation, idempotency, and conflict reconciliation.

**Synthetic seed:** Immutable synthetic source package; versioned mappings and validation profiles; repeated delivery; stale and authoritative assertions; duplicate and ambiguous identity candidates; malformed records; valid and invalid records in one batch; and a dependency/atomicity group.

**Required cases:** Repeated package delivery is idempotent within its declared identity; source authority is explicit and does not imply blanket overwrite; validation findings are staged and attributable; ambiguous matches are not auto-merged; partial acceptance follows declared atomicity; conflicts are classified and resolved by governed policy; rejected records remain inspectable without unintended authoritative writes.

**Expected state:** Each source record has an explicit outcome; accepted changes are traceable to package/mapping/profile versions; retries do not duplicate domain effects; no unreported partial commit.

**Evidence contract:** Source package digest; mapping/profile versions; staging and validation findings; identity match decisions; per-record accepted/rejected/conflicted outcomes; commit/rollback boundary; idempotency key and reconciliation report.

**Primary references:** ADR-008, ADR-001, ADR-005, ADR-006, ADR-009; IM-001–IM-030 and DM-030–DM-034 candidate references.

### F-08 — Evidence objects and file-storage lifecycle

**Purpose:** Validate evidence identity, metadata, integrity, authorization, storage abstraction, availability, retention, and portability.

**Synthetic seed:** Valid, duplicate, missing, corrupted, oversized, unauthorized, unavailable, and restored synthetic evidence objects; metadata and content digests; versioned storage references; access policies; and a retention disposition.

**Required cases:** Evidence metadata and content identity are distinct; digest mismatch is detected; unauthorized access is denied; missing/unavailable storage does not fabricate successful retrieval; duplicate content does not silently erase distinct evidence records; retention and legal hold are respected; portability/export preserves integrity metadata.

**Expected state:** Evidence references remain attributable and versioned; failure modes are explicit; domain records do not claim an attachment was verified when retrieval or integrity check failed.

**Evidence contract:** Evidence ID/version; content digest and algorithm; metadata manifest; storage locator abstraction/version; authorization decision; retrieval/integrity result; restore/export verification; retention disposition and audit.

**Primary references:** ADR-009, ADR-005, ADR-006, ADR-010; EV-001–EV-030 and DM-036 candidate references.

### F-09 — Offline operations and conflict lifecycle

**Purpose:** Validate operation-based synchronization, device identity, idempotent retries, dependency ordering, authorization revalidation, conflicts, and disconnected transfer.

**Synthetic seed:** Multiple synthetic devices and users; queued operations with stable operation IDs; batch/dependency relationships; stale base versions; duplicate retries; revoked device; partial batch; conflicting topology edits; and an offline transfer package.

**Required cases:** Retry does not apply an operation twice; client time does not establish authoritative order; dependencies are explicit; server revalidates tenant membership and permissions; revoked device cannot mutate authoritative state; partial outcomes are explicit; conflict is not silently resolved by last-write-wins; air-gap package is authenticated and replay-safe under its contract.

**Expected state:** Every operation has a durable lifecycle and acknowledgement; conflicts and rejections remain inspectable; no unauthorized or duplicate authoritative effect.

**Evidence contract:** Device/operation/batch IDs; base versions; dependency graph; authorization context at sync; acknowledgements; per-operation result; conflict classification/resolution history; package digest and transfer/import audit.

**Primary references:** ADR-010, ADR-005, ADR-006, ADR-008, ADR-009; OS-001–OS-030 and DM-037–DM-039 candidate references.

### F-10 — Edition, module and entitlement states

**Purpose:** Validate deterministic capability evaluation and preserve core safeguards during grants, expiry, revocation, offline use, and downgrade.

**Synthetic seed:** Versioned capability catalogue; core and optional capabilities; compatible and incompatible edition/deployment profiles; tenant/deployment-scoped grants; expiry and revocation; signed offline grant; dependency chain; and downgrade with retained data/evidence.

**Required cases:** Entitlement is not authentication or authorization; core security/integrity safeguards cannot be disabled; capability dependencies are explicit; invalid/expired/revoked grants fail closed according to policy; offline verification uses declared trust/expiry rules; downgrade disables capability access without deleting customer data/history/evidence or bypassing export/retention requirements.

**Expected state:** Effective capability result is deterministic, inspectable, versioned, and scoped; denied capabilities do not leak data or bypass authorization; downgrade preserves governed records.

**Evidence contract:** Catalogue/grant/policy versions; signature verification result; tenant/deployment scope; effective capability explanation; expiry/revocation decision; access denial; downgrade before/after inventory and preservation/export proof.

**Primary references:** ADR-011, ADR-005, ADR-006, ADR-009, ADR-012; ENT-001–ENT-030 candidate references.

### F-11 — Persistence, spatial/graph workload and migration recovery

**Purpose:** Define a technology-neutral validation dataset for persistence constraints, spatial/graph behavior, migration safety, and backup/restore readiness.

**Synthetic seed:** Representative relational entities and relationships; tenant partitions; topology and spatial features; temporal/evidence references; deterministic volume tiers; schema/data version markers; migration interruption checkpoints; and consistent backup snapshots.

**Required cases:** Canonical relationships remain explicit and tenant-scoped; spatial indexes/graph projections do not become independent truth; derived projections can be rebuilt and expose freshness; migration follows reviewed expand–migrate–validate–contract stages; interrupted migration has a declared recovery path; destructive changes require verified backup/restore; major database upgrades remain separate; customer-controlled/offline upgrade artifacts are attributable.

**Expected state:** No migration silently loses or reinterprets authoritative records; restore verification proves integrity and usable recovery point; workload sizes and performance thresholds are declared before any benchmark.

**Evidence contract:** Dataset manifest and volume tier; schema/data version; migration plan and logs; pre/post integrity summaries; interruption/recovery records; backup manifest/digest; restore verification and recovery-point/time evidence; query/workload profile and declared thresholds.

**Primary references:** ADR-012, ADR-005–ADR-010; PM-001–PM-030 candidate references.

## 4. Cross-pack composition and isolation

- F-01 is the shared identity/tenant context provider; other packs may reference its synthetic tenant/organization IDs but must not duplicate or redefine its authority.
- F-02 and F-03 may compose for physical-to-optical tracing; neither geometry nor route membership may create optical or logical connectivity.
- F-04 may consume F-02/F-03 evidence but must retain independent logical circuit and allocation identities.
- F-05 may annotate assets from other packs; spatial edits must not mutate graph/optical relations.
- F-06 supplies temporal/provenance conventions to all packs; each pack must preserve its own domain records and event references.
- F-07 may import records from other packs through declared mappings; it must not bypass identity, tenant, temporal, or evidence controls.
- F-08 provides evidence references to all packs; evidence failure must remain visible and must not be converted into a successful validation outcome.
- F-09 synchronizes only declared operation types and references versioned records from other packs; it does not replicate database snapshots.
- F-10 gates optional capabilities over the same canonical fixture data; downgrade must not destroy it.
- F-11 composes representative records from the other packs for persistence/migration verification without changing their domain semantics.

Each run must use isolated fixture namespaces and a fresh manifest. Shared fixture references are immutable; tests that mutate state must use disposable copies with recorded lineage.

## 5. Acceptance and governance status

The contracts above are **Product Owner-approved pack-level specifications v1.0.0**, not instantiated fixture datasets or test evidence. The P0 scenario-scope approval is recorded separately in [G1 P0 Scenario Scope Approval](g1-p0-scenario-scope-approval.md). Before G1 can pass:
1. Product Owner reviews the fixture content, scope, and candidate scenario references.
2. Architecture/security review confirms cross-pack semantics and tenant boundaries.
3. Each P0 scenario receives explicit setup/action/expected outcome/negative behavior and exact fixture version.
4. Evidence retention, access, and reproducibility rules are approved.
5. Scenario approvals are recorded individually without expanding the existing ADR-003 approval boundary by implication.

**Not authorized:** fixture loading into a database, test implementation or execution, schema/SQL/migration work, performance benchmarking, security testing, customer-data ingestion, deployment, or release.
