# AVERGEO Fiber — GIS/SQL Architecture Extraction Review

**Status:** Static source review completed; design extraction only  
**Branch:** `foundation/technical-baseline`  
**Source reviewed:** `data-gis-review/data_gis_complet.sql`  
**Source blob reviewed:** `db84c57f476e15208e155f150c1dd18801a915a7`  
**Review date:** 2026-11-28

> This document extracts reusable engineering concepts from a customer/reference SQL design. It is not a schema migration, implementation specification, production-readiness assessment, or authorization to reproduce customer-specific material. The source SQL remains unchanged.

---

## 1. Executive assessment

The source is a broad PostgreSQL/PostGIS design for fiber-network inventory and operations. Its strongest reusable contribution is the breadth of domain relationships it brings together:

- Geospatial assets and their lifecycle/history.
- A graph-oriented network representation.
- Fiber cable, tube, core, splice, and logical-circuit relationships.
- Equipment and port inventory.
- Incidents, work orders, projects, inspections, and maintenance history.
- Optical measurements and OTDR evidence.
- Field surveys, device records, offline measurements, and synchronization conflicts.
- Audit records, role concepts, and spatially scoped access policies.
- Capacity indicators, operational metrics, and dashboard-oriented views.

These concepts align with the AVERGEO Fiber architecture direction: a shared product core, explicit physical and logical models, governed data, optional operational modules, and deployment-independent domain logic.

**The source must not be adopted wholesale.** It contains local/customer-specific catalogs and assumptions, implementation defects, incomplete security and synchronization designs, and several hard-coded operational choices. It should be treated as a source of domain questions and candidate patterns—not as a canonical product schema.

### Static inventory

| Element | Count |
|---|---:|
| Schemas | 10 |
| Tables | 71 |
| Functions | 15 |
| Triggers | 14 |
| Views | 11 |
| Explicit indexes | 41 |
| RLS policies | 11 |
| Seed-data INSERT statements | 6 |

The SQL's final notice claims 85+ tables, 10 functions, and 12 triggers. Those figures do not match the actual DDL declarations counted in this file. Counts above are static source counts, not deployed database catalog counts.

---

## 2. Classification of extracted domains

| Source domain | Reusable concept | AVERGEO classification | Product treatment |
|---|---|---|---|
| Asset registry and asset history | Stable asset identity, typed assets, parent-child relationships, spatial location, lifecycle history | **Global reusable core** | Define a canonical asset model; do not inherit the source's field names or status vocabulary without review |
| Network nodes and edges | Explicit graph vertices and links, direction/cost, spatial geometry | **Global reusable core** | Keep topology authoritative and distinct from geometry-only proximity |
| Fiber cables, tubes, cores | Hierarchical fiber inventory and capacity state | **Global reusable core** | Model physical containment and allocation with one authoritative relationship strategy |
| Splices, trays, joints, chambers | Physical connectivity and field-installation structures | **Global reusable core** | Normalize connection semantics and enforce end-to-end integrity |
| Logical circuits and fiber mapping | Services and logical paths mapped onto physical resources | **Global reusable core** | Separate logical service topology from physical plant |
| Equipment, ports, ODF and patch panels | Active/passive equipment inventory and port-level connectivity | **Core candidate / phased** | Include only the minimum inventory required by the first release; extend through modules |
| Incidents and work orders | Fault lifecycle, response, assignment, execution, and history | **Optional product extension** | Add as a dedicated operations module with configurable workflows |
| Projects, milestones, budgets, project-assets | Build/rehabilitation project lifecycle and delivery tracking | **Optional product extension** | Keep project management separate from the network's authoritative state |
| OTDR campaigns, tests, events, traces and optical budgets | Measurement evidence and optical engineering analysis | **Optional advanced extension** | Use adapters for vendor formats; preserve raw evidence and processing provenance |
| Field surveys, photos, GPS tracks and offline records | Field data capture and controlled reconciliation | **Optional product extension / platform workflow** | Design synchronization semantics before implementing offline editing |
| Audit history | Change provenance and traceability | **Shared platform capability** | Centralize audit contracts; make actor identity trustworthy and tamper-resistant |
| Roles and user records | Identity and authorization concepts | **Shared platform capability** | Use configurable RBAC/ABAC policies; do not embed source role names |
| KPI definitions, snapshots, forecasts and heatmaps | Operational analytics and derived indicators | **Optional analytics extension** | Keep formulas, thresholds, periods, and scopes versioned and configurable |
| Orthophoto footprint index | Geospatial context/catalogue | **Optional GIS capability** | Treat imagery as externally managed datasets with metadata and storage adapters |
| Dashboard configuration and views | User workspace preferences and read models | **Platform/UI capability** | Build read models from governed domain data; do not make dashboard tables authoritative |
| Local geographic and organizational reference records | Regional codes, names, hierarchy and boundaries | **Configurable reference data** | Load only through jurisdiction-specific packs or customer configuration |
| Local asset catalogs, roles, thresholds, labels and currency | Customer vocabulary and operational policy | **Customer-specific / configurable** | Never bake these values into the shared domain core |

