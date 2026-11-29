# AVERGEO Fiber — DAT Traceability & Deployment Applicability Matrix

**Status:** Architecture traceability input / proposed product mapping (v0.1); later ADRs establish the accepted product-level decision baseline.  
**Baseline branch:** `main`  
**Source document:** `docs/markdown/ANNEXE A – SCHÉMA DES RELATIONS ENTRE ENTITÉS MCD Simplifié.md`  
**Source blob SHA:** `995f7d219f3eda2ee8c464fa74dd0c77e5e86bfc`  
**Related baseline:** `Devops/architecture/architecture-foundation-product-capability-map.md`

## 1. Purpose and interpretation rules

This matrix maps the nine chapters of the original DAT to the reusable AVERGEO Fiber product architecture and its three deployment models. Commercial editions (such as Pro and Enterprise) are separate from deployment applicability; their entitlement matrix remains open.

It does not claim that the DAT capabilities have been implemented or validated. The source is a customer-specific technical proposal. Its requirements are retained as traceable inputs, while customer topology, organization, infrastructure, performance figures, and operational assumptions are not automatically global product requirements.

### Classification

- **Core:** reusable capability belonging to the shared product core.
- **Optional module:** valuable capability that can be packaged and enabled according to edition, customer need, and release scope.
- **Platform service:** cross-cutting capability required by multiple modules.
- **Deployment model:** infrastructure and operating responsibility: On-Premises, Cloud SaaS, or Dedicated / Private Cloud. Compact and enterprise-scale configurations may exist within a deployment model; they are not separate deployment models.
- **Customer-specific:** configuration, roles, geography, topology, hardware, or workflow that must remain data/configuration rather than product code.
- **Validate:** source statement requiring proof, clarification, or a measurable acceptance test before becoming a commitment.

### Deployment models

- **On-Premises:** customer installs and operates the platform on infrastructure under its control; this may range from a compact installation to a larger enterprise environment.
- **Cloud SaaS:** AVERGEO or a contracted operator hosts and operates a shared service with enforced tenant isolation.
- **Dedicated / Private Cloud:** a cloud-hosted environment dedicated to one customer, with the isolation and operating responsibilities explicitly defined.

Pro and Enterprise are candidate commercial editions, not deployment models. This matrix does not approve any specific edition-to-deployment combination or commercial entitlement.

## 2. Chapter-by-chapter traceability matrix

