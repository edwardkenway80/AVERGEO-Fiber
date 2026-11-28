# AVERGEO Fiber — Architecture Foundation & Product Capability Map

**Document status:** Product architectural constitution and proposed baseline (v0.2)  
**Branch:** `foundation/technical-baseline`  
**Decision scope:** Product architecture and deployment model; not an implementation claim.  
**Reference:** Original DAT in `docs/markdown/ANNEXE A – SCHÉMA DES RELATIONS ENTRE ENTITÉS MCD Simplifié.md` (preserved unchanged).  
**Market input:** `Devops/market-research/competitive-capability-baseline.md`

## 1. Product direction

AVERGEO Fiber is one configurable geospatial network-management product built on one shared product core. It is not three independently developed products.

The same domain model, business rules, APIs, authorization concepts, user experience foundations, and release line must support three deployment models:

1. **On-Premises:** the customer installs and operates the platform on infrastructure under its control, including an independently managed PostGIS database, private-network or Air-Gapped operation where required, and integrations with internal systems such as ERP, SCADA, and GIS.
2. **Cloud SaaS:** AVERGEO (or a contracted cloud operator) hosts and operates the platform as a service, normally serving multiple customer tenants with enforced tenant isolation, centralized operations, backup, and updates.
3. **Dedicated / Private Cloud:** the platform runs in a cloud environment dedicated to one customer, with a separately isolated customer environment/data plane and an operating model agreed contractually. It may be operated by AVERGEO, a cloud provider, or under an agreed shared-responsibility model.

Commercial editions (for example, **Pro** and **Enterprise**) are a separate product-packaging dimension. They govern feature entitlements, support, scale limits, and service options; they are not deployment models. Which edition can be combined with each deployment model remains a commercial/product decision and is not fixed by this architecture baseline.

All three deployment models use the same product core. Deployment-specific infrastructure and operational profiles, and edition-specific entitlements, must not create divergent domain semantics or separate business-rule implementations.

## 1.1 Proposed product constitution

This section proposes product-level principles for subsequent architecture decisions, domain modelling, implementation planning, and edition packaging. These principles become governing product constraints only after explicit product-owner approval. More detailed ADRs may refine an approved principle but must not silently contradict it; any proposed exception must be explicit, justified, and approved.

### One product, three deployment models

AVERGEO Fiber is one product with one shared domain model, one core engine, and one coherent release line, deployable as **On-Premises, Cloud SaaS, or Dedicated / Private Cloud**. These are deployment choices, not commercial editions. Commercial editions such as Pro or Enterprise remain a separate dimension; supported edition/deployment combinations are to be defined separately.

### Shared core engine

The shared engine is designed around these capabilities:

| Core engine | Responsibility |
|---|---|
| Fiber Inventory | Management of network assets and components |
| Network Topology | Explicit network relationships and connectivity |
| Fiber Tracing | End-to-end path and fiber tracing |
| Data Quality | Validation of data integrity and quality |
| Capacity Management | Capacity, reservation, utilization, and availability |
| Incident Management | Faults, incidents, and interventions |
| GIS Engine | Maps, spatial operations, and geospatial analysis |
| API & Integration | Integration with external systems and services |

The capabilities above define the shared product architecture, not a claim that every capability is already implemented. Their availability, depth, and commercial entitlement may vary by edition and release, without creating separate domain implementations.

### Unified, configurable network data model

The product must use one extensible canonical data model capable of representing, at minimum:

- FTTH, FTTB, and FTTO access/network architectures.
- Public and private telecommunications networks.
- Industrial and energy-sector fiber networks.
- Outside Plant (OSP) and Inside Plant (ISP).
- Ducts, cables, fibers, splices, closures, cabinets, ODF, OLT, and related infrastructure/equipment.

The model must not be derived exclusively from one operator, customer, country, sector, or network architecture. It must distinguish universal domain concepts from configurable catalogues, local reference data, and customer-specific extensions.

### Configuration Profiles

Introduce versioned **Configuration Profiles** to let each organization select and govern its network patterns, supported component catalogues, naming conventions, validation rules, and operational settings. Profiles configure the shared model; they must not fork it or redefine core identity and connectivity semantics in incompatible ways. Profile changes must be traceable and must not retroactively rewrite historical network facts.

### Product editions and commercial boundary

- **Pro** and **Enterprise** are candidate commercial editions, not deployment models. Their feature entitlements, user/asset limits, support levels, integration rights, and service commitments require a separate product-packaging decision.
- Edition entitlements may control access to capabilities, but must not create separate business rules or incompatible data models.
- No edition-to-deployment compatibility matrix is approved by this document. Do not infer that Pro is local-only or that Enterprise is On-Premises-only.