### Global reusable core candidates

The most valuable reusable concepts are:

1. **Asset identity and lifecycle** — persistent identifiers, asset classification, parent-child links, status history, source/provenance, and geometry.
2. **Physical network topology** — nodes, edges, cables, containment, fibers, joints, and splice relationships.
3. **Logical connectivity** — circuits/services and explicit mappings to physical resources.
4. **Capacity and allocation** — available, reserved, allocated, defective, and retired resources, with consistent rules.
5. **Data governance** — validation, audit, source lineage, import reconciliation, and controlled correction.
6. **Spatial persistence** — geometry, spatial indexing, CRS metadata, and spatial validation as shared capabilities.

These are domain capabilities, not a commitment to reproduce the ten-schema organization in the source.

---

## 3. Material that must remain outside the global core

The following source elements are local, customer-specific, or policy-specific and must not become global constants:

- Geographic administrative units, local codes, names, regions, and boundaries.
- Customer organization names, site codes, network-owner labels, and contracting entities.
- Currency-specific budget fields and monetary defaults.
- French/Arabic display labels and localized role names.
- Customer hierarchy and role-to-permission assignments.
- Customer asset type catalogs, cable naming, equipment catalogs, and status labels.
- Optical acceptance thresholds, attenuation defaults, capacity thresholds, and KPI targets.
- Incident categories, severity scales, workflow states, and escalation rules.
- File-server/NAS paths, storage locations, and customer infrastructure assumptions.
- Any consultation, procurement, project, or customer-identifying metadata in the raw source.

**Required design rule:** represent these as versioned reference/configuration packages with ownership, provenance, effective dates, validation, and controlled activation. A customer configuration must not silently fork or mutate the shared domain model.

---

## 4. Mapping to the existing AVERGEO Fiber foundation

The source reinforces several decisions already recorded in the product capability map and DAT traceability matrix.

| Existing AVERGEO direction | Evidence/pattern from source | Recommended treatment |
|---|---|---|
| One shared core across Pro Local, Enterprise On-Premise/Air-Gapped, and Cloud Multi-Tenant | Domain concepts are independent of the source's customer deployment | Preserve deployment neutrality; move storage, identity, tenant context, integrations, and operations behind platform interfaces |
| Modular monolith as the initial architecture | Domains naturally group into bounded capabilities | Keep explicit module boundaries; do not create a microservice per source schema |
| Physical assets and logical connectivity are separate authoritative models | Separate asset, graph, fiber, and circuit structures | Adopt the separation; formalize cross-model invariants and stable identifiers |
| Geometry must not imply connectivity | The source uses explicit node/edge and fiber mapping records | Make graph relationships explicit and validate them independently from spatial intersections |
| Data quality, audit, provenance, and import validation are foundational | Asset history, audit events, spatial indexes, and source metadata | Elevate governance to shared platform capabilities |
| Field/offline behavior is a dedicated workflow | Device, survey, offline measurement, sync log, and conflict concepts | Define a real synchronization protocol and conflict lifecycle before product implementation |
| OTDR, forecasting, heatmaps, and advanced analytics are optional/phased | These appear as separable source domains | Keep them as optional modules with explicit edition/entitlement boundaries |
| Deployment profiles isolate infrastructure choices | NAS paths, local roles, regional scoping, and extensions are embedded in the source | Replace infrastructure assumptions with deployment adapters and configuration |
| Cloud tenant isolation must be designed from the start | The source has regional RLS but no tenant model | Add tenant/organization boundaries to Cloud-facing contracts and prove isolation with tests |

