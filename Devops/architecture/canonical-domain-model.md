# AVERGEO Fiber — Canonical Domain Model

**Document status:** Proposed domain baseline (v0.1)  
**Branch:** `foundation/technical-baseline`  
**Scope:** Product-wide conceptual domain model; no physical database schema or implementation specification.  
**Implementation status:** Not implemented or runtime-verified.

## 1. Purpose and modelling rules

This document defines the product-owned concepts and relationships that should guide later logical data design, API contracts, validation rules, and architecture decisions.

The model is derived from the existing AVERGEO Fiber architecture foundation, DAT traceability work, and the static GIS/SQL extraction. The source SQL is treated as evidence of domain coverage and design risks—not as a schema to copy.

Rules:
- Model business concepts and invariants before tables, columns, ORM entities, or migrations.
- Keep physical infrastructure, network topology, logical services, and geographic context distinct but explicitly related.
- Use stable identities and explicit relationships; never infer optical connectivity from map geometry alone.
- Keep customer, jurisdiction, vendor, and project-specific vocabularies configurable and versioned.
- Preserve provenance, lifecycle history, and accountable changes for authoritative records.
- Use one domain core across Pro Local, Enterprise On-Premise/Air-Gapped, and Cloud Multi-Tenant.
- Do not treat proposals in this document as implemented capabilities.

## 2. Relationship to the architecture foundation

The following are existing architectural directions and remain constraints for this model:
- One shared product core and release line across the three deployment profiles.
- Modular monolith first, with explicit module boundaries and internal contracts.
- Separation of physical assets from logical connectivity.
- API-first integration and deployment-neutral domain logic.
- Tenant-aware Cloud design without forcing shared-database tenancy on Pro or Enterprise.
- Cross-cutting identity, authorization, audit, provenance, import/export, storage, observability, backup, and recovery.
- Offline field capability is a dedicated workflow requiring explicit synchronization and conflict semantics.

This document proposes domain concepts and invariants within those directions. It does not approve a database technology, tenancy storage strategy, graph engine, schema layout, or service decomposition.

## 3. Domain map and bounded capabilities

The initial conceptual model is organized into the following bounded capabilities. These are logical ownership boundaries inside the initial modular monolith, not separate deployment mandates.

| Capability | Owns | Must not become the source of truth for |
|---|---|---|
| Asset Registry | Identity, classification, lifecycle, ownership/context references | Optical connectivity or derived KPIs |
| Physical Network | Physical routes, network nodes/segments, containment, installed infrastructure | Logical service intent |
| Connectivity & Topology | Explicit physical connection relationships and traversable topology | Geographic proximity/intersection |
| Logical Network | Circuits/services, endpoints, physical-resource mappings | Physical asset geometry |
| Capacity & Allocation | Reservations, assignments, resource availability and calculation results | Unverified assumptions or duplicated allocation state |
| GIS & Spatial Reference | Geometry, CRS metadata, spatial operations and spatial quality | Network connectivity semantics |
| Data Governance | Source lineage, imports, validation, exceptions, reconciliation and correction | Domain-specific ownership of assets or circuits |
| Shared Platform | Identity, policy enforcement, tenant context, audit, files, jobs, notifications, configuration and observability | Product domain rules |

Optional capabilities remain separately scoped: incidents and work orders; projects and construction; field/mobile/offline; OTDR and optical measurements; analytics and forecasting; raster/imagery; 3D/digital-twin context.

## 4. Canonical domain concepts

### 4.1 Organization and tenancy context

**Concepts**
- **Tenant:** isolation and commercial/operational boundary for Cloud.
- **Organization:** real-world operating or owning organization represented within an installation or tenant.
- **Organizational Unit:** optional hierarchy used for responsibility, access scope, or reporting.
- **Party / External Organization:** a customer, contractor, operator, supplier, or other external participant where a use case requires it.

**Relationships**
- A Cloud tenant contains or governs one or more organizations according to the selected product policy.
- A Pro installation normally operates in one organization context.
- An Enterprise installation may represent multiple organizational units and, if required, multiple organizations within a customer-controlled boundary.
- Assets may have an owner, operator, maintainer, or responsible organization; these roles are distinct relationships, not interchangeable text labels.

Tenant context is security-critical. It must be resolved from trusted authentication/session context and enforced server-side. A client-supplied tenant identifier is never sufficient authority.

