# AVERGEO Fiber — Canonical Domain Model

**Document status:** Proposed domain baseline (v0.1)  
**Baseline branch:** `main` (current documentation baseline).  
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

**Accepted architectural authority — ADR-005:** Tenant context is security-critical. Where a tenant boundary applies, it must be resolved from trusted server-side identity and membership context and enforced on every applicable access path. A client-supplied tenant identifier alone is never sufficient authority. ADR-005 D1–D14 are accepted at architectural-design level; detailed implementation, schema design, and runtime validation remain deferred and unauthorized.

### 4.2 Asset identity and lifecycle

**Asset** is the canonical identity of a managed real-world resource within the product domain. The concept may cover physical infrastructure and other explicitly governed asset classes, but it does not absorb logical Circuit or Service identity, which remain distinct under ADR-004.

Each managed Asset has one stable product identity, distinct from external identifiers, aliases, source-system record identifiers, classification, geometry and descriptive attributes.

Candidate asset specializations include sites, facilities, poles, ducts, chambers, handholes, routes, cables, equipment, closures, racks and other managed infrastructure. The exact catalogue remains governed separately.

Each managed Asset may have:
- An opaque, immutable product identifier that is never reassigned.
- External identifiers in explicit namespaces, including owning organization and source system.
- Customer-visible aliases with declared uniqueness scope.
- A type/classification reference from a governed catalogue.
- Separate lifecycle, operational, condition, construction/representation, approval and data-quality states.
- Explicit ownership, operation, maintenance, custody and organizational responsibility relationships.
- Explicitly typed structural relationships (such as parent/child, part-of or containment) and identity-succession relationships (such as aggregation, replacement or derivation), kept semantically distinct and used only where physically/domain appropriate.
- One or more spatial representations, each with an explicit purpose and CRS.
- Source/provenance and quality metadata.
- Effective time and recorded time where temporal reconstruction is required.

**Identity resolution:** Matching uses scoped identifiers and governed evidence. Geometry or proximity may support a candidate but never independently proves identity. Ambiguous matches require authorized resolution and must not silently create or merge authoritative assets.

**Merge and split:** A duplicate merge is permitted only when records are established to represent the same real-world asset; one existing identity survives and predecessor identities remain traceable. Physical aggregation of distinct assets and physical replacement are not duplicate merges: the resulting asset receives a new identity and explicit lineage. A split creates distinct successor identities while preserving the predecessor. Administrative grouping does not merge identities. Cable construction hierarchy is governed by ADR-003, not by Asset identity split semantics.

**Ownership:** Owner, operator, maintainer, custodian and responsible organization are distinct roles. Ownership change does not change product identity, tenant membership, authorization scope, operator or physical connectivity by implication. Access and cross-tenant transfer are governed by ADR-005.

**Lifecycle:** Lifecycle is not one universal status field. It is distinct from operational state, construction/As-Built acceptance, condition, data quality and approval status. Construction maturity (for example, Under Construction) and operational state (for example, In Service) must not be relabelled as lifecycle phases merely because they appear in workflow status fields. Lifecycle vocabularies and transitions are governed/versioned and may vary by asset class and organization. Retirement preserves identity and required history; temporal storage, retention and deletion rules belong to ADR-006.

The detailed decisions and proposed validation requirements are maintained in [ADR-001](decisions/adr-001-asset-identity-ownership-lifecycle.md).
### 4.3 Physical network graph

The physical network is represented as an explicit graph, separate from its GIS rendering and from optical fiber continuity.

**Core concepts**
- **Network Node:** a stable graph entity with governed node classification and connection policy. Endpoint and junction are primarily topological roles derived from graph relationships; they are not mandatory universal node subtypes.
- **Network Segment:** an independently identified graph edge connecting exactly two explicit Network Nodes within a network representation/version.
- **Route / Route Geometry:** geographic or engineering alignment information. A route may organize ordered segments and alternatives but does not create graph connectivity.
- **Network Path:** an ordered, continuous traversal of connected Network Segments between defined endpoint nodes; it has no implicit internal branch.
- **Route Group:** organizes related paths, alternatives, parallel routes, and loop/ring arrangements without asserting installation, connectivity, or service activation.
- **CableSegmentInstallation:** an independently identified association describing a cable's ordered traversal of a Network Segment in a specific representation/version, including orientation relative to the segment's from/to nodes.
- **Physical Containment:** a separate typed relationship describing placement inside a duct, subduct, tray, or other pathway/container.