| DAT source | Source capability / requirement | AVERGEO product mapping | Classification | On-Premises | Cloud SaaS | Dedicated / Private Cloud | Key treatment / validation |
|---|---|---|---|---|---|---|---|
| Ch. 1 — §1.1–1.2 | Hypervisor/VM hosting, Docker packaging, internal network, production and backup separation | Deployment packaging, runtime topology, infrastructure adapters | Deployment model | Compact/local configuration: Simplified local package; enterprise-scale configuration: Full customer-controlled deployment; Air-Gapped package | Cloud-native runtime and managed operations | Dedicated environment: Cloud-native runtime and managed operations; isolation and operating boundaries are contract-defined. | Do not hard-code Proxmox/VMware or Docker Compose into the domain core. Select and test a deployment matrix per profile. |
| Ch. 1 — §1.3 | Browser → Nginx → GeoDjango/API → PostgreSQL/PostGIS → GeoJSON → MapLibre request flow | Web/API, application services, spatial persistence, map client | Core architecture pattern | Compact/local configuration: Same API/domain behavior; enterprise-scale configuration: Same, with enterprise edge/security controls | Same, behind cloud ingress and tenant context | Dedicated environment: Same, behind cloud ingress and tenant context; isolation and operating boundaries are contract-defined. | Framework and database versions remain open decisions; define API contracts independently of the chosen stack. |
| Ch. 1 — §1.4 | Different management and NOC interfaces; role-driven views; dashboards and As-Built approval | Role-aware workspace, configurable dashboards, review/approval workflow | Core + optional NOC workspace | Compact/local configuration: Configurable roles and dashboards; enterprise-scale configuration: Enterprise roles, organizational scopes, approval separation | Tenant-scoped roles and dashboards | Dedicated environment: customer-scoped roles and dashboards; isolation and operating boundaries are contract-defined. | Arzew/NOC locations, named roles, and 4×4 video-wall layout are customer-specific configuration. |
| Ch. 1 — §1.5–1.6 | Isolation, reproducible deployment, monitoring, infrastructure telemetry | Security baseline, deployment automation, observability | Platform service + deployment profile | Compact/local configuration: Local health and diagnostics; enterprise-scale configuration: Infrastructure/application monitoring; offline operations | Central monitoring, tenant-aware diagnostics | Dedicated environment: Central monitoring, customer-specific diagnostics; isolation and operating boundaries are contract-defined. | Reject “absolute immunity” and fixed recovery claims. Validate isolation, image provenance, health checks, and recovery tests. |
| Ch. 2 — §2.1–2.4 | Physical assets separated from logical fibers/connections; cable→tube→fiber hierarchy; chambers, closures, cassettes, splices; spatial references | Authoritative network inventory and physical/logical connectivity model | Core | Compact/local configuration: Full core model; enterprise-scale configuration: Full core model with customer extensions | Same model with tenant boundary | Dedicated environment: Same model with tenant boundary; isolation and operating boundaries are contract-defined. | Keep physical geometry distinct from connectivity graph. CRS is dataset metadata/configuration, not a single global hard-coded CRS. |
| Ch. 2 — §2.5–2.6 | Database business rules, splice integrity, spatial indexes and query optimization | Domain validation, topology/data-quality rules, spatial persistence | Core + platform service | Compact/local configuration: Essential validation and indexing; enterprise-scale configuration: Configurable validation profiles and audit | Same, tenant-aware execution and observability | Dedicated environment: Same, customer-specific execution and observability; isolation and operating boundaries are contract-defined. | Recast DB triggers as implementation options; test rules at service/database boundaries and benchmark realistic workloads. |
| Ch. 3 — §3.1 | Logical circuits and inter-site services | Logical service and circuit model | Core | Compact/local configuration: Core circuit representation; enterprise-scale configuration: Extended service and organizational modelling | Tenant-scoped circuits/services | Dedicated environment: customer-scoped circuits/services; isolation and operating boundaries are contract-defined. | Customer protocol names and circuit taxonomy should be configurable extensions. |
| Ch. 3 — §3.2–3.3 | pgRouting graph, offline path calculation, end-to-end circuit documentation | Connectivity graph, trace engine, route analysis and circuit documentation | Core | Compact/local configuration: Local graph computation; enterprise-scale configuration: Private/Air-Gapped graph computation | Tenant-scoped graph queries and scalable compute | Dedicated environment: customer-scoped graph queries and scalable compute; isolation and operating boundaries are contract-defined. | pgRouting is a candidate, not a mandatory product dependency. Define graph semantics and correctness tests before choosing engine. |
| Ch. 3 — §3.4 | Failure simulation and alternate route/failover calculation | Resilience analysis and network impact/simulation module | Optional module (advanced network intelligence) | Compact/local configuration: Optional, based on local capacity; enterprise-scale configuration: Strong fit for critical networks | Optional, tenant-isolated compute | Dedicated environment: Optional, tenant-isolated compute; isolation and operating boundaries are contract-defined. | Distinguish analytical alternate-path suggestions from automatic operational failover. Validate constraints, capacity, and optical feasibility. |
| Ch. 4 — §4.1 | PWA, offline assets, IndexedDB and local field data | Field application and offline work packages | Optional module + platform service | Compact/local configuration: Optional field client; enterprise-scale configuration: Important for disconnected/private field environments | Offline client synchronizing to hosted service | Dedicated environment: Offline client synchronizing to hosted service; isolation and operating boundaries are contract-defined. | Offline is a complete workflow with local security, quotas, sync state, and device lifecycle—not just browser caching. |
| Ch. 4 — §4.2 | Secure ingestion, transfer protocol and quarantine station | Import/synchronization pipeline, quarantine, validation and approval | Platform service | Compact/local configuration: Local import and validation; enterprise-scale configuration: Controlled transfer station for Air-Gapped workflows | Secure upload pipeline and tenant-scoped staging | Dedicated environment: Secure upload pipeline and customer-scoped staging; isolation and operating boundaries are contract-defined. | Support both connected and physically transferred packages. Never trust imported payloads before validation. |
| Ch. 4 — §4.3 | Collision detection and conflict arbitration | Synchronization engine and conflict-resolution policy | Platform service | Compact/local configuration: Single-install sync/import conflict handling; enterprise-scale configuration: Controlled multi-team reconciliation | Concurrent tenant-scoped synchronization | Dedicated environment: Concurrent customer-scoped synchronization; isolation and operating boundaries are contract-defined. | Do not silently apply last-write-wins to topology, connectivity, or approved records. Define conflict classes and human review. |
| Ch. 4 — §4.4–4.6 | Synchronization audit, physical transfer traceability and security guarantees | Audit/event history and sync provenance | Platform service | Compact/local configuration: Local audit history; enterprise-scale configuration: Detailed chain of custody and audit | Tenant-aware audit and retention | Dedicated environment: customer-specific audit and retention; isolation and operating boundaries are contract-defined. | Retain actor, device, package, timestamps, validation outcome, and approval. Security guarantees require threat model and tests. |
| Ch. 5 — §5.1 | OTDR .SOR ingestion, parsing, storage and association with network assets | OTDR adapter, measurement repository and asset association | Optional module | Compact/local configuration: Optional; enterprise-scale configuration: Strong fit for telecom operations | Optional managed ingestion | Dedicated environment: Optional managed ingestion; isolation and operating boundaries are contract-defined. | Vendor/file compatibility, calibration metadata, trace interpretation, and provenance need test corpus. |
| Ch. 5 — §5.2 | Incidents, work orders, geospatial impact and affected circuits | Incident/work management and network impact analysis | Core workflow + advanced analysis | Compact/local configuration: Essential incident/work-order workflow; enterprise-scale configuration: Full workflow and operational integration | Tenant-scoped workflow and notifications | Dedicated environment: customer-scoped workflow and notifications; isolation and operating boundaries are contract-defined. | Separate basic incident tracking from advanced topology-based impact computation. |
| Ch. 5 — §5.3 | MapLibre vector tiles, NOC/video wall and high-performance rendering | GIS workspace, tile services, optional NOC presentation mode | Core GIS + optional NOC module | Compact/local configuration: Standard map workspace; enterprise-scale configuration: NOC mode when required | Web workspace; optional operational display | Dedicated environment: Web workspace; optional operational display; isolation and operating boundaries are contract-defined. | Video-wall geometry and 60 FPS are not universal requirements. Benchmark on representative devices/data. |
| Ch. 6 — §6.1 | RBAC, RLS, MFA, password/session policies, audit and break-glass | Identity, authorization, policy enforcement and audit | Platform service | Compact/local configuration: Local accounts and role permissions; enterprise-scale configuration: Enterprise SSO/MFA, scoped roles, emergency access governance | Tenant-aware identity, isolation, MFA and audit | Dedicated environment: customer-specific identity, isolation, MFA and audit; isolation and operating boundaries are contract-defined. | RLS is one possible defense layer, not a substitute for service authorization. Break-glass requires strict approval, time limits, and immutable audit. |
| Ch. 6 — §6.2 | Physical firewall, security validation and incident response plan | Security integration boundary and operational security procedures | Deployment profile + platform service | Compact/local configuration: Host firewall guidance; enterprise-scale configuration: Customer firewall/UTM integration and IRP | Cloud edge controls and provider/customer shared-responsibility model | Dedicated environment: Cloud edge controls and provider/customer shared-responsibility model; isolation and operating boundaries are contract-defined. | Hardware firewall brand/model is not a product dependency. Define threat model and security test plan per profile. |
| Ch. 6 — §6.3 | Secure WAN streaming, local cache fallback and encryption at rest | Secure transport, offline cache, storage encryption | Platform service + deployment profile | Compact/local configuration: Local TLS/storage controls as supported; enterprise-scale configuration: Private WAN, disconnected mode, customer key policy | Managed TLS, storage encryption and key management | Dedicated environment: Managed TLS, storage encryption and key management; isolation and operating boundaries are contract-defined. | Clarify which data is cached, cache expiry, device encryption, key custody, and offline revocation behavior. |
| Ch. 6 — §6.4 | Grafana-based monitoring and application telemetry | Observability interfaces and metrics | Platform service | Compact/local configuration: Local health/metrics; enterprise-scale configuration: Customer monitoring integration or bundled stack | Central platform observability | Dedicated environment: Central platform observability; isolation and operating boundaries are contract-defined. | Grafana is a candidate integration, not mandatory in every installation. Avoid leaking tenant/customer data in telemetry. |
| Ch. 6 — §6.5–6.6 | Backup, retention, integrity checks, restore, RPO/RTO and PRA scope | Backup/restore services and disaster-recovery procedures | Platform service + deployment profile | Compact/local configuration: Simple tested local backup/restore; enterprise-scale configuration: Customer-defined backup, off-host copy, DR tests | Automated tenant-aware backups and recovery | Dedicated environment: Automated customer-specific backups and recovery; isolation and operating boundaries are contract-defined. | Define RPO/RTO per tier only after workload, storage, and recovery tests. Snapshots alone are not a backup strategy. |
| Ch. 7 — §7.1–7.4 | Passive/active equipment inventory, internal optical equipment, patching plans, As-Built export | Extended asset inventory and optical equipment management | Core inventory + optional advanced inventory | Compact/local configuration: Core inventory; advanced fields by package; enterprise-scale configuration: Full inventory and customer-specific schemas | Same capability, tenant-isolated | Dedicated environment: Same capability, tenant-isolated; isolation and operating boundaries are contract-defined. | Keep asset classes extensible. Avoid embedding one customer's naming conventions and equipment catalog in the core. |
| Ch. 7 — §7.3 | High-resolution raster basemaps, local tile generation/indexing and Air-Gapped ingestion | Raster data catalog, tile serving and geospatial ingestion | Core GIS service / optional data capability | Compact/local configuration: Local raster sources; enterprise-scale configuration: Offline raster catalog and controlled ingestion | Hosted tile/data services with licensing controls | Dedicated environment: Hosted tile/data services with licensing controls; isolation and operating boundaries are contract-defined. | Support local/customer-owned datasets and multiple providers; validate formats, CRS, licensing, and storage costs. |
| Ch. 8 — §8.1–8.2 | Network extension projects, schedules/Gantt, budgets and progress | Project planning and construction management | Optional module or phased core workflow | Compact/local configuration: Basic project tracking; enterprise-scale configuration: Advanced project governance and integration | Tenant-scoped projects and scalable reporting | Dedicated environment: customer-scoped projects and scalable reporting; isolation and operating boundaries are contract-defined. | Financial controls, approval paths, currencies, and project templates are configurable; do not assume one customer process. |
| Ch. 8 — §8.3 | Cable capacity, saturation alerts and demand forecasting | Capacity/utilization analytics and forecasting | Core basic capacity + optional forecasting | Compact/local configuration: Basic capacity; enterprise-scale configuration: Advanced scenario and threshold governance | Tenant-aware analytics | Dedicated environment: customer-specific analytics; isolation and operating boundaries are contract-defined. | Separate measured capacity from forecast estimates; expose assumptions, data freshness, and confidence. |
| Ch. 8 — §8.4 | Connection/service request lifecycle and approval queue | Serviceability/request workflow | Optional module / integration capability | Compact/local configuration: Optional; enterprise-scale configuration: Integrate with enterprise OSS/BSS and approval workflows | Tenant-aware request workflow and API | Dedicated environment: customer-specific request workflow and API; isolation and operating boundaries are contract-defined. | Customer-specific request states and SLA policies must be configurable. |
| Ch. 8 — §8.5 | Requirement coverage summary | Product requirement traceability | Platform governance practice | Compact/local configuration: Same; enterprise-scale configuration: Same | Same | Dedicated environment: Same; isolation and operating boundaries are contract-defined. | Maintain traceability from source requirement to release scope and acceptance evidence. |
| Ch. 9 — §9.1–9.2 | Executive dashboards, KPI definitions, periodic calculations and NOC views | Reporting, KPI engine and dashboards | Core reporting + optional advanced KPI packs | Compact/local configuration: Standard operational KPIs; enterprise-scale configuration: Configurable governance and executive/NOC dashboards | Tenant-scoped dashboards and scheduled computation | Dedicated environment: customer-scoped dashboards and scheduled computation; isolation and operating boundaries are contract-defined. | KPI formulas, targets, and aggregation rules must be explicit, versioned, and configurable. |
| Ch. 9 — §9.3 | Incident heatmaps, risk factors, cache and hotspots | Spatial operational analytics | Optional module | Compact/local configuration: Optional; enterprise-scale configuration: Useful for large operational networks | Optional tenant-scoped analytics | Dedicated environment: Optional customer-scoped analytics; isolation and operating boundaries are contract-defined. | Validate statistical method, spatial resolution, bias, data sufficiency, and cache invalidation. |
| Ch. 9 — §9.4–9.5 | NOC dashboard and video-wall composition | NOC workspace / operational display | Optional module | Compact/local configuration: Not baseline for compact installations; enterprise-scale configuration: Enterprise option | Optional cloud operations view | Dedicated environment: Optional cloud operations view; isolation and operating boundaries are contract-defined. | Screen count, display layout, named NOC, and customer KPIs remain deployment/customer configuration. |