### 4.2 Asset identity and lifecycle

**Asset** is the stable identity of a managed physical or logical resource. It is an abstract domain concept; specialized asset types add their own semantics.

Candidate asset specializations include sites, facilities, poles, ducts, chambers, handholes, routes, cables, equipment, closures, racks, and other network infrastructure.

Each managed asset may have:
- A stable product identifier.
- A customer-visible identifier or alias, unique only within a declared scope.
- A type/classification reference from a versioned catalogue.
- A lifecycle state and permitted transition history.
- Ownership, operation, maintenance, and organizational responsibility links.
- Parent/child or containment relationships where physically meaningful.
- One or more spatial representations, each with an explicit purpose and CRS.
- Source/provenance and quality metadata.
- Effective time and recorded time where temporal reconstruction is required.

**Lifecycle model (proposed, configurable where workflow policy varies):**
- Draft / Proposed
- Designed
- Approved
- Under Construction
- As-Built / Accepted
- In Service
- Suspended / Out of Service
- Retired

This is a candidate state vocabulary, not a universal mandatory workflow. Legal, engineering, and customer approval rules must be configured through governed workflow definitions. State transitions must be explicit and attributable. Retirement must not erase historical relationships or evidence.

### 4.3 Physical network graph

The physical network is represented as an explicit graph, separate from its GIS rendering.

**Concepts**
- **Network Node:** a physical or logical-topological connection point with a defined node type and connection rules.
- **Network Segment:** a traversable physical link between two explicit endpoints.
- **Route:** a route/alignment or ordered spatial path used to describe where infrastructure is installed or planned.
- **Cable:** an identifiable physical cable asset with construction and capacity characteristics.
- **Containment:** a typed relationship describing how infrastructure is housed or carried (for example, cable within duct, subduct, tray, or other supported pathway).
- **Cable Element:** a constituent resource such as tube, fiber, or core, where relevant to the cable design.
- **Equipment / Port:** equipment and its typed connection interfaces.
- **Joint / Closure / Splice Location:** physical location or enclosure in which connection operations may occur.

A segment connects two explicit nodes. Geometry may describe the segment's geographic path, but geometry intersection, overlap, or proximity does not create a graph connection.

A route may contain ordered segments; one physical cable may be associated with one or more route/segment portions according to an explicit installation model. The exact cardinalities and treatment of branching, slack, split routes, and shared pathways require ADRs.

### 4.4 Cable structure and containment

A cable is a physical asset. Its internal resources are modelled explicitly according to supported cable constructions.

Candidate hierarchy:
- Cable
  - Tube / sub-unit (optional, construction-dependent)
    - Fiber / optical strand
      - Core or other sub-resource only where technically meaningful

The model must not assume every cable uses tubes or that all vendors use identical construction terminology. Cable construction is described by a versioned technical specification or catalogue reference.

Containment is a typed, traceable relationship with valid source and target types. It must support changes over time and avoid ungoverned free-text nesting.

### 4.5 Connectivity and topology

**Connectivity** represents explicit physical joining or termination relationships.

Candidate concepts:
- **Connection Point:** a port, fiber end, terminal, or other typed endpoint.
- **Splice:** a governed connection operation between compatible fiber endpoints.
- **Termination:** a connection of a resource to a port or terminal.
- **Cross-Connection:** an explicit connection between supported endpoint types.
- **Topology Relationship:** a traversable relationship with directionality and compatibility rules where applicable.

Connectivity records must reference valid endpoint identities and enforce endpoint-type compatibility. Polymorphic endpoint designs must still preserve referential integrity through an approved mechanism.

A connectivity change is a domain event with actor, time, source, and (where applicable) approval/evidence. Historical topology must be reconstructable for a stated effective time when the business requires it.

### 4.6 Logical network, circuits, and services

**Logical Circuit / Service** represents a logical network path or service independent of the physical assets that carry it.

Candidate concepts:
- **Circuit / Service:** stable logical identity, classification, lifecycle, and service attributes.
- **Endpoint:** a typed origin, destination, customer demarcation, equipment port, or other defined termination.
- **Path Definition:** ordered logical traversal requirements or path representation.
- **Resource Assignment:** explicit association between a logical circuit/service and physical network resources.
- **Protection / Diversity Relationship:** optional association describing primary/backup or diverse paths.