A segment connects two explicit nodes. Geometry intersection, overlap, coordinate coincidence, shared route alignment, shared containment, or shared cable membership does not create graph connectivity. A Network Segment is not itself a duct or other physical container.

A cable may traverse multiple consecutive segments, and a segment may be traversed by multiple cables, subject to physical compatibility and capacity rules. The CableSegmentInstallation association preserves sequence and traversal orientation. Cable traversal and physical containment are separate relationships.

Design, Construction, and accepted As-Built are distinct, versioned representations with lineage. Operational tracing and maintenance use the latest applicable accepted As-Built representation within its accepted scope. These representation states do not themselves imply logical service activation.

### 4.4 Cable structure and containment

A Cable is an independently identified physical asset. Its actual internal construction is represented according to its construction specification; no universal hierarchy is imposed.

**Construction concepts**
- **Cable Construction Specification:** a versioned technical/catalogue definition describing a construction family, expected constituent levels, identification rules, and applicable technical characteristics.
- **Cable Construction Instance:** the actual constituent structure recorded for one physical cable and tied to the applicable specification/version. It records what is present in that cable rather than assuming the catalogue template proves the installed structure.
- **Cable Sub-unit:** a typed, construction-dependent organizational element such as Tube, Ribbon, Bundle, Micro-module, or Slotted Core. Not every cable has every level, and some constructions may enumerate fibers directly under the cable or another valid parent.
- **Fiber:** an independently identifiable optical transmission resource belonging to one cable and its actual construction context.
- **FiberEnd:** the two individually identifiable physical ends of a Fiber, conventionally labelled A-end and B-end for orientation. A/B does not imply a universal geographic direction.
- **Fiber Identification Scheme:** a versioned scheme governing colour, numbering, sequence, ribbon position, and other identification attributes. These attributes do not replace stable Fiber identity.
- **Core or other sub-resource:** introduced only where the relevant cable technology gives it a distinct technical meaning; it is not a mandatory level below every Fiber.

**Construction relationships**
- A Cable may have one applicable Cable Construction Specification version and one recorded Cable Construction Instance for a given representation/version; changes to the actual structure are versioned rather than silently overwritten.
- A Cable Construction Instance organizes zero or more typed Cable Sub-units and/or Fibers according to the declared construction.
- A Cable Sub-unit may contain lower-level sub-units or Fibers where that hierarchy is valid for the construction specification.
- Each Fiber belongs to exactly one owning Cable within the applicable construction instance. Its optional organizational ancestry (for example, tube and ribbon) is determined by the actual construction, not by a universal fixed path.
- A Ribbon or Bundle groups constituent Fibers; it is not itself a Fiber and does not form one optical continuity resource.
- A Fiber has exactly two identified ends in this model. Fiber identity is stable and independent of colour, number, ribbon membership, sequence, or physical position; changing any such identification attribute must not create a new Fiber identity. FiberEnd identity likewise remains stable when its associated identification metadata is corrected under governed history.

**Containment remains separate**
Physical Containment is a typed, traceable, time-aware relationship between supported physical resources and pathway/container assets. It is not the Cable-to-sub-unit construction hierarchy and is not the CableSegmentInstallation relationship. A cable traversing a segment does not prove which duct it occupies; containment does not prove graph traversal or optical continuity.

### 4.5 Physical connectivity, endpoints, and optical continuity

This capability owns explicit physical connection semantics and optical continuity tracing. It does not own GIS proximity, physical network segment topology, logical circuit allocation, or service activation.

#### 4.5.1 Endpoint identity and typing

- **ConnectionPoint:** the canonical conceptual abstraction for an identifiable physical connection endpoint. It must be backed by an explicit, referentially enforceable endpoint identity/type mechanism; unconstrained polymorphic references are not permitted.
- **FiberEnd:** a ConnectionPoint subtype/role identifying one end of one Fiber.
- **EquipmentPort:** a ConnectionPoint exposed by identifiable active equipment, such as an OLT or other active transmission device.
- **PassivePanelPort:** a ConnectionPoint exposed by an independently identified passive termination/distribution panel, such as an ODF or patch panel.
- **PassiveComponentPort:** a ConnectionPoint exposed by a separately identified passive optical component, such as a splitter, coupler, or WDM device.