## 3. Cross-cutting capability allocation

| Capability | Product ownership | On-Premises | Cloud SaaS | Dedicated / Private Cloud |
|---|---|---|---|---|
| Physical network inventory | Shared core | Compact/local: Included baseline; enterprise-scale: Included baseline | Included baseline | Dedicated environment: Included baseline; service boundaries are contract-defined. |
| Logical connectivity and end-to-end trace | Shared core | Compact/local: Included baseline; enterprise-scale: Included baseline | Included baseline | Dedicated environment: Included baseline; service boundaries are contract-defined. |
| 2D GIS workspace and spatial search | Shared core | Compact/local: Included baseline; enterprise-scale: Included baseline | Included baseline | Dedicated environment: Included baseline; service boundaries are contract-defined. |
| Data quality and validation | Shared platform service | Compact/local: Essential rules; enterprise-scale: Configurable governance | Tenant-aware rules and execution | Dedicated environment: customer-specific rules and execution; service boundaries are contract-defined. |
| Identity and authorization | Shared platform service | Compact/local: Local identity; enterprise-scale: Enterprise identity/SSO options | Tenant-aware identity | Dedicated environment: customer-specific identity; service boundaries are contract-defined. |
| Audit and provenance | Shared platform service | Compact/local: Local audit; enterprise-scale: Centralized customer audit | Tenant-aware audit | Dedicated environment: customer-specific audit; service boundaries are contract-defined. |
| Import/export and adapters | Shared platform service | Compact/local: File-based/local; enterprise-scale: Controlled enterprise integrations | API and managed integrations | Dedicated environment: API and managed integrations; service boundaries are contract-defined. |
| Offline field synchronization | Shared service + field module | Compact/local: Optional; enterprise-scale: Supported, including disconnected transfer | Offline client with later synchronization | Dedicated environment: Offline client with later synchronization; service boundaries are contract-defined. |
| Incidents and work orders | Shared domain module | Compact/local: Basic workflow; enterprise-scale: Advanced workflow/integration | Tenant-scoped workflow | Dedicated environment: customer-scoped workflow; service boundaries are contract-defined. |
| OTDR analysis | Optional module | Compact/local: Optional; enterprise-scale: Optional/advanced | Optional | Dedicated environment: Optional; service boundaries are contract-defined. |
| Capacity and forecasting | Core basic capacity + optional advanced analytics | Compact/local: Basic/optional advanced; enterprise-scale: Advanced option | Advanced option | Dedicated environment: Advanced option; service boundaries are contract-defined. |
| Projects and construction | Optional/phased domain module | Compact/local: Basic/optional; enterprise-scale: Advanced | Advanced | Dedicated environment: Advanced; service boundaries are contract-defined. |
| Raster and 3D context | GIS capability + optional modules | Compact/local: Local sources/optional; enterprise-scale: Customer-hosted/optional | Hosted/optional | Dedicated environment: Hosted/optional; service boundaries are contract-defined. |
| NOC/video wall | Optional experience module | Compact/local: Not baseline; enterprise-scale: Optional | Optional | Dedicated environment: Optional; service boundaries are contract-defined. |
| Backup, restore and observability | Shared platform service implemented per profile | Compact/local: Local tools; enterprise-scale: Enterprise operations | Managed platform operations | Dedicated environment: Managed platform operations; service boundaries are contract-defined. |
| Tenant provisioning and isolation | Cloud platform capability; avoid burdening Pro | Compact/local: Not required; enterprise-scale: Organizational scoping; dedicated boundary by default | Mandatory | Dedicated environment: Mandatory; service boundaries are contract-defined. |