## 2. Architecture invariants

The following principles are proposed as product-level constraints:

- **One core, multiple deployment models.** Business logic and domain semantics remain consistent across On-Premises, Cloud SaaS, and Dedicated / Private Cloud.
- **Deployment-neutral application.** Core modules must not depend directly on a specific cloud provider, hypervisor, container orchestrator, or managed database service.
- **Modular monolith first.** Start with clear domain modules and explicit internal contracts. Extract independently deployable services only when measured scaling, isolation, ownership, or reliability needs justify the operational cost. Do not describe one deployable monolith as microservices.
- **API-first integration.** Expose versioned, documented interfaces; keep external-system connectors behind adapters.
- **Authoritative data with traceability.** Network assets, connectivity, lifecycle transitions, edits, approvals, imports, and field changes must be attributable and auditable.
- **Offline-capable by design where required.** Field workflows must tolerate intermittent connectivity and support controlled synchronization and conflict resolution.
- **Open and portable foundations.** Prefer open standards and portable data formats; avoid mandatory proprietary cloud dependencies.
- **Security is cross-cutting.** Identity, authorization, tenant boundaries, audit, secrets, encryption, backup, and recovery are platform concerns.
- **Evidence-based commitments.** Performance, availability, RTO/RPO, security, and scale targets are not promises until measurable acceptance tests validate them.

## 3. Logical platform architecture

The product is organized into the following logical layers. All three deployment models use this same architecture and shared core, with deployment-specific platform services and separately governed edition entitlements. These are domain and responsibility boundaries, not a mandate to deploy each box as a separate service.

### 3.1 Experience layer

- Web workspace for engineering, operations, administration, and management.
- Map-centric 2D interface with optional 3D/context views.
- Responsive field interface / PWA for surveys, inspections, evidence, and work updates.
- Role- and workflow-aware dashboards.
- Configurable workspaces and multi-panel layouts where appropriate.

### 3.2 Application and domain modules

**Core domain candidates**
- Network inventory: sites, routes, ducts, chambers, cables, fibers, equipment, and related physical assets.
- Connectivity and topology: fibers, tubes, splices, ports, circuits, logical services, and end-to-end trace.
- Network lifecycle: proposed, designed, approved, under construction, as-built, operational, changed, and retired states.
- GIS operations: spatial search, editing, measurements, map layers, and geospatial relationships.
- Data quality: configurable validation profiles, topology checks, exceptions, correction, approval, and quality history.
- Work and incident management: incidents, work orders, assignments, inspections, and evidence.
- Projects and planning: design packages, quantities, progress, capacity, and expansion planning.
- Reporting and operational intelligence: utilization, serviceability, impact, quality, project progress, and operational KPIs.

**Optional / phased modules**
- OTDR ingestion and analysis.
- 3D digital-twin and building/dwelling context.
- Advanced construction and restoration monitoring.
- Advanced capacity forecasting and scenario planning.
- Video-wall / NOC presentation mode.
- Advanced mobile positioning and team-dispatch integrations.

A module becomes part of the committed release scope only after its use cases, dependencies, data ownership, and acceptance criteria are defined.

### 3.3 Shared platform services

- Identity and session management; enterprise SSO integration where configured.
- Authorization and policy enforcement (roles, scopes, organizational boundaries, and tenant context).
- Audit trail and business-event history.
- File/document and evidence storage abstraction.
- Notifications and background job execution.
- Import/export pipeline with validation, preview, mapping, error reporting, and rollback/reconciliation strategy.
- API gateway or edge routing where deployment complexity requires it.
- Configuration and feature/edition entitlements.
- Observability: structured logs, metrics, traces, health checks, and diagnostics.
- Backup, restore, migration, and upgrade services.
- Integration adapters and webhooks.

## 4. Deployment architecture: same core, three deployment models

