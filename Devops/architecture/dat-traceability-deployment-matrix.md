# AVERGEO Fiber — DAT Traceability & Deployment Applicability Matrix

**Status:** Architecture analysis / proposed product mapping (v0.1)  
**Branch:** `foundation/technical-baseline`  
**Source document:** `docs/markdown/ANNEXE A – SCHÉMA DES RELATIONS ENTRE ENTITÉS MCD Simplifié.md`  
**Source blob SHA:** `995f7d219f3eda2ee8c464fa74dd0c77e5e86bfc`  
**Related baseline:** `Devops/architecture/architecture-foundation-product-capability-map.md`

## 1. Purpose and interpretation rules

This matrix maps the nine chapters of the original DAT to the reusable AVERGEO Fiber product architecture and its three deployment profiles.

It does not claim that the DAT capabilities have been implemented or validated. The source is a customer-specific technical proposal. Its requirements are retained as traceable inputs, while customer topology, organization, infrastructure, performance figures, and operational assumptions are not automatically global product requirements.

### Classification

- **Core:** reusable capability belonging to the shared product core.
- **Optional module:** valuable capability that can be packaged and enabled according to edition, customer need, and release scope.
- **Platform service:** cross-cutting capability required by multiple modules.
- **Deployment profile:** infrastructure or operational behavior specific to Pro, Enterprise On-Premise, or Cloud.
- **Customer-specific:** configuration, roles, geography, topology, hardware, or workflow that must remain data/configuration rather than product code.
- **Validate:** source statement requiring proof, clarification, or a measurable acceptance test before becoming a commitment.

### Deployment profiles

- **Pro:** local/customer-managed installation, normally one organization and a compact operational footprint.
- **Enterprise:** customer-controlled On-Premise environment, including private-network and Air-Gapped variants.
- **Cloud:** hosted multi-tenant service with tenant isolation and automated platform operations.

A profile label indicates applicability, not that the capability is already implemented or commercially included.

## 2. Chapter-by-chapter traceability matrix