## 4. What must remain configurable, not hard-coded

The following DAT details belong in configuration, customer extensions, or deployment manifests:

- Geographic region, route lengths, sites, districts, and named locations.
- Customer-specific roles, organizational hierarchy, and console assignments.
- Asset codes, cable naming conventions, equipment catalogs, and status vocabularies.
- Coordinate reference systems and transformation rules per dataset.
- Incident severity, work-order states, approval paths, and escalation policies.
- KPI formulas, thresholds, reporting periods, and dashboard layouts.
- Raster sources, basemap licensing, tile coverage, and local cache policy.
- Firewall, hypervisor, server, storage, and network hardware choices.
- Retention periods, backup schedules, RPO/RTO, and security policies.
- External system endpoints, credentials, file formats, and integration mappings.

Configuration must itself be versioned, validated, permission-controlled, and auditable. Customer extensions must not silently fork the shared domain model.

## 5. Claims and design statements requiring validation

The following source statements must not be copied into product marketing, SLAs, or technical guarantees without evidence:

| DAT statement / design assumption | Why it needs validation | Required evidence |
|---|---|---|
| “Absolute immunity” from cyberattacks | No architecture can guarantee absolute immunity | Threat model, security architecture review, penetration tests, vulnerability process, incident exercises |
| 60 FPS video-wall rendering | Depends on hardware, browser, data volume, layers, and display resolution | Reproducible benchmark with published dataset/device profile and percentile frame-time results |
| Spatial queries under 50 ms | Depends on query shape, data volume, indexes, cache, concurrency, and hardware | Representative benchmark with p50/p95/p99 and dataset size |
| Full-stack recovery under 10 minutes | Depends on failure mode, backup location, data volume, and infrastructure | Timed restore drills for defined failure scenarios, with integrity checks |
| Snapshots as backup/resilience | Snapshot may share failure domain and may not provide independent recovery | Independent backup copies, retention, restore tests, and recovery runbooks |
| Container isolation as sufficient security | Containers share host kernel and need layered controls | Threat model, least privilege, network policy, host hardening, image scanning, runtime tests |
| Offline synchronization without data loss | Conflicts and stale records require explicit semantics | Interrupted-sync, duplicate, concurrent-edit, conflict, and device-loss test suite |
| Automatic alternate optical route | A graph path may violate optical, capacity, equipment, or operational constraints | Domain constraints, validated topology fixtures, engineering review, and simulation tests |
| Air-Gapped operation | Offline install, patch, licensing, telemetry, and support processes all matter | Repeatable clean-room install/upgrade and recovery exercises with no outbound access |