These endpoint kinds are distinct: an ODF/patch-panel port is not an active EquipmentPort and is not a splitter/component port. Each is owned by its corresponding identified asset/component and governed by its own interface and compatibility rules.
- Additional endpoint kinds may be introduced where a real technology requires them, through governed domain extension and compatibility rules.

A ConnectionPoint's identity is distinct from its connector/interface specification. Connector family, form factor, polish, optical mode, wavelength range, and other technical characteristics are typed attributes or catalogue references, not endpoint identities.

#### 4.5.2 Physical connection and operation concepts

- **Splice:** one explicit physical optical join between exactly two compatible FiberEnds. It is a pairwise relationship, not an unrestricted multi-endpoint operation.
- **SpliceOperation:** a separately identified field operation grouping one or more individual Splice relationships performed as one work activity. Ribbon mass-splicing is represented as one operation containing multiple pairwise splices.
- **FiberTermination:** an explicit relationship recording that a FiberEnd is prepared/terminated with a defined connector or termination interface. It does not itself assert that the connector is mated to another interface; that physical continuity is represented separately.
- **ConnectorInterface:** the connectorized interface associated with a FiberEnd, EquipmentPort, PassivePanelPort, PassiveComponentPort, or patch-cord end, described by a governed connector specification.
- **MatedConnection:** an explicit physical mating between two compatible ConnectorInterfaces, directly or through an identified adapter/coupler where applicable. It is not a splice and is not inferred from shared panel, rack, enclosure, or location.
- **Patch Cord:** a Cable specialization intended for patching, with its own identity, construction, constituent fiber resource(s), and connectorized ends.
- **Patch Connection:** an identifiable patching arrangement/work record that groups the two explicit end-to-end MatedConnections made by an identified Patch Cord. It is not a third physical connection edge and must not duplicate either endpoint mating in continuity tracing.
- **Cross-Connection:** an explicitly recorded logical/operational grouping of the physical connection elements that realize a cross-connect between identified compatible interfaces/endpoints. It does not replace or duplicate the underlying Splice, FiberTermination, MatedConnection, or Patch Cord relationships and is not inferred from co-location.
- **Connection Change Record:** attributable history for establishing, removing, replacing, reversing, or correcting a physical connection, preserving effective-time and recorded-time context where required.

These concepts have distinct semantics. A physical workflow may create related records together, but a Splice, Termination, MatedConnection, PatchConnection, and logical circuit assignment are not interchangeable labels for one generic connection.

#### 4.5.3 Passive optical components

- **Passive Optical Component:** an independently identified component such as a splitter, coupler, WDM device, or other passive optical element, with a technical specification and lifecycle.
- **PassiveComponentPort:** a typed endpoint exposed by that component.
- **Internal Optical Path:** a versioned, specification-governed representation of optical transfer between the component's ports, including supported one-to-many, many-to-one, or many-to-many behavior where technically applicable.

A passive component is not modelled as a Splice. Optical tracing may enter and leave the component only through valid ports and its specified Internal Optical Paths. The model must not assume that every pair of ports is optically connected. Active equipment behavior is governed by its equipment and logical-network semantics; it is not automatically represented as a fixed passive internal path.

#### 4.5.4 Optical measurements and evidence

- **Optical Measurement / Test Record:** a separately identified record of a test or inspection such as continuity, polarity, insertion-loss/OLTS, OTDR, connector inspection, or another applicable method.
- A measurement references its tested resource/path/connection and the relevant representation/version and records method, result, time, scope, and instrument/calibration information where applicable.
- Evidence such as trace files, reports, photographs, and field records is linked through the shared Evidence capability with provenance and access control; binary files are not embedded in connection relationships.
- A test result does not create, repair, or imply a physical connection. Test requirements and acceptance limits are selected by applicable technology, project specification, and workflow profile, not by one universal product-wide threshold.

#### 4.5.5 Connectivity and tracing invariants