| DAT source | Source capability / requirement | AVERGEO product mapping | Classification | Pro | Enterprise | Cloud | Key treatment / validation |
|---|---|---|---|---|---|---|---|
| Ch. 1 — §1.1–1.2 | Hypervisor/VM hosting, Docker packaging, internal network, production and backup separation | Deployment packaging, runtime topology, infrastructure adapters | Deployment profile | Simplified local package | Full customer-controlled deployment; Air-Gapped package | Cloud-native runtime and managed operations | Do not hard-code Proxmox/VMware or Docker Compose into the domain core. Select and test a deployment matrix per profile. |
| Ch. 1 — §1.3 | Browser → Nginx → GeoDjango/API → PostgreSQL/PostGIS → GeoJSON → MapLibre request flow | Web/API, application services, spatial persistence, map client | Core architecture pattern | Same API/domain behavior | Same, with enterprise edge/security controls | Same, behind cloud ingress and tenant context | Framework and database versions remain open decisions; define API contracts independently of the chosen stack. |
| Ch. 1 — §1.4 | Different management and NOC interfaces; role-driven views; dashboards and As-Built approval | Role-aware workspace, configurable dashboards, review/approval workflow | Core + optional NOC workspace | Configurable roles and dashboards | Enterprise roles, organizational scopes, approval separation | Tenant-scoped roles and dashboards | Arzew/NOC locations, named roles, and 4×4 video-wall layout are customer-specific configuration. |
| Ch. 1 — §1.5–1.6 | Isolation, reproducible deployment, monitoring, infrastructure telemetry | Security baseline, deployment automation, observability | Platform service + deployment profile | Local health and diagnostics | Infrastructure/application monitoring; offline operations | Central monitoring, tenant-aware diagnostics | Reject “absolute immunity” and fixed recovery claims. Validate isolation, image provenance, health checks, and recovery tests. |
| Ch. 2 — §2.1–2.4 | Physical assets separated from logical fibers/connections; cable→tube→fiber hierarchy; chambers, closures, cassettes, splices; spatial references | Authoritative network inventory and physical/logical connectivity model | Core | Full core model | Full core model with customer extensions | Same model with tenant boundary | Keep physical geometry distinct from connectivity graph. CRS is dataset metadata/configuration, not a single global hard-coded CRS. |
| Ch. 2 — §2.5–2.6 | Database business rules, splice integrity, spatial indexes and query optimization | Domain validation, topology/data-quality rules, spatial persistence | Core + platform service | Essential validation and indexing | Configurable validation profiles and audit | Same, tenant-aware execution and observability | Recast DB triggers as implementation options; test rules at service/database boundaries and benchmark realistic workloads. |
| Ch. 3 — §3.1 | Logical circuits and inter-site services | Logical service and circuit model | Core | Core circuit representation | Extended service and organizational modelling | Tenant-scoped circuits/services | Customer protocol names and circuit taxonomy should be configurable extensions. |
| Ch. 3 — §3.2–3.3 | pgRouting graph, offline path calculation, end-to-end circuit documentation | Connectivity graph, trace engine, route analysis and circuit documentation | Core | Local graph computation | Private/Air-Gapped graph computation | Tenant-scoped graph queries and scalable compute | pgRouting is a candidate, not a mandatory product dependency. Define graph semantics and correctness tests before choosing engine. |
| Ch. 3 — §3.4 | Failure simulation and alternate route/failover calculation | Resilience analysis and network impact/simulation module | Optional module (advanced network intelligence) | Optional, based on local capacity | Strong fit for critical networks | Optional, tenant-isolated compute | Distinguish analytical alternate-path suggestions from automatic operational failover. Validate constraints, capacity, and optical feasibility. |
| Ch. 4 — §4.1 | PWA, offline assets, IndexedDB and local field data | Field application and offline work packages | Optional module + platform service | Optional field client | Important for disconnected/private field environments | Offline client synchronizing to hosted service | Offline is a complete workflow with local security, quotas, sync state, and device lifecycle—not just browser caching. |
| Ch. 4 — §4.2 | Secure ingestion, transfer protocol and quarantine station | Import/synchronization pipeline, quarantine, validation and approval | Platform service | Local import and validation | Controlled transfer station for Air-Gapped workflows | Secure upload pipeline and tenant-scoped staging | Support both connected and physically transferred packages. Never trust imported payloads before validation. |
| Ch. 4 — §4.3 | Collision detection and conflict arbitration | Synchronization engine and conflict-resolution policy | Platform service | Single-install sync/import conflict handling | Controlled multi-team reconciliation | Concurrent tenant-scoped synchronization | Do not silently apply last-write-wins to topology, connectivity, or approved records. Define conflict classes and human review. |
| Ch. 4 — §4.4–4.6 | Synchronization audit, physical transfer traceability and security guarantees | Audit/event history and sync provenance | Platform service | Local audit history | Detailed chain of custody and audit | Tenant-aware audit and retention | Retain actor, device, package, timestamps, validation outcome, and approval. Security guarantees require threat model and tests. |
| Ch. 5 — §5.1 | OTDR .SOR ingestion, parsing, storage and association with network assets | OTDR adapter, measurement repository and asset association | Optional module | Optional | Strong fit for telecom operations | Optional managed ingestion | Vendor/file compatibility, calibration metadata, trace interpretation, and provenance need test corpus. |
| Ch. 5 — §5.2 | Incidents, work orders, geospatial impact and affected circuits | Incident/work management and network impact analysis | Core workflow + advanced analysis | Essential incident/work-order workflow | Full workflow and operational integration | Tenant-scoped workflow and notifications | Separate basic incident tracking from advanced topology-based impact computation. |
| Ch. 5 — §5.3 | MapLibre vector tiles, NOC/video wall and high-performance rendering | GIS workspace, tile services, optional NOC presentation mode | Core GIS + optional NOC module | Standard map workspace | NOC mode when required | Web workspace; optional operational display | Video-wall geometry and 60 FPS are not universal requirements. Benchmark on representative devices/data. |
| Ch. 6 — §6.1 | RBAC, RLS, MFA, password/session policies, audit and break-glass | Identity, authorization, policy enforcement and audit | Platform service | Local accounts and role permissions | Enterprise SSO/MFA, scoped roles, emergency access governance | Tenant-aware identity, isolation, MFA and audit | RLS is one possible defense layer, not a substitute for service authorization. Break-glass requires strict approval, time limits, and immutable audit. |
| Ch. 6 — §6.2 | Physical firewall, security validation and incident response plan | Security integration boundary and operational security procedures | Deployment profile + platform service | Host firewall guidance | Customer firewall/UTM integration and IRP | Cloud edge controls and provider/customer shared-responsibility model | Hardware firewall brand/model is not a product dependency. Define threat model and security test plan per profile. |
| Ch. 6 — §6.3 | Secure WAN streaming, local cache fallback and encryption at rest | Secure transport, offline cache, storage encryption | Platform service + deployment profile | Local TLS/storage controls as supported | Private WAN, disconnected mode, customer key policy | Managed TLS, storage encryption and key management | Clarify which data is cached, cache expiry, device encryption, key custody, and offline revocation behavior. |
| Ch. 6 — §6.4 | Grafana-based monitoring and application telemetry | Observability interfaces and metrics | Platform service | Local health/metrics | Customer monitoring integration or bundled stack | Central platform observability | Grafana is a candidate integration, not mandatory in every installation. Avoid leaking tenant/customer data in telemetry. |
| Ch. 6 — §6.5–6.6 | Backup, retention, integrity checks, restore, RPO/RTO and PRA scope | Backup/restore services and disaster-recovery procedures | Platform service + deployment profile | Simple tested local backup/restore | Customer-defined backup, off-host copy, DR tests | Automated tenant-aware backups and recovery | Define RPO/RTO per tier only after workload, storage, and recovery tests. Snapshots alone are not a backup strategy. |
| Ch. 7 — §7.1–7.4 | Passive/active equipment inventory, internal optical equipment, patching plans, As-Built export | Extended asset inventory and optical equipment management | Core inventory + optional advanced inventory | Core inventory; advanced fields by package | Full inventory and customer-specific schemas | Same capability, tenant-isolated | Keep asset classes extensible. Avoid embedding one customer's naming conventions and equipment catalog in the core. |
| Ch. 7 — §7.3 | High-resolution raster basemaps, local tile generation/indexing and Air-Gapped ingestion | Raster data catalog, tile serving and geospatial ingestion | Core GIS service / optional data capability | Local raster sources | Offline raster catalog and controlled ingestion | Hosted tile/data services with licensing controls | Support local/customer-owned datasets and multiple providers; validate formats, CRS, licensing, and storage costs. |
| Ch. 8 — §8.1–8.2 | Network extension projects, schedules/Gantt, budgets and progress | Project planning and construction management | Optional module or phased core workflow | Basic project tracking | Advanced project governance and integration | Tenant-scoped projects and scalable reporting | Financial controls, approval paths, currencies, and project templates are configurable; do not assume one customer process. |
| Ch. 8 — §8.3 | Cable capacity, saturation alerts and demand forecasting | Capacity/utilization analytics and forecasting | Core basic capacity + optional forecasting | Basic capacity | Advanced scenario and threshold governance | Tenant-aware analytics | Separate measured capacity from forecast estimates; expose assumptions, data freshness, and confidence. |
| Ch. 8 — §8.4 | Connection/service request lifecycle and approval queue | Serviceability/request workflow | Optional module / integration capability | Optional | Integrate with enterprise OSS/BSS and approval workflows | Tenant-aware request workflow and API | Customer-specific request states and SLA policies must be configurable. |
| Ch. 8 — §8.5 | Requirement coverage summary | Product requirement traceability | Platform governance practice | Same | Same | Same | Maintain traceability from source requirement to release scope and acceptance evidence. |
| Ch. 9 — §9.1–9.2 | Executive dashboards, KPI definitions, periodic calculations and NOC views | Reporting, KPI engine and dashboards | Core reporting + optional advanced KPI packs | Standard operational KPIs | Configurable governance and executive/NOC dashboards | Tenant-scoped dashboards and scheduled computation | KPI formulas, targets, and aggregation rules must be explicit, versioned, and configurable. |
| Ch. 9 — §9.3 | Incident heatmaps, risk factors, cache and hotspots | Spatial operational analytics | Optional module | Optional | Useful for large operational networks | Optional tenant-scoped analytics | Validate statistical method, spatial resolution, bias, data sufficiency, and cache invalidation. |
| Ch. 9 — §9.4–9.5 | NOC dashboard and video-wall composition | NOC workspace / operational display | Optional module | Not a default Pro requirement | Enterprise option | Optional cloud operations view | Screen count, display layout, named NOC, and customer KPIs remain deployment/customer configuration. |