| Concern | On-Premises | Cloud SaaS | Dedicated / Private Cloud |
|---|---|---|---|
| Operating model | Customer installs and operates the platform | AVERGEO or contracted operator hosts and operates a shared service | AVERGEO, cloud provider, customer, or agreed shared-responsibility operator manages a customer-dedicated environment |
| Organization model | Customer-defined organization boundary; single or multiple organizational units | Multiple isolated customer tenants | One customer per dedicated environment/data plane; internal organization structure remains customer-defined |
| Network access | Customer LAN/private network; Air-Gapped operation where required | Secure internet and/or private connectivity | Private connectivity and controlled customer access; internet exposure is configurable |
| Installation | Customer-controlled installation package, runbooks, and staged upgrades | Automated service provisioning and release rollout | Dedicated environment provisioning and controlled release rollout |
| Scaling | Customer infrastructure capacity; vertical and optional horizontal scale | Shared-platform horizontal and elastic scaling | Dedicated capacity and scaling policy agreed per customer |
| Identity | Local identity and supported enterprise identity providers/SSO | Tenant-aware identity and optional federation | Customer-specific identity integration and federation options |
| Data isolation | Customer-controlled environment and database boundary | Enforced tenant isolation across shared service components | Dedicated customer environment/data plane; exact database and control-plane boundaries are defined contractually |
| Integrations | Internal GIS/OSS/BSS, ERP, SCADA, and customer APIs | Public/private APIs and managed integration services | Customer-specific private integrations and dedicated connectivity |
| Operations | Customer infrastructure/security teams | AVERGEO or contracted platform operations | Dedicated operations under the agreed responsibility model |
| Backup and recovery | Customer-controlled backup, retention, DR, and recovery procedures | Service-managed backups and tested restore procedures | Dedicated backup, key custody, retention, and recovery responsibilities agreed contractually |
| Disconnected operation | Private-network and Air-Gapped profile where required | Hosted control plane requires connectivity; offline field clients may synchronize later | Private-cloud connectivity model is customer-specific; full Air-Gapped operation is a separate requirement to validate |

### 4.1 On-Premises model

On-Premises runs within infrastructure controlled by the customer:
- Support private network zones and deployment without outbound internet access where required.
- Signed, versioned installation bundles and dependency/image registries.
- Customer-selected identity integration, fine-grained authorization, audit, and security policy configuration.
- Configurable HA, database resilience, object/file storage, monitoring, backup, and disaster recovery.
- Integration with internal systems through controlled adapters.
- Documented infrastructure sizing and validated operational procedures.
- Hypervisor, container runtime, and orchestration choices remain deployment decisions; Proxmox, VMware, Docker Compose, Kubernetes, or other technologies are not product-level assumptions until selected and tested for a target profile.

### 4.2 Cloud SaaS model

Cloud SaaS uses the same domain core with centrally operated service capabilities:
- Tenant provisioning, lifecycle, configuration, and isolation.
- Tenant context enforced server-side on every applicable request and data access path.
- Automated deployment, migration, monitoring, backup, restore, and incident response.
- Horizontal scaling of shared application workloads and separately managed data workloads where needed.
- Tenant-aware quotas, usage controls, billing hooks, and support diagnostics when commercially required.
- Region, residency, encryption-key, and retention options designed against actual customer and regulatory requirements.

### 4.3 Dedicated / Private Cloud model

Dedicated / Private Cloud provides a cloud-hosted environment dedicated to one customer:
- Separate customer environment/data plane and explicitly defined isolation boundaries.
- Dedicated database, compute, storage, or encryption keys where required by the service contract and risk profile; these are not implied universally by the label.
- Customer-specific network connectivity, identity integration, residency, retention, backup, and recovery options.
- A documented responsibility model identifying who provisions, patches, monitors, backs up, restores, and responds to incidents.
- The control plane may be shared or dedicated only if explicitly specified; customer data-plane isolation must remain enforceable.
- This model is distinct from Cloud SaaS shared tenancy by its dedicated customer environment, not merely by an Enterprise edition label.

## 5. Multi-tenancy and data isolation strategy

Tenant isolation requirements differ by deployment model. On-Premises does not require shared-database tenancy; Cloud SaaS must enforce tenant isolation across shared service components; Dedicated / Private Cloud must provide a dedicated customer environment/data plane with boundaries defined by architecture and contract.

Proposed isolation options:
- **On-Premises:** customer-controlled installation and database boundary, with optional organizational partitioning inside that boundary.
- **Cloud SaaS:** shared service platform with rigorously enforced tenant-scoped data access; dedicated database or other stronger isolation tiers may be offered as separately specified service options.
- **Dedicated / Private Cloud:** dedicated customer environment/data plane; control-plane sharing, database topology, encryption-key custody, and operational responsibilities must be explicitly defined.

Required safeguards:
- Resolve tenant identity from trusted authentication/session context, never from an unchecked client-supplied identifier.
- Enforce tenant scope in the application service layer and database access strategy.
- Prevent cross-tenant access in reads, writes, exports, background jobs, search, files, caches, and analytics.
- Test isolation with negative authorization tests and automated cross-tenant penetration scenarios.
- Keep tenant-specific configuration and secrets separated.
- Define tenant-aware audit events, backup/restore boundaries, retention, and deletion/export procedures.