## 6. Architecture principles extracted from the traceability exercise

The following items are historical recommendations from the original traceability exercise. Their current authority and disposition are determined by ADR-001–ADR-012; this list is not a competing decision register:

1. Keep one shared domain core and one release line across On-Premises, Cloud SaaS, and Dedicated / Private Cloud.
2. Start as a modular monolith with explicit module boundaries; extract services only when evidence justifies it.
3. Make physical inventory and logical connectivity separate but linked authoritative models.
4. Treat network connectivity as a graph/domain model; geometry intersection alone must never establish optical connectivity.
5. Make data quality, audit, provenance, and import validation foundational shared services.
6. Build tenant context into Cloud SaaS contracts and tests from the beginning; keep On-Premises customer-controlled and provide a dedicated customer environment/data plane for Dedicated / Private Cloud.
7. Keep field/offline behavior in a dedicated workflow with explicit conflict classes and approval.
8. Treat OTDR, advanced forecasting, 3D digital twin, heatmaps, and NOC/video wall as optional/phased modules rather than prerequisites for the first usable core.
9. Keep infrastructure choices behind deployment profiles and avoid cloud-provider or hypervisor dependencies in domain code.
10. Convert all numeric performance/recovery targets into testable service objectives only after representative benchmarks and recovery drills.