## 3. Cross-cutting capability allocation

| Capability | Product ownership | Pro | Enterprise | Cloud |
|---|---|---|---|---|
| Physical network inventory | Shared core | Included baseline | Included baseline | Included baseline |
| Logical connectivity and end-to-end trace | Shared core | Included baseline | Included baseline | Included baseline |
| 2D GIS workspace and spatial search | Shared core | Included baseline | Included baseline | Included baseline |
| Data quality and validation | Shared platform service | Essential rules | Configurable governance | Tenant-aware rules and execution |
| Identity and authorization | Shared platform service | Local identity | Enterprise identity/SSO options | Tenant-aware identity |
| Audit and provenance | Shared platform service | Local audit | Centralized customer audit | Tenant-aware audit |
| Import/export and adapters | Shared platform service | File-based/local | Controlled enterprise integrations | API and managed integrations |
| Offline field synchronization | Shared service + field module | Optional | Supported, including disconnected transfer | Offline client with later synchronization |
| Incidents and work orders | Shared domain module | Basic workflow | Advanced workflow/integration | Tenant-scoped workflow |
| OTDR analysis | Optional module | Optional | Optional/advanced | Optional |
| Capacity and forecasting | Core basic capacity + optional advanced analytics | Basic/optional advanced | Advanced option | Advanced option |
| Projects and construction | Optional/phased domain module | Basic/optional | Advanced | Advanced |
| Raster and 3D context | GIS capability + optional modules | Local sources/optional | Customer-hosted/optional | Hosted/optional |
| NOC/video wall | Optional experience module | Not baseline | Optional | Optional |
| Backup, restore and observability | Shared platform service implemented per profile | Local tools | Enterprise operations | Managed platform operations |
| Tenant provisioning and isolation | Cloud platform capability; avoid burdening Pro | Not required | Organizational scoping; dedicated boundary by default | Mandatory |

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

