# ADR-001 — Asset Identity, External Identifiers, Ownership and Lifecycle

**Status:** Accepted — Product Owner approval recorded  
**Scope:** Asset identity, external identifiers, duplicate resolution, merge/split, ownership and lifecycle semantics  
**Implementation status:** Not implemented; no schema, migrations or runtime behavior are claimed.

## 1. Context

AVERGEO Fiber must manage infrastructure assets across organizations, source systems, customers and deployment models. Records may be imported repeatedly, identifiers may change or be reused, ownership and operational responsibility may change, and duplicate representations may require resolution. Assets may also be physically replaced, aggregated or divided.

The architecture must preserve identity and history without confusing a real-world asset with external records; product identity with customer-visible identifiers; duplicate resolution with physical aggregation; ownership with operation, maintenance, custody or authorization; asset lifecycle with operational/construction/approval/data-quality states; or physical asset identity with logical circuit/service identity.

## 2. Decision principles

1. Identity remains stable independently of mutable business attributes.
2. Every external identifier has an explicit issuer, scheme and scope.
3. Ambiguous matches never trigger an automatic authoritative merge.
4. Merge/split preserves predecessor identities and lineage.
5. Ownership, operation, maintenance and custody remain distinct.
6. Lifecycle transitions are explicit, attributable and governed.
7. Customer-specific vocabularies are not universal product assumptions.
8. Accepted historical facts are not silently rewritten.
9. Imports are reconciled before authoritative changes are committed.
10. Identity semantics are independent of persistence and deployment technology.

## 3. Proposed architectural decisions

### D1 — Asset identity is distinct from identifiers

An Asset has one stable product identity, distinct from external identifiers, customer-visible numbers, manufacturer serial numbers, aliases, source-record identifiers, classification, geometry and descriptive attributes. Changing an identifier, geometry, classification or descriptive property does not by itself create a new Asset identity.

### D2 — Immutable internal product identity

Each managed Asset receives an opaque, stable internal product identifier. It is assigned once by an authorized identity mechanism; immutable for the identity's lifetime; never reassigned to another real-world asset; and does not encode organization, customer, asset type, geography, lifecycle state or business meaning.

It is not derived from an external identifier and remains resolvable after retirement, supersession, merge or split. The architecture requires uniqueness within the product identity authority but does not mandate UUID, ULID, a database sequence or another generation technology. Independent disconnected deployments must not be assumed to share a centralized allocator; cross-deployment identity reconciliation requires an explicit federation or identity-authority mechanism.

### D3 — External identifier namespaces

The previously approved uniqueness rule is retained: **Owning Organization + Source System**. Within that scope, an external identifier must not identify two simultaneously authoritative assets. Where a source system has multiple independent identifier domains, the namespace must additionally identify the applicable identifier scheme/domain.

The same value may legitimately exist under another owning organization or source system. An external identifier record conceptually retains its value, scheme, issuing source system, owning-organization namespace, validity where known, assignment/verification provenance, and status (current, historical, disputed or superseded).

External identifiers are not product identity. Their correction, replacement or retirement does not change internal Asset identity. Historical reuse by a source system is a temporal or source-data ambiguity, not proof of identity.

### D4 — Aliases and identity matching

Customer-visible aliases are distinct from internal and external identifiers. Alias uniqueness is governed by an explicitly declared scope, such as organization, asset class or another governed namespace.

Matching may use external identifiers, serial numbers, technical characteristics, source-record references, spatial evidence, ownership context, network relationships and supporting documents. No single universal matching attribute is assumed. Geometry or proximity may support candidate matching but cannot independently prove identity.

The system distinguishes confirmed match, probable match, ambiguous match, confirmed distinct assets and unresolved identity conflict. Ambiguous matches require authorized resolution; they cannot silently create or merge authoritative assets.

### D5 — Duplicate resolution and merge

A merge is an explicitly governed identity-resolution operation, not a generic update or deletion.