### Recommended first-release domain scope

The source supports the existing first-release direction rather than expanding it:

- Asset registry and geospatial representation.
- Physical fiber inventory and graph connectivity.
- Logical service/circuit mapping at the required baseline level.
- Import/export, validation, reconciliation, and audit.
- Basic capacity visibility derived from authoritative records.

Incidents, work orders, projects, field mobility, OTDR, advanced analytics, raster catalogues, and 3D context should remain separately scoped modules or later phases.

---

## 5. Static technical findings — defects and design risks

This is a source-level review. The SQL was not executed against a PostgreSQL instance; therefore these findings are not a migration test or runtime verification.

### 5.1 Execution blocker: forward foreign-key reference

At line 297, `sig_network.fiber_cores` declares a foreign key to `sig_network.logical_circuits(circuit_id)`, but `logical_circuits` is not created until line 364.

A clean sequential execution will fail when it reaches this reference because the referenced relation does not yet exist.

**Required correction in a future schema design:** remove the circular/forward dependency from initial table creation, create both entities first, and add the deferred relationship using a later `ALTER TABLE ... ADD CONSTRAINT`. Do not patch the reference source file as part of this review.

### 5.2 Capacity calculation and path validation

The function `check_capacity_for_request` initializes its minimum available-core count to 99,999 and does not explicitly detect an empty path. If pgRouting returns no path, the function can return a positive capacity result with an empty edge list.

Other concerns:

- The configured `reserve_cores` value is not applied to the available-core calculation.
- A route edge without a linked cable is not handled as a distinct invalid/incomplete topology condition.
- The function counts available cores per cable but does not fully prove end-to-end compatible core continuity across every edge and splice.
- Capacity thresholds may be absent; the alert function then has no robust fallback behavior.
- Alert creation uses `ON CONFLICT DO NOTHING` without a corresponding uniqueness rule for deduplicating equivalent active alerts.

**Required product rule:** no capacity approval unless a valid connected path exists and every segment satisfies resource, reserve, splice, and operational constraints.

### 5.3 Duplicate sources of truth for fiber allocation

The schema stores circuit allocation in both:

- `fiber_cores.allocated_circuit_id`
- `circuit_fiber_mapping`

Without a strict invariant or a single authoritative relationship, these can disagree.

**Recommendation:** select one canonical allocation/mapping model and expose the other representation only as a derived read model if needed.

### 5.4 Security and access-control limitations

The SQL enables row-level security on only three tables: assets, network edges, and incidents. The policies use application-defined session settings such as `app.current_role` and `app.current_wilaya`.

Risks requiring redesign:

- No tenant/organization identifier or tenant isolation boundary is represented.
- The session settings are not, by themselves, proof of authenticated identity or authorization. The application/database trust boundary must prevent untrusted callers from setting privileged values.
- Role names and regional hierarchy are hard-coded.
- The role table's permission flags are not the policy source of truth; the RLS rules duplicate authorization logic.
- The policy set is incomplete across related tables, so access to an asset may not imply safe, consistent access to its dependent network, inventory, optical, maintenance, and document records.
- The audit function is `SECURITY DEFINER`; `current_user` inside it can identify the function owner rather than the initiating application actor. Actor attribution must be explicitly and safely propagated.
- No complete identity lifecycle, session management, credential recovery, MFA, or privileged-action audit design is present in this SQL.

**Recommendation:** design authorization centrally, enforce tenant scope at every relevant repository/query boundary, and use RLS as defense in depth—not as a substitute for application authorization. Test cross-tenant reads and writes explicitly.