## 6. Architecture decisions extracted from the traceability exercise

These are proposed decisions for review, not yet final ADR approvals:

1. Keep one shared domain core and one release line across Pro, Enterprise, and Cloud.
2. Start as a modular monolith with explicit module boundaries; extract services only when evidence justifies it.
3. Make physical inventory and logical connectivity separate but linked authoritative models.
4. Treat network connectivity as a graph/domain model; geometry intersection alone must never establish optical connectivity.
5. Make data quality, audit, provenance, and import validation foundational shared services.
6. Build tenant context into Cloud-facing contracts and tests from the beginning, while keeping Pro deployment single-organization and Enterprise isolation customer-controlled.
7. Keep field/offline behavior in a dedicated workflow with explicit conflict classes and approval.
8. Treat OTDR, advanced forecasting, 3D digital twin, heatmaps, and NOC/video wall as optional/phased modules rather than prerequisites for the first usable core.
9. Keep infrastructure choices behind deployment profiles and avoid cloud-provider or hypervisor dependencies in domain code.
10. Convert all numeric performance/recovery targets into testable service objectives only after representative benchmarks and recovery drills.

## 7. Gaps and follow-up research

The DAT is a technical proposal and does not, by itself, settle the following product-wide matters:

- The authoritative telecom asset/connectivity information model and its extension strategy.
- The precise standards and exchange profiles required for interoperability.
- Multi-tenant isolation model and proof strategy for Cloud.
- Supported database versions and upgrade/migration policy; the DAT references PostgreSQL 14 and 16 in different sections.
- Whether pgRouting is sufficient for the required network graph semantics and scale.
- OTDR vendor formats, trace interpretation, and supported measurement workflows.
- Offline synchronization semantics for concurrent edits and approvals.
- Data residency, key custody, retention, and shared-responsibility boundaries in Cloud.
- Edition entitlements and the commercial packaging of optional modules.
- Quantified workload profiles, scale targets, and acceptance datasets for performance testing.

## 8. Recommended sequence after this matrix

1. Approve or amend the shared-core and three-profile principles.
2. Define the canonical domain model: physical assets, fibers, splices, logical circuits, lifecycle, and identifiers.
3. Write ADRs for modularity, tenant isolation, persistence, and deployment packaging.
4. Define the first release scope around inventory, connectivity, GIS, data quality, audit, and import/export.
5. Establish representative test datasets and acceptance tests before publishing performance or recovery targets.

**Status reminder:** This matrix is a product architecture interpretation of the source DAT. It is not evidence that any listed feature has been implemented, deployed, or validated.