A circuit's physical realization is represented through explicit, versioned mappings to physical resources and connectivity relationships. It is not stored as an unverified label on a fiber alone.

The model must distinguish:
- Requested or designed path.
- Approved/assigned path.
- Currently operational path.
- Historical path for a prior effective period.

The rules for partial circuits, shared resources, protection paths, multi-segment services, and service endpoints require focused domain decisions.

### 4.7 Capacity and allocation

Capacity is derived from authoritative resource state and explicit topology, not maintained as an independent mutable truth in multiple places.

Candidate resource states:
- Available
- Reserved
- Allocated
- Defective / Unusable
- Retired

The exact state machine and whether states apply to a whole asset, cable element, fiber, port, duct, or another resource must be defined per resource type.

**Proposed invariants**
1. Every allocation references an existing compatible resource and a valid owning/requesting context.
2. A resource cannot have conflicting active exclusive allocations.
3. Reservation and allocation are distinct states with explicit transition rules.
4. Reserved capacity is excluded from allocatable capacity according to a versioned policy.
5. Defective, blocked, retired, or otherwise unusable resources are excluded.
6. A capacity result is valid only when a valid end-to-end path exists under the requested constraints.
7. Path validation must verify every segment and connection transition; counting free fibers independently on each cable is not proof of end-to-end continuity.
8. No-path, incomplete-topology, unknown-capacity, and invalid-data outcomes must be explicit—not converted into a positive capacity result.
9. Derived capacity results record calculation time, input scope/version, policy version, and diagnostics sufficient for reproducibility.

No capacity formula, reserve percentage, engineering threshold, or optical limit is fixed by this conceptual model. Such values belong to versioned engineering/configuration profiles with provenance and approval.

### 4.8 GIS and spatial representation

Spatial data supports location, visualization, measurement, and spatial analysis. It is not the network topology authority.

**Concepts**
- **Spatial Feature:** a geometry associated with an asset or contextual entity.
- **Geometry Representation:** geometry with purpose (surveyed, design, as-built, generalized, etc.), dimensionality, and validity status.
- **CRS Definition:** coordinate reference system identifier and supporting metadata.
- **Transformation Record:** source CRS, target CRS, operation/version, and provenance where transformation traceability is needed.
- **Positional Quality:** accuracy/precision metadata, capture method, and quality status.
- **Spatial Dataset:** a governed collection of features with source, licence/rights, temporal coverage, CRS, and quality metadata.

An asset may have multiple geometry representations over time or for different purposes. The authoritative geometry policy is defined by asset type and workflow, not assumed globally.

The product must not hard-code one SRID for every dataset. CRS acceptance, transformation, dimensionality, precision, and geometry validation require explicit policy. Raster/imagery storage and processing are optional capabilities, not implied by a vector spatial model.

### 4.9 Data governance and provenance

**Concepts**
- **Source Dataset:** imported or externally maintained data source, with source identity, licence/rights, version, and capture time.
- **Import Job:** a controlled import attempt with mapping, validation, preview, execution, and outcome.
- **Validation Profile:** versioned rules for a declared data scope.
- **Validation Finding:** a specific error, warning, or informational result tied to source/record/rule.
- **Reconciliation Operation:** controlled resolution of differences between incoming and authoritative data.
- **Correction / Review / Approval:** governed actions with actor, reason, timestamp, and evidence where required.
- **Provenance Record:** lineage describing where a value or record originated and how it was transformed or approved.

Imports must support preview, coordinate handling, mapping, duplicate detection, validation, controlled commit, and reconciliation. Failed imports must not partially corrupt authoritative state. Retry and idempotency behavior must be designed.

Data quality is multi-dimensional: attribute validity, geometry quality, physical topology, logical connectivity, and business-rule compliance are distinct validation scopes.

### 4.10 Audit, temporal history, and evidence

The model distinguishes:
- **Business history:** domain changes and lifecycle transitions.
- **Audit event:** who performed or attempted an action, what scope was affected, when it occurred, and the result.
- **Provenance:** source and derivation of data.
- **Evidence:** files, measurements, photographs, documents, or approvals supporting a business action.

Critical changes must be attributable to a trusted actor and preserve before/after or equivalent change context. Actor identity must not rely on an unsafe database function-owner identity or unchecked session variables.