- Every physical connection references existing, explicitly identified endpoint records and passes governed endpoint/technology compatibility checks.
- A Splice connects exactly two compatible FiberEnds. A SpliceOperation may group multiple Splices but does not change their pairwise semantics.
- Fiber continuity follows Fiber identity and FiberEnds, explicit Splices, MatedConnections between connectorized interfaces, the Patch Cord's own internal fiber continuity, and valid versioned Internal Optical Paths through passive components. FiberTermination records connectorized preparation only; it is not a continuity edge. PatchConnection and Cross-Connection are grouping/work records and are not traversed as physical edges.
- Geometry, co-location, cable membership, shared ducts, shared Network Segments, and shared enclosures do not establish optical continuity.
- Re-splice, reconnection, reversal, and replacement preserve prior connection history; historical traces resolve according to the selected effective time and representation/version.
- A FiberEnd may have at most one active physical joining/termination state at a time: it cannot simultaneously participate in an active Splice and an active FiberTermination. FiberTermination records preparation of the end, not a mating edge. Re-termination or re-splicing requires the prior relationship to be closed/superseded with history preserved.
- Connector mating is represented after/through a connectorized interface; it does not create a second termination on the FiberEnd. A mated interface must satisfy the applicable connector/interface compatibility profile.
- Occupancy and cardinality rules for EquipmentPort, PassivePanelPort, and PassiveComponentPort are endpoint-type and technology-profile governed; no universal one-connection rule is imposed on every port.
- Physical continuity is separate from logical circuit assignment, allocation, and service activation, which remain in the Logical Network and Capacity & Allocation capabilities.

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

The following relationships express the approved conceptual boundaries. Cardinalities and endpoint-specific constraints not explicitly stated remain subject to technology profiles and later detailed validation.

| From | Relationship | To | Rule |
|---|---|---|---|
| Organization | owns / operates / maintains | Asset | Separate role-specific relationships |
| Asset | classified by | Asset Type | Versioned reference catalogue |
| Asset | contains / is contained by | Asset or Cable Element | Typed physical containment only |
| Route | organizes / is represented by | Network Segment / Route Geometry | Ordered membership where traversal requires it; geometry does not create connectivity |
| Network Segment | connects | Network Node | Exactly two explicit endpoints in a network representation/version |
| Network Path | traverses | Network Segment | Ordered continuous graph traversal without implicit internal branches |
| Route Group | groups | Network Path / Route Alternative | Organizational grouping; no implied installation or service |
| Cable | traverses | Network Segment | Through CableSegmentInstallation, with representation/version, sequence, and orientation |
| Cable | has construction defined by | Cable Construction Specification | Versioned technical/catalogue reference |
| Cable | has actual structure recorded by | Cable Construction Instance | Actual constituent structure, not inferred solely from catalogue |
| Cable Construction Instance | organizes | Cable Sub-unit / Fiber | Construction-dependent hierarchy; direct Fiber membership permitted |
| Cable Sub-unit | contains / groups | Cable Sub-unit / Fiber | Only where valid under the construction specification |
| Fiber | has two ends | FiberEnd | Stable A-end and B-end identities |
| FiberEnd | is a | ConnectionPoint | Explicit typed endpoint identity |
| Active Equipment | exposes | EquipmentPort | Typed active-equipment interface with governed compatibility and occupancy |
| Passive Panel / ODF / Patch Panel | exposes | PassivePanelPort | Distinct passive termination/distribution interface |
| Passive Optical Component | exposes | PassiveComponentPort | Component-specific typed interface |
| Splice | joins | Two FiberEnds | Exactly two compatible ends |
| SpliceOperation | groups | Splice | One field operation may group multiple pairwise splices |
| FiberTermination | terminates | FiberEnd | Establishes a connectorized/terminated interface; does not itself mate it to another interface |
| ConnectorInterface | belongs to | FiberEnd / EquipmentPort / PassivePanelPort / PassiveComponentPort | Interface identity and connector specification remain distinct |
| MatedConnection | mates | Two ConnectorInterfaces | Explicit compatible mating, directly or through an identified adapter/coupler |
| Patch Cord | provides | Two connectorized ends and internal fiber continuity | Independently identified Cable specialization |
| Patch Connection | groups | Two MatedConnections and one Patch Cord | Arrangement/work record only; not a duplicate continuity edge |
| Cross-Connection | groups | Physical connection elements | Explicit cross-connect record; underlying physical relations remain authoritative |
| Passive Optical Component | exposes | PassiveComponentPort | Ports governed by component specification |
| Internal Optical Path | transfers optically between | PassiveComponentPort | Versioned component-specific transfer behavior |
| Optical Measurement / Test Record | measures / tests | Fiber / Path / Connection / Representation | Separate from connectivity; references tested version and method |
| Circuit / Service | terminates at | Logical Endpoint | Typed logical endpoint |
| Circuit / Service | assigned to | Physical Resource | Explicit, versioned logical-to-physical mapping |
| Allocation | reserves / consumes | Capacity Resource | Enforced exclusivity and lifecycle |
| Asset | has | Spatial Feature | Geometry purpose and CRS are explicit |
| Import Job | creates / updates / proposes | Domain Record | Governed commit and provenance |
| Validation Finding | concerns | Domain Record / Dataset | Rule and profile version retained |
| Audit Event | records | Actor and Domain Action | Trusted actor attribution |
| Evidence | supports | Asset / Connection / Operation / Measurement / Approval | Access-controlled reference with provenance |