The exact database isolation mechanism (shared schema with tenant keys, schema-per-tenant, or database-per-tenant) remains an architecture decision to validate against expected scale, operational complexity, and isolation requirements. No option is declared final in this baseline.

## 6. Data architecture

### 6.1 Separate physical assets from logical connectivity

Maintain an explicit distinction between:
- Physical/geospatial infrastructure: routes, ducts, chambers, poles, cables, equipment, and geographic locations.
- Internal cable structure: tubes and individual fibers/cores.
- Connectivity/topology: splices, ports, terminations, links, circuits, and logical services.
- Contextual geography: buildings, addresses, parcels, terrain, and 3D city context.

The network engineering model is authoritative for network topology. A 3D city/context model enriches planning and visualization but must not silently become the source of truth for connectivity.

### 6.2 Lifecycle and temporal traceability

Represent lifecycle changes explicitly. Preserve:
- Stable asset identifiers.
- Current operational state and permitted state transitions.
- Effective dates and recorded timestamps where relevant.
- Source and provenance of imported or surveyed information.
- Who created, edited, reviewed, approved, or superseded a record.
- Previous versions and links to work orders, projects, documents, and evidence.

Avoid destructive replacement of approved/as-built history. Corrections should be traceable and reversible according to defined governance rules.

### 6.3 Geospatial and network computation

- Use spatial database capabilities for authoritative geometries, spatial indexes, and spatial queries.
- Use a graph/topology model for connectivity traversal, path tracing, capacity, and impact analysis; do not infer optical connectivity from geometric line intersections alone.
- Define coordinate reference systems per dataset and transformation policy explicitly.
- Validate geometry, topology, attributes, and connectivity as separate but coordinated quality dimensions.
- Evaluate standards and formats (including relevant OGC and telecom data models) before selecting interchange contracts.

## 7. Field, offline, and synchronization strategy

Field workflows should support:
- Assigned work packages and the minimum data needed for the task.
- Offline capture of edits, inspections, photos, documents, and location evidence.
- Local queueing with stable operation identifiers and timestamps.
- Authenticated synchronization when connectivity returns.
- Server-side validation and conflict detection.
- Explicit conflict resolution; do not silently use last-write-wins for critical network topology.
- Review/approval before authoritative as-built updates where required.
- Synchronization status, retry behavior, error reporting, and audit history.

Offline capability is a product behavior, not merely a PWA checkbox. It requires data-scope design, storage limits, security controls, conflict policy, and field acceptance tests.

## 8. Security, governance, and operational resilience

Cross-edition security baseline:
- Secure authentication and session lifecycle.
- Server-side authorization for every protected operation.
- Least privilege and separation of duties for sensitive approvals.
- Tenant and organization boundary enforcement where applicable.
- Encryption in transit; encryption at rest according to deployment capabilities and customer policy.
- Secret management appropriate to each deployment profile.
- Tamper-evident audit design for security- and business-critical events.
- Dependency and container/image provenance, vulnerability management, and signed release artifacts.
- Data export, retention, deletion, and backup protection policies.

Operational resilience:
- Define backup scope, frequency, retention, encryption, and off-host copies.
- Test restore procedures, not only backup creation.
- Define RPO/RTO per edition and service tier after workload and infrastructure validation.
- Instrument application, database, storage, queues, and integrations.
- Provide health checks and diagnostic bundles that do not leak secrets or customer data.
- Treat HA and DR as engineered and tested deployment capabilities, not automatic consequences of containers or snapshots.

## 9. Integration and extensibility

Use versioned APIs and adapter boundaries for:
- GIS and spatial data exchange.
- OSS/BSS, CRM, inventory, and serviceability systems.
- Work-order and project-management systems.
- Identity providers.
- OTDR instruments and vendor-specific measurement formats.
- Address/building datasets, basemaps, and remote-sensing sources.
- Notification, document, and monitoring systems.

Imports must include schema validation, coordinate-system handling, mapping preview, duplicate detection, quality reporting, controlled commit, and audit. Export must preserve identifiers, relationships, coordinate reference information, and provenance where supported.

## 10. Release and capability governance

Every capability must be labelled as one of:
- **Reference requirement:** stated in the original DAT or another identified source.
- **Product proposal:** recommended for the reusable product.
- **Planned:** accepted into a named release scope.
- **Implemented:** code exists in a specified version/commit.
- **Verified:** acceptance tests or operational evidence demonstrate the behavior.

Do not present a reference requirement or product proposal as an implemented capability.

Edition packaging should be expressed through configuration and entitlements, not divergent business logic. Edition checks must be enforced server-side and tested; hiding a UI control is not authorization.

## 11. Phased product roadmap