Where temporal reconstruction is required, distinguish:
- **Valid time:** when the fact is true in the real/business world.
- **Transaction time:** when the system recorded the fact.

Retention, immutability, correction, deletion, and legal-hold behavior require governance and security decisions. Audit events and business history are related but are not interchangeable.

## 5. Cross-domain relationships

The following high-level relationships are proposed; exact cardinalities are intentionally deferred where they depend on engineering rules.

| From | Relationship | To | Rule |
|---|---|---|---|
| Organization | owns / operates / maintains | Asset | Separate role-specific relationships |
| Asset | classified by | Asset Type | Versioned reference catalogue |
| Asset | contains / is contained by | Asset or Cable Element | Typed, valid containment only |
| Route | is composed of | Network Segment | Ordered membership where traversal requires it |
| Network Segment | connects | Network Node | Explicit endpoints |
| Cable | occupies / follows | Route or Segment | Explicit installation association |
| Cable | contains | Tube / Fiber / Element | Construction-dependent hierarchy |
| Fiber endpoint | connected by | Splice / Termination | Compatible endpoint types |
| Equipment | exposes | Port | Port type and compatibility rules |
| Circuit / Service | terminates at | Endpoint | Typed logical endpoint |
| Circuit / Service | assigned to | Physical Resource | Explicit, versioned assignment |
| Allocation | reserves / consumes | Capacity Resource | Enforced exclusivity and lifecycle |
| Asset | has | Spatial Feature | Geometry purpose and CRS are explicit |
| Import Job | creates / updates / proposes | Domain Record | Governed commit and provenance |
| Validation Finding | concerns | Domain Record / Dataset | Rule and profile version retained |
| Audit Event | records | Actor and Domain Action | Trusted actor attribution |
| Evidence | supports | Asset / Work / Approval | Access-controlled file reference |

## 6. Domain invariants

These invariants should become executable acceptance rules only after their detailed semantics are approved.

### Identity and ownership
- Product identifiers are stable and never reused for a different real-world entity.
- Customer-visible identifiers are scoped and may change without changing product identity.
- Ownership, operation, maintenance, and responsibility are distinct roles.
- Tenant/organization scope is derived from trusted context and enforced for all applicable access paths.

### Physical network and topology
- Every traversable segment has valid explicit endpoints.
- Every connection references valid compatible endpoints.
- Spatial intersection does not imply a connection.
- Containment relationships obey type and lifecycle constraints.
- Retired assets remain available to historical reconstruction where retention policy requires it.

### Logical mapping and capacity
- Logical-to-physical assignments are explicit and versioned.
- There is one authoritative representation of active allocation; any denormalized representation is derived and reconciled.
- A valid capacity result requires a valid end-to-end path and compatible resources throughout.
- Unknown or incomplete information is not silently interpreted as available capacity.

### Spatial and data governance
- Every geometry has an identified CRS and declared purpose.
- Transformations preserve source and operation provenance where required.
- Imports are validated and reconciled before authoritative commit.
- Corrections and approvals retain actor, reason, and temporal context.

### Security and audit
- Authorization is enforced server-side at every protected operation and data boundary.
- Tenant isolation covers APIs, queries, exports, files, background jobs, search, caches, and analytics.
- Audit actor identity is trustworthy and privileged actions are attributable.
- Edition entitlements affect access through server-side policy, not UI visibility alone.

## 7. Optional modules and extension boundaries

These modules may reference core concepts but must not redefine core ownership:

| Optional module | Core references | Separate concerns |
|---|---|---|
| Incidents & Work Orders | Assets, circuits, organizations, evidence | Severity, assignment, SLA, workflow and resolution |
| Projects & Construction | Assets, routes, quantities, lifecycle | Project phases, budgets, contractors, progress and acceptance |
| Field / Mobile / Offline | Assigned assets, tasks, evidence, user/device identity | Local queues, operation IDs, sync batches, retries and conflict resolution |
| OTDR / Optical | Fibers, circuits, measurement points | Instrument adapters, traces, test profiles, thresholds and interpretation |
| Analytics & Forecasting | Governed domain facts and history | KPI contracts, snapshots, scenarios, forecasts and heatmaps |
| Raster / Imagery | Spatial datasets and features | Catalogue, object storage, tiling, processing and licence constraints |
| 3D / Digital Twin | Assets, spatial features, contextual geography | 3D representations, buildings, scenes and synchronization |