**Duplicate representations of the same real-world asset:** select one existing identity as survivor; mark the other identity/identities as superseded; preserve their identifiers and historical resolvability; record a merge-resolution operation; reconcile current references through explicit rules; and do not rewrite historical facts. The survivor is selected using documented authority, source reliability, evidence and reference impact—not merely age or recency.

**Physical aggregation of distinct assets:** this is not a duplicate merge. The resulting asset receives a new identity, and predecessor assets retain their identities and are linked through explicit aggregation/derivation lineage.

**Administrative grouping:** grouping assets under a site, facility, project or system never merges their identities.

### D6 — Split and decomposition

A split creates multiple successor identities only when evidence establishes that one identity represented multiple distinct real-world assets or that a physical asset has been divided into distinct successor assets.

Each successor receives its own identity. The predecessor remains identifiable and is linked through explicit split lineage. Identifiers, source references and historical relationships are preserved; the reason, authority, evidence and temporal context are recorded.

A split must not be confused with ordinary composition. For example, a cable's tubes, ribbons and fibers form a construction hierarchy under ADR-003; that hierarchy is not an Asset identity split.

### D7 — Explicit identity and succession lineage

Identity-succession lineage relationships must be typed and distinguish at least: Superseded by; Merged into; Split into; Replaced by; Derived from; and Aggregated into. These relationships describe identity resolution or succession and are not interchangeable; they do not imply physical connectivity or logical circuit continuity.

Structural relationships such as Part of / Contains describe composition, membership or physical containment between assets. They are not identity-succession lineage and must be modelled separately with domain-appropriate relationship types, cardinality and temporal rules. A structural relationship does not by itself mean that one asset identity succeeded, replaced or merged into another.

An identity-resolution operation records its identity, operation type, predecessor and successor/survivor identities, reason/evidence, responsible actor and approval authority, effective and recorded time where applicable, impact assessment and outcome.

### D8 — Ownership and organizational responsibility

The model distinguishes, where applicable: legal/recorded owner; economic owner where relevant; network operator; maintenance organization; custodian; responsible organization; and contractor/service provider. These roles may be held by different organizations concurrently. The owner is not assumed to be the operator or maintainer.

Ownership changes are explicit, preserve historical responsibility relationships, record effective/recorded time where required, retain evidence and approval, and do not change Asset identity.

An ownership change does not automatically change operator, maintainer, tenant, tenant membership, authorization scope or network connectivity. Cross-tenant ownership transfer and access migration remain subject to ADR-005; ownership data alone grants no access.

### D9 — Separate lifecycle and state dimensions

The architecture must not collapse these dimensions into one universal status: (1) Asset lifecycle phase; (2) operational state; (3) construction/representation maturity and acceptance; (4) physical/technical condition; (5) data-quality status; and (6) approval/workflow status.

A candidate lifecycle vocabulary may include Proposed, Planned, Commissioned and End of Life. These are illustrative lifecycle phases, not a mandatory universal state machine. Under Construction belongs to construction/representation maturity; In Service belongs to operational state. Neither is treated as a lifecycle phase merely because a workflow uses it as a status label. Lifecycle workflows are governed and versioned, and may vary by asset class, organization, jurisdiction and operational policy. Customer-specific legal or engineering rules are not hard-coded as universal product rules.

### D10 — Lifecycle transition governance

An authoritative transition is validated against the applicable lifecycle policy, identifies the prior and resulting state, records the applicable policy version, and is attributable to an actor or system identity. Reasons and evidence are retained where policy requires them.

Invalid transitions are rejected without partially changing authoritative state. Approval requirements and delegated authority are configured through governed workflow definitions.

A lifecycle transition does not silently create, remove or modify physical connectivity, resource allocation or logical circuit state. Retirement preserves identity, lineage and required history. Physical disposal and residual end-of-life obligations are distinct from marking an asset retired.

### D11 — Import, reconciliation and authoritative identity