## 6. Domain invariants

These invariants should become executable acceptance rules only after their detailed semantics are approved.

### Identity and ownership
- Asset product identifiers are stable, immutable and never reused for another real-world entity.
- External identifiers are namespace-scoped; customer-visible aliases may change without changing product identity.
- Ownership, operation, maintenance, custody and responsibility are distinct roles.
- Ownership changes do not grant access or transfer tenant membership; tenant/organization access is governed by ADR-005.

### Physical network, cable structure, and connectivity
- Every traversable Network Segment has exactly two valid explicit Network Node endpoints in its representation/version.
- A Cable's actual construction may be hierarchical or direct-to-Fiber; no Tube level is mandatory unless present in the applicable construction.
- Each Fiber has exactly two identified FiberEnds; identification attributes do not replace Fiber identity.
- Every physical connection references valid typed endpoints and satisfies the applicable versioned compatibility rules.
- Every Splice joins exactly two compatible FiberEnds; multi-fiber operations group individual pairwise Splices.
- FiberTermination records connectorized endpoint preparation and does not itself create a connection edge; a physical mating requires an explicit MatedConnection.
- A FiberEnd cannot simultaneously have an active Splice and an active FiberTermination; changes close/supersede prior relationships and preserve history.
- Active EquipmentPorts, PassivePanelPorts (including ODF/patch-panel ports), and PassiveComponentPorts are distinct typed endpoints with separately governed compatibility and occupancy policies.
- Connector mating is an explicit MatedConnection between compatible ConnectorInterfaces, optionally through an identified adapter/coupler; it is not a splice or termination.
- A PatchConnection groups the two MatedConnections made through an identified Patch Cord and must not add a duplicate edge to the optical continuity graph.
- Cross-Connection records group/describe their physical realization; they do not replace or duplicate underlying physical connection relationships.
- Passive optical components expose typed ports and use explicit, versioned Internal Optical Paths; they are not represented as Splices.
- Termination, connector mating, patching, cross-connection, and logical circuit assignment remain distinct relationship semantics.
- Geometry, co-location, cable membership, shared pathways, and shared Network Segments do not create optical continuity.
- Optical tests and measurements are separate records and never create connectivity.
- Connection changes preserve historical traceability; a historical trace is evaluated against the selected effective time and representation/version.
- Physical Containment, CableSegmentInstallation, cable construction hierarchy, and optical connectivity are separate relationship families.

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

## 9. Outstanding domain refinement and validation work

The architectural decisions listed below have already been assigned to and accepted through ADR-001–ADR-012, to the exact scope recorded in each decision register. The items in this section are therefore **not open ADR decisions**; they are detailed modelling, validation, implementation-readiness, or product-release tasks that remain subject to separate approval.