### 5.5 KPI correctness and reproducibility

The KPI implementation should not be treated as validated:

- The availability calculation uses incident count divided by a fixed 720-hour period; incident count is not outage duration. It does not model affected service duration, overlapping outages, or service impact.
- `critical_threshold` is stored but the snapshot function does not use it in its status calculation.
- The snapshot upsert uses a unique key containing nullable dimensions. Under standard PostgreSQL uniqueness semantics, NULL values do not conflict by default, so repeated global snapshots can create duplicates unless NULLS NOT DISTINCT or another key strategy is used.
- The function accepts a snapshot date and period but uses `CURRENT_DATE` for its incident lookback, which makes historical recalculation non-reproducible.
- The KPI view joins incidents to work orders and may multiply incident rows when one incident has multiple work orders.
- The OTDR conformity limits are embedded in a view rather than loaded from a versioned engineering profile.

**Recommendation:** define KPI contracts with explicit numerator, denominator, scope, time window, data freshness, version, and missing-data semantics. Validate each formula with known fixtures.

### 5.6 Type and model consistency

- Several functions expose BIGSERIAL/BIGINT identifiers as INT return columns or cast them to INT. This creates an avoidable overflow risk as identifiers grow.
- A cable has no authoritative geometry field in the shown model; route geometry lives on network edges and separate optical routes. The product model should explicitly decide where cable geometry is authoritative and how segments map to it.
- The polymorphic `cross_connections` design stores endpoint type plus endpoint ID without foreign keys to the target port tables. Referential integrity cannot be guaranteed by the database as written.
- The model mixes timestamp types and does not define one consistent time-zone policy.
- Statuses and categories are often hard-coded in CHECK constraints. This may be suitable for stable technical invariants, but customer policy and workflow vocabularies need versioned configuration.
- The asset-history table is a manually maintained snapshot structure; no complete versioning mechanism or trigger is shown to guarantee that every asset change creates a correct history record.

### 5.7 Offline synchronization is only a starting outline

The presence of device, sync-log, offline-measurement, and conflict tables is useful, but does not constitute a complete offline architecture.

Missing or unspecified concepts include:

- Client-generated operation IDs and idempotent replay.
- Device/user identity binding and device revocation semantics.
- Record versions, optimistic concurrency, and tombstones/deletes.
- Batch boundaries, checkpoints, retries, partial acknowledgements, and resumable synchronization.
- Conflict classification, deterministic resolution policies, approval, and full resolution history.
- Attachment upload lifecycle, integrity checks, and storage abstraction.
- Offline authorization expiry and protection against stale permissions.

**Recommendation:** specify a synchronization protocol and state machine independently of the source table layout.

### 5.8 Spatial, raster, and storage assumptions

- Geometry columns use SRID 4326 directly; the source does not establish a CRS governance model, accepted source CRS registry, transformation provenance, or per-layer accuracy policy.
- `sig_raster.orthophoto_index` is an orthophoto footprint catalogue, not a complete raster storage/processing architecture. The SQL does not create PostGIS raster support or define COG/object storage, tiling, pyramids, or raster processing.
- Documents and SOR files use filesystem/NAS paths. A product supporting local, air-gapped, and cloud deployments needs a storage abstraction, content hashes, access controls, retention, and integrity verification.
- Geometry validity, dimensionality, precision, topology rules, and positional accuracy are not comprehensively enforced.

### 5.9 Operational and commercial assumptions

- DZD-specific budget columns and currency defaults are customer/jurisdiction configuration, not global product fields.
- Localized role and display labels are embedded in reference data.
- The final notice says the database is production-ready, but the script itself contains the execution-order blocker and the functional/security gaps listed above. That notice is not evidence of production readiness.
- The extension set and PostgreSQL/PostGIS/pgRouting versions are not pinned or tested in this source.

---

## 6. Recommended canonical concepts for AVERGEO

These are proposed domain concepts, not final table names or approved ADRs.