External imports must not directly overwrite authoritative identity. The governed flow distinguishes source acquisition, namespace identification, validation, candidate matching, duplicate/conflict detection, authorized review, authoritative creation/update, and provenance/reconciliation recording.

Retries must not silently create duplicate assets. Conflicting or ambiguous records are reported for resolution. Detailed import protocol, idempotency, reconciliation and rollback belong to ADR-008.

### D12 — Deletion, retirement and historical preservation

An authoritative identity referenced by accepted domain relationships is not physically deleted merely to represent retirement, correction, merge, split or replacement.

Default domain behavior is to retire or supersede explicitly, preserve lineage and required historical references, and prevent retired/superseded identities from being mistaken for current operational assets.

This ADR does not establish universal retention periods or prohibit all deletion. Retention, legal hold, privacy-driven erasure, archival and temporal implementation belong to ADR-006 and applicable governance.

## 4. Cross-decision invariants

1. One product identity must not represent two distinct real-world assets at the same applicable time.
2. Multiple authoritative identities for one real-world asset require an explicit unresolved or historical identity-resolution explanation.
3. Internal product identity is immutable and never reused.
4. External identifiers are scoped, attributable and independent of product identity.
5. Ambiguous matching never triggers an automatic authoritative merge.
6. Merge/split preserves predecessor identity and lineage.
7. Physical aggregation and replacement do not reuse predecessor identities.
8. Ownership, operation, maintenance and custody are distinct.
9. Ownership transfer does not itself transfer tenant membership or access rights.
10. Lifecycle, operational, construction, approval and data-quality states remain distinct.
11. Retirement and supersession do not destructively erase required history.
12. Identity lineage does not imply physical connectivity or logical service continuity.
13. Authoritative identity-resolution operations are attributable and auditable.
14. Unknown or conflicting identity information remains explicitly unresolved.

## 5. Boundaries with related ADRs

| ADR | Boundary |
|---|---|
| ADR-002 | Defines physical graph, topology, routes, nodes, segments and installation. ADR-001 supplies identity/lineage, not graph connectivity. |
| ADR-003 | Defines cable construction, Fiber identity, endpoints, splicing and optical continuity. ADR-001 does not replace these semantics. |
| ADR-004 | Defines logical circuits, services, allocation, capacity and their lifecycle. Circuit/service identity is not automatically Asset identity. |
| ADR-005 | Defines tenant, organization, identity, authorization and security context. Ownership does not grant access or transfer tenant authority. |
| ADR-006 | Defines temporal history, provenance, correction, retention and historical reconstruction. ADR-001 requires preservation but does not prescribe temporal storage. |
| ADR-007 | Defines geometry, CRS, spatial authority and positional quality. Geometry supports matching but does not establish identity. |
| ADR-008 | Defines import, validation, reconciliation and authoritative ingestion. ADR-001 defines the identity rules those workflows must respect. |

## 6. Standards and reference alignment

- **ISO 55000:2024:** asset-management vocabulary, overview and principles, including asset life and organizational responsibility. It does not prescribe AVERGEO identifiers or merge/split algorithms.
- **ISO 55001:2024:** requirements for an asset-management system, including organizational governance and lifecycle-related management. It does not define a universal software state machine.
- **ISO 55013:2024:** guidance on managing data assets to support asset-management objectives. It does not define AVERGEO's canonical identity model.
- **ISO 8000-110:2021:** requirements for exchange messages containing master data, including syntax, semantic encoding and conformance to data specifications. Its scope is not internal master-data management or provenance.
- **ISO 8000-120:2016:** representation and exchange of provenance information for master data; it supplements ISO 8000-110 and does not define a complete master-data model.
- **W3C PROV-O:** a vocabulary for representing and exchanging provenance; it may inform interoperability, but does not mandate AVERGEO domain entities.
- **OGC MUDDI 1.0 (OGC 23-024):** an approved conceptual model for integrating underground datasets and deriving context-specific logical models. It is interoperability context, not a universal asset identity or lifecycle mandate.