1. **Asset Registry — ADR-001:** complete the governed asset-type catalogue, extensible attribute policy, and domain-specific validation of identity, namespace, merge/split, ownership, and lifecycle rules.
2. **Physical Network — ADR-002:** refine technology-specific topology profiles, node/segment compatibility, representation/version rules, route groups, cable traversal, containment, and As-Built acceptance evidence.
3. **Optical Connectivity — ADR-003:** refine construction catalogues, actual cable-structure capture, endpoint/interface compatibility profiles, passive-component specifications, and end-to-end tracing acceptance criteria.
4. **Logical Network and Capacity — ADR-004:** refine logical endpoint catalogues, physical mapping rules, resource classes, capacity policies, protection/diversity constraints, and concurrency acceptance criteria.
5. **Tenant and Security — ADR-005:** translate accepted tenant, identity, membership, RBAC/ABAC, scope, delegation, service-identity, and audit decisions into implementation-ready contracts; do not weaken the accepted security invariants.
6. **Temporal Governance — ADR-006:** define domain-specific temporal patterns, reconstruction queries, correction workflows, retention schedules, legal-hold handling, and controlled-erasure policies.
7. **Spatial Governance — ADR-007:** maintain the CRS registry and supported coordinate-operation profiles; define purpose-specific geometry and positional-quality acceptance profiles.
8. **Import and Reconciliation — ADR-008:** define source-specific adapters, mapping profiles, staged validation, conflict dispositions, atomicity boundaries, and explicit commit authorization.
9. **Evidence and Storage — ADR-009:** define storage-adapter profiles, content-security controls, integrity verification points, portability, retention, and unavailable-content behavior.
10. **Offline Synchronization — ADR-010:** define per-operation offline eligibility, device lifecycle, conflict contracts, package exchange, and air-gap operational procedures.
11. **Modules and Entitlements — ADR-011:** complete the commercial edition/module/deployment compatibility matrix and versioned capability catalogue without making core safeguards optional.
12. **Persistence and Migration — ADR-012:** validate the supported PostgreSQL/PostGIS compatibility matrix, relational graph workload, migration tooling, backup/restore, and customer-controlled deployment procedures before selecting implementation details.

### 9.1 Traceability and approval boundary

- The owning ADR is authoritative for each accepted domain rule; this conceptual model is a navigable synthesis, not a competing decision register.
- Scenario families and their current approval state are recorded in the Implementation Readiness & Validation Plan and the owning ADRs. Only DM-012–DM-016 and DM-040–DM-047 have explicit scenario approval; all other scenarios remain proposed/future requirements unless a separate approval record states otherwise.
- The first-pass [ADR Invariant-to-Scenario Traceability Crosswalk](adr-invariant-scenario-traceability-crosswalk.md) maps decision groups to canonical concepts and scenario families; row-level mapping for every cross-decision invariant and its evidence remains outstanding. Its presence does not authorize implementation or scenario execution.
- Product-release choices, including commercial edition combinations, customer-specific profiles, and quantified workload targets, remain separate release decisions.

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
| Conceptual entities and relationships in this document | Proposed domain model; updated to reflect approved ADR-003 semantics |
| Domain invariants in this document | Conceptual domain guidance; authority for accepted rules remains in the relevant ADRs; this model is not an implementation or test-evidence record |
| ADR-001 | D1–D12 and fourteen cross-decision invariants accepted by Product Owner on 2026-11-29; implementation/domain validation deferred |
| ADR-002 | Approved design decisions; implementation/domain-validation evidence remains pending |
| ADR-003 | Design baseline approved; implementation validation deferred |
| ADR-004 | Twelve architectural decisions accepted; implementation validation deferred |
| ADR-006–ADR-012 | Accepted at architectural-design level as recorded in their ADRs; implementation validation remains deferred and unauthorized |
| ADR-005 | D1–D14 accepted at architectural-design level on 2026-11-29; implementation/schema/runtime validation not authorized |
| Physical database schema / migrations | Not specified |
| Application code implementing this model | Not established |
| Runtime, security, performance, and synchronization verification | Not performed |

## 12. Exit criteria for the next design stage

Before producing a logical data model or implementation schema:
- Treat ADR-001–ADR-012 as accepted design decisions only to the extent explicitly recorded in each ADR; do not infer implementation authorization.
- Reconcile the conceptual entities and relationships in this model against the approved ADR boundaries, especially identity, topology, optical connectivity, logical allocation, tenant isolation, temporal history, spatial representation, ingestion, evidence, offline operation, entitlements, and persistence.
- Trace each material domain concept to its owning ADR and distinguish normative domain rules from illustrative or proposed modelling notes.
- Define representative end-to-end scenarios, synthetic fixtures, expected outcomes, and evidence requirements; keep scenario approval and execution status explicit.
- Complete a separately approved logical data-modelling scope before producing physical schema, migrations, or application code.

**Next deliverable:** maintain this conceptual model as a traceable view of ADR-001–ADR-012 and prepare the separately authorized validation/readiness plan. No SQL, migrations, or application code are authorized by this document.