### A. Physical asset and lifecycle
- Stable global identifier plus tenant-scoped/customer-visible identifier.
- Asset type reference and configurable attributes.
- Parent/child and containment relationships.
- Geometry with explicit CRS and positional quality metadata.
- Lifecycle state transitions, provenance, and immutable change history.

### B. Physical network graph
- Nodes and edges with explicit endpoint relationships.
- Network segment/cable identity and physical route geometry.
- Duct, subduct, tube, fiber, core, closure, joint, tray, and splice concepts as applicable.
- Validated connectivity constraints and topology diagnostics.
- Graph traversal separated from GIS spatial queries.

### C. Logical network and service
- Logical circuits/services and endpoints.
- Explicit, versioned mapping from logical paths to physical resources.
- Allocation/reservation lifecycle and capacity calculation.
- Impact analysis derived from the canonical mapping—not duplicated mutable fields.

### D. Operational workflows
- Incidents, work orders, inspections, maintenance, projects, and field tasks as bounded modules.
- Configurable workflow definitions and transition history.
- Evidence and approvals linked to authoritative assets and work records.

### E. Data governance and platform services
- Import jobs, source datasets, validation profiles, exceptions, corrections, reconciliation, and provenance.
- Central authorization and tenant context.
- Audit events with trusted actor identity.
- Storage adapters and file metadata.
- Versioned configuration and reference-data packages.
- Observability and backup/restore as deployment-specific platform services.

---

## 7. Disposition of source components

| Component | Decision |
|---|---|
| Raw SQL file | **Keep quarantined as a review source. Do not modify or copy into product migrations.** |
| Generic domain concepts | **Reuse conceptually after canonical modelling and review.** |
| Local geographic/catalogue seed data | **Exclude from global core; use jurisdiction-specific reference packs only where licensed and required.** |
| Customer roles, organization and policy | **Exclude from global core; redesign as configurable authorization and workflow policy.** |
| DZD, customer names, NAS paths, local labels | **Exclude from product-wide model and public product documentation.** |
| Functions, triggers, views, and policies | **Do not port directly. Re-specify, test, and implement against approved domain invariants.** |
| OTDR, mobile, projects, forecasts, heatmaps | **Retain as optional/phased capability candidates.** |

---

## 8. Follow-up architecture decisions

Before implementation, the following ADRs or equivalent decisions should be resolved:

1. Canonical asset identity, lifecycle, and temporal history.
2. Physical graph model and topology validation rules.
3. Fiber containment, splice continuity, and logical-to-physical allocation.
4. Capacity semantics, reserve policy, and no-path behavior.
5. Tenant/organization isolation and authorization model across all deployment profiles.
6. Audit actor identity, event immutability, and retention.
7. Offline synchronization protocol and conflict state machine.
8. CRS governance, geometry quality, and raster/imagery storage.
9. Document/object storage abstraction for local, air-gapped, and cloud.
10. Configuration/reference-data packaging and versioning.
11. Optional module boundaries and edition entitlements.
12. Supported database/extension versions, migration strategy, and reproducible deployment tests.

## 9. Evidence and implementation status

| Statement | Status |
|---|---|
| The source contains the listed DDL objects | **Observed in source** |
| The extracted domain concepts are relevant to a fiber-network product | **Inferred / proposed** |
| The source SQL executes successfully | **Not verified; static review found a forward-reference blocker** |
| The source is production-ready | **Not established** |
| AVERGEO has implemented these capabilities | **Not established by this review** |
| AVERGEO has validated performance, security, offline sync, or optical calculations | **Not established by this review** |

---

## 10. Conclusion

The source is valuable as a **domain coverage reference**, especially for the relationship between geospatial assets, physical fiber topology, logical services, maintenance, optical evidence, and field operations.

Its value to AVERGEO Fiber is in the concepts and the questions it exposes—not in the exact schema, seed data, role model, thresholds, functions, or deployment assumptions.

The recommended path is to use this extraction as an input to the canonical domain model and the pending ADRs, then design clean product-owned migrations only after those decisions are reviewed. No source SQL was modified, no product code was changed, and no merge to `main` was performed.