These references support principles and interoperability direction. They do not mandate the exact AVERGEO domain model, identifier syntax, merge/split workflow, lifecycle vocabulary or persistence technology.

Official references:
- ISO 55000:2024 — https://www.iso.org/standard/83053.html
- ISO 55001:2024 — https://www.iso.org/standard/83054.html
- ISO 55013:2024 — https://www.iso.org/standard/82455.html
- ISO 8000-110:2021 — https://www.iso.org/standard/78501.html
- ISO 8000-120:2016 — https://www.iso.org/standard/62393.html
- W3C PROV-O — https://www.w3.org/TR/prov-o/
- OGC MUDDI 1.0 — https://docs.ogc.org/is/23-024/23-024.html

## 7. Consequences and trade-offs

**Benefits:** stable identity across source changes; controlled duplicate resolution; auditable merge/split; preserved history; explicit responsibility; configurable lifecycle; deployment-neutral semantics; improved interoperability.

**Trade-offs:** identity resolution requires evidence and governance; merge/split requires impact assessment; historical lineage increases query complexity; responsibility history requires explicit relationships; lifecycle configuration requires governance/versioning; disconnected deployments need a future federation strategy.

## 8. Proposed validation requirements (not executed)

| ID | Scenario | Expected result |
|---|---|---|
| ID-001 | Change an external identifier | Internal Asset identity is unchanged. |
| ID-002 | Same value under different source systems | Both valid namespaces are supported. |
| ID-003 | Same value under different owning organizations | No false duplicate solely from the value. |
| ID-004 | Ambiguous import match | Review required; no automatic merge. |
| ID-005 | Confirmed duplicate merge | One survivor; predecessor identity/history preserved. |
| ID-006 | Physical aggregation of distinct assets | New identity and explicit predecessor lineage. |
| ID-007 | Split an incorrectly aggregated identity | Successor identities and predecessor lineage preserved. |
| ID-008 | Physical replacement | New identity; predecessor remains historically resolvable. |
| ID-009 | Ownership transfer | Identity unchanged; ownership history preserved. |
| ID-010 | Ownership change without operator change | Operator relationship remains unchanged. |
| ID-011 | Cross-tenant ownership transfer | No implicit access or tenant transfer. |
| ID-012 | Invalid lifecycle transition | Rejected without partial authoritative change. |
| ID-013 | Retire an asset with historical relationships | History remains queryable subject to policy. |
| ID-014 | Re-import the same source record | No silent duplicate creation. |
| ID-015 | Reused external identifier over time | Temporal ambiguity is explicitly resolved. |
| ID-016 | Geometry changes | Identity does not change solely due to geometry. |
| ID-017 | Cable construction hierarchy | Tubes/ribbons/fibers do not cause accidental Asset merge/split. |
| ID-018 | Reference to a superseded identity | Original reference remains resolvable and traceable. |

These are proposed validation requirements, not executed tests or an approved acceptance catalogue.

## 9. Non-goals

This ADR does not define a physical database schema, ORM, identifier-generation technology, graph engine, complete temporal-history implementation, import/synchronization protocol, complete asset catalogue, legal retention periods, tenant authorization, optical connectivity or logical circuit identity. It does not authorize implementation, migrations or runtime testing.

## 10. Approval and closure

**Previously approved and retained:**
1. External identifier uniqueness scoped to owning organization plus source system.
2. Merge and split are permitted while preserving predecessor identities, historical traceability and lineage without rewriting historical facts.

**Approved by Product Owner on 2026-11-29:** D1–D12 and all fourteen cross-decision invariants, in addition to the two previously approved decisions above.

**Implementation/schema authorization:** Not granted.  
**Runtime validation:** Deferred; no validation requirements or tests are claimed as executed.  
**ADR status:** Accepted at architectural-design level; implementation/domain validation remains pending.

This approval accepts the architectural decisions and their stated boundaries. It does not approve ID-001–ID-018 as an acceptance-test catalogue, declare them executed, close implementation validation, or authorize implementation, schema changes, migrations or runtime testing.