## 7. Remaining product and validation questions

The original DAT is a technical proposal and does not, by itself, settle the following matters. Some architectural questions have since been assigned to and accepted through ADR-001–ADR-012; remaining release, interoperability, evidence, and validation work must be tracked separately:

- The authoritative telecom asset/connectivity information model and its extension strategy.
- The precise standards and exchange profiles required for interoperability.
- Multi-tenant isolation model and proof strategy for Cloud.
- Supported database versions and upgrade/migration policy; the DAT references PostgreSQL 14 and 16 in different sections.
- Whether pgRouting is sufficient for the required network graph semantics and scale.
- OTDR vendor formats, trace interpretation, and supported measurement workflows.
- Offline synchronization semantics for concurrent edits and approvals.
- Data residency, key custody, retention, and shared-responsibility boundaries in Cloud.
- Commercial edition entitlements (including Pro and Enterprise) and their supported combinations with each deployment model.
- Quantified workload profiles, scale targets, and acceptance datasets for performance testing.

## 8. Current follow-up sequence

1. Maintain traceability from the DAT source requirements to the canonical domain model and the owning ADRs; do not treat the DAT's customer-specific assumptions as universal product requirements.
2. Resolve remaining product-release questions, including standards/interoperability profiles, edition/deployment compatibility, supported integrations, and quantified workload profiles.
3. Define representative synthetic datasets and validation evidence for the accepted architecture; execution requires a separately authorized scope.
4. Update this matrix only when traceable source interpretation, product scope, or approved ADR semantics change.

**Status reminder:** This matrix is a product architecture interpretation of the source DAT. It is not evidence that any listed feature has been implemented, deployed, or validated.


## 9. ADR and scenario traceability supplement

The [ADR Invariant-to-Scenario Traceability Crosswalk](adr-invariant-scenario-traceability-crosswalk.md) adds a product-level mapping from DAT source chapters to owning ADRs, canonical domain sections, scenario references, and deployment qualifications. It supplements, and does not replace, the source-chapter matrix above.

The crosswalk identifies primary ADR ownership for DAT chapters 1–9, canonical domain model section ownership, existing DM and ADR-specific validation requirement references, direct/partial/indirect/missing scenario coverage, and deployment-profile qualifications.

**Traceability status:** Row-level product mapping is now provided for all 30 structured source rows in §2 in the [ADR Invariant-to-Scenario Traceability Crosswalk](adr-invariant-scenario-traceability-crosswalk.md) §10, including owning ADRs, canonical concepts, candidate scenarios, fixture packs, and evidence classes. The original customer-study source remains unchanged. No customer-study assumption is promoted to a universal product requirement by this supplement.