Optional modules must be independently scoped, versioned, and edition-gated where commercially appropriate. Their absence must not compromise the integrity of the core network model.

## 8. Deployment-profile implications

The domain semantics remain the same across all profiles.

- **Pro Local:** normally one organization and one installation boundary; no mandatory tenant infrastructure.
- **Enterprise On-Premise / Air-Gapped:** customer-controlled infrastructure, configurable organizational hierarchy, local identity/integration/storage adapters, and offline distribution of approved reference/configuration packages.
- **Cloud Multi-Tenant:** tenant-aware domain context and strict isolation enforced across every applicable operation.

The model must not embed cloud-provider services, local filesystem paths, a specific identity provider, or a specific orchestration platform. Persistence and infrastructure choices belong behind platform contracts and deployment decisions.

## 9. Open decisions requiring ADRs

The following are deliberately unresolved:

1. Asset identity, external identifiers, alias scope, and merge/split handling.
2. Asset type catalogue governance and extensible attributes.
3. Lifecycle state machine, valid-time semantics, approvals, and retirement policy.
4. Physical graph semantics: nodes, segments, route composition, branching, and cable-to-segment cardinality.
5. Cable construction hierarchy and supported containment types.
6. Splice, termination, port, and cross-connection compatibility rules.
7. Logical circuit/service model, endpoints, protection/diversity, and path versioning.
8. Canonical allocation ownership and resource exclusivity semantics.
9. Capacity calculation contract, reserve policy, incomplete-data behavior, and reproducibility.
10. Tenant and organization isolation strategy across Pro, Enterprise, and Cloud.
11. Authorization model and trusted actor propagation into audit.
12. Temporal history, correction, retention, deletion, and legal-hold rules.
13. CRS registry, accepted transformations, geometry authority, and positional quality.
14. Import idempotency, reconciliation, partial failure, and rollback behavior.
15. Offline synchronization protocol, conflict classes, and authoritative merge policy.
16. File/evidence storage abstraction, integrity, retention, and access control.
17. Optional module boundaries, edition entitlements, and API contracts.
18. Supported database/spatial/graph capabilities and migration/versioning strategy.

ADR sequencing should prioritize identity/lifecycle, physical graph and connectivity, logical mapping/allocation, tenant/security/audit, and spatial/data governance before implementation.

## 10. Relationship to source review and known risks

The static SQL extraction is a domain-coverage input only. It highlighted risks that this model intentionally addresses:
- Duplicate mutable representations of circuit/fiber allocation.
- Capacity calculations that may accept empty paths or fail to prove end-to-end continuity.
- Incomplete tenant/RLS coverage and unsafe assumptions about session context and audit actors.
- Incomplete temporal history and non-reproducible KPI calculations.
- Polymorphic relationships without guaranteed referential integrity.
- Incomplete offline synchronization semantics.
- Missing CRS governance and storage abstraction.

No source table, function, trigger, view, seed record, local role, local threshold, customer identifier, or infrastructure path is adopted as a canonical product design. The raw SQL review source remains unchanged.

## 11. Evidence and status

| Item | Status |
|---|---|
| Shared core and three deployment profiles | Existing architectural direction |
| Modular monolith first | Existing architectural direction |
| Conceptual entities and relationships in this document | Proposed domain model |
| Domain invariants in this document | Proposed; require detailed acceptance definitions |
| ADRs listed above | Open |
| Physical database schema / migrations | Not specified |
| Application code implementing this model | Not established |
| Runtime, security, performance, and synchronization verification | Not performed |

## 12. Exit criteria for the next design stage

Before producing a logical data model or implementation schema:
- Review and approve the core entity boundaries and relationship semantics.
- Resolve the highest-risk ADRs for physical topology, connectivity, allocation, tenancy, and audit.
- Define representative end-to-end domain scenarios and expected outcomes.
- Define validation fixtures for no-path, disconnected splice, conflicting allocation, invalid containment, cross-tenant access, and CRS transformation.
- Trace each accepted domain capability to its source/requirement and identify whether it is core, optional, platform, deployment-specific, or customer-configurable.

**Next deliverable:** a prioritized ADR set and scenario-based domain validation catalogue. No SQL, migrations, or application code should be generated before these decisions are reviewed.