### Phase 0 — Architecture decisions and risk reduction
- Confirm domain boundaries and authoritative asset/connectivity model.
- Define lifecycle states, identifiers, audit/event requirements, and import governance.
- Decide initial application modularity and API conventions.
- Prototype tenant isolation and prove that the same core can run in single-organization and tenant-aware modes.
- Define deployment profiles and reproducible packaging strategy.

**Exit criteria:** reviewed architecture decisions; documented domain model; threat model; tenant-isolation test plan; repeatable development and deployment baseline.

### Phase 1 — Reusable operational core
- Network inventory and physical/logical connectivity.
- 2D GIS workspace and core editing/search.
- Data quality validation and audit history.
- User, role, organization, and policy foundations.
- Import/export and versioned API.
- Basic incidents/work orders and project references.
- On-Premises deployment packages for supported commercial editions, produced from the same release artifact.

**Exit criteria:** create/edit/query/trace representative networks; validate topology and attributes; audit critical changes; backup and restore; install and upgrade supported On-Premises configurations from reproducible packages.

### Phase 2 — Cloud readiness and field operations
- Tenant provisioning and automated tenant lifecycle.
- Automated cross-tenant isolation tests.
- Cloud deployment automation, monitoring, backup, and restore.
- Offline field capture, synchronization, and conflict handling.
- Enterprise SSO and integration adapters as required.

**Exit criteria:** tenant isolation passes automated security tests; field synchronization survives interruption and conflicts; Cloud tenant restore and deployment are exercised; behavior across all deployment models remains consistent.

### Phase 3 — Advanced network intelligence
- Capacity/utilization and serviceability.
- Incident impact analysis and advanced tracing.
- OTDR ingestion and assisted fault localization.
- Advanced construction and as-built workflows.
- Operational analytics and configurable dashboards.

**Exit criteria:** each analytical output has documented input quality, algorithm assumptions, test datasets, and measurable acceptance criteria.

### Phase 4 — Digital twin and ecosystem
- 3D territory/building context.
- Planning scenarios, quantities, and construction monitoring.
- Advanced integrations and partner ecosystem.
- Optional NOC/video-wall experience.

**Exit criteria:** 3D/context data remains synchronized with, but distinct from, the authoritative network model; integrations are versioned and independently testable.

## 12. Open architecture decisions

The following decisions remain open and must be resolved through focused technical evaluation:
1. Backend language/framework and module boundaries.
2. Initial database version and supported upgrade policy; the DAT mentions PostgreSQL 14 and 16 in different sections and must not be treated as a resolved version decision.
3. Exact tenant data-isolation strategy for Cloud.
4. Modular monolith packaging and criteria for extracting services.
5. File/object storage abstraction across local, enterprise, and cloud deployments.
6. Authentication/SSO providers and policy model.
7. Offline synchronization protocol and conflict semantics.
8. Deployment matrix: Docker Compose, VM-based deployment, Kubernetes, or other options by edition and scale.
9. Applicable OGC, ISO 191xx, telecom, and TM Forum standards and the specific use cases they serve.
10. Initial supported import/export formats and integration contracts.
11. Measurable performance, availability, RPO, and RTO targets per deployment tier.

## 13. DAT interpretation and constraints

The original DAT is a valuable requirements and architecture input, especially for:
- Air-Gapped enterprise operation.
- Fiber physical inventory and logical connectivity.
- GIS and spatial database foundations.
- OTDR, incidents, work orders, projects, KPIs, and field synchronization.
- Role-based access, audit, backup, and operational monitoring.

However:
- Its customer-specific topology, roles, sites, hardware sizing, and workflows are not universal product requirements.
- Its proposed stack and infrastructure options are inputs, not automatically binding product decisions.
- Statements such as absolute immunity, fixed frame rates, sub-50ms responses, and sub-10-minute recovery require threat modelling, workload definitions, benchmarks, and repeatable tests before they can become commitments.
- The DAT's mixed PostgreSQL versions and the phrase describing a monolith split into microservices require explicit resolution.
- The source document is preserved unchanged; this foundation interprets and generalizes it rather than replacing it.

## 14. Immediate next work

1. Review this baseline against the complete DAT chapter by chapter and create a traceability matrix from source requirement to reusable capability, edition relevance, and validation status.
2. Resolve the highest-risk decisions first: domain model, modularity, tenant isolation, and deployment packaging.
3. Produce a concise Architecture Decision Record (ADR) for each accepted decision.
4. Only then define the first implementation increment and its acceptance tests.

**Current state:** proposed foundation only. No capability in this document should be read as implemented or production-validated unless separately evidenced.
