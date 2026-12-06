# AVERGEO Fiber — Controlled Delivery Framework for G3–G6

**Record ID:** DELIVERY-G3-G6-001  
**Version:** 0.1.0  
**Date:** 2026-12-06  
**Status:** Planning baseline — downstream gates blocked until prerequisite gates pass  
**Applies to:** Implementation Readiness & Validation Plan, ADR-001–ADR-012, G1-P0-SPEC-001 v1.0.0 and G2-READINESS-001  
**Purpose:** Define one bounded delivery path from technical design to release, preventing repeated planning and preventing a documentation gate from being mistaken for an implementation or release gate.

## 1. Gate dependency rule

The mandatory sequence is G2 → G3 → G4 → G5 → G6. A later package may be prepared as a draft, but it cannot be approved or executed while its prerequisite gate is open.

- G3 may begin only after G2 is explicitly accepted.
- G4 implementation may begin only after G3 technical design is approved and G4 scope is explicitly authorized.
- G5 test execution may begin only after implementation scope and test authorization are approved.
- G6 release may begin only after required verification evidence is complete and release authorization is explicitly recorded.

This document does not pass any gate, authorize code, database changes, tests, deployment or release.

## 2. First-release product baseline

The bounded first-release target is the customer-controlled On-Premises product for one customer organization, with tenant isolation and server-side authorization retained as mandatory invariants.

### Included capability objective

1. Governed asset identity, external identifiers, ownership/responsibility and lifecycle.
2. Explicit physical topology, network segments, routes, cable installation/traversal and containment.
3. Cable construction, Fiber identity, typed connection points, splices, terminations, connector mating, patch connections and passive paths.
4. Explainable physical fiber tracing.
5. Logical circuits, explicit physical mappings, resource allocations and capacity controls.
6. 2D fiber-network GIS with explicit CRS, source/derived representation lineage and purpose-specific quality metadata.
7. Tenant, organization, identity, authorization and security audit foundations.
8. Temporal history, provenance and governed correction.
9. Staged import, validation, reconciliation and explicit commit.
10. Evidence metadata and binary storage abstraction with integrity/access controls.
11. Operational reporting and authorized data export.
12. Installation, upgrade, backup/restore and monitoring requirements for the selected On-Premises profile.

### Deferred from first release

- Shared Cloud SaaS and multi-customer shared operations.
- Dedicated/Private Cloud support as a product claim.
- Full air-gap and field-device offline synchronization.
- Prebuilt OSS/BSS/NMS/EMS/SDN/ERP/CRM connectors.
- Advanced 3D, point-cloud, raster analysis, full CAD/BIM authoring and specialist linear referencing.
- Automated protection switching, forecasting and advanced performance analytics.
- Commercial billing, subscription lifecycle and automated edition sales.
- Separate graph database, microservice distribution or message broker absent workload evidence.

Deferral never removes tenant isolation, authorization, audit, temporal provenance, evidence integrity, exportability, migration safety or core domain integrity.

## 3. G3 — Technical design gate

**Objective:** convert accepted ADR semantics and G2 constraints into a reviewable, implementable design.

### Required design artifacts

| Artifact | Required content | Acceptance evidence |
|---|---|---|
| G3-D01 Logical architecture | Modular-monolith boundaries, dependency direction, module ownership and allowed cross-module contracts | Architecture review; no cyclic ownership or duplicate authority |
| G3-D02 Canonical logical data model | Entities, identities, relations, cardinality, lifecycle, temporal behavior and tenant scope | ADR traceability; constraints and invariants catalogued |
| G3-D03 API/service contracts | Commands/queries, authorization points, idempotency, error/conflict semantics, versioning and audit | Contract review and scenario-to-contract mapping |
| G3-D04 Persistence design | PostgreSQL/PostGIS candidate, relational topology, spatial indexing, concurrency and tenant enforcement | Compatibility decision record; no graph DB by default |
| G3-D05 Import/evidence design | Staging, quarantine, provenance, content integrity, storage adapter and reconciliation | ADR-008/009 contract review |
| G3-D06 Temporal/audit design | Valid/transaction time, correction, domain audit, security audit and retention hooks | ADR-005/006 traceability |
| G3-D07 Security architecture | Trust boundaries, identity/context propagation, protected actions, secrets, privileged access and threat treatment | Independent Security review |
| G3-D08 Migration/recovery design | Expand–migrate–validate–contract, failure recovery, backup scope and restore dependencies | Operations review; rollback limitations explicit |
| G3-D09 GIS interoperability | CRS policy, GeoPackage profile, GeoJSON/CSV constraints, loss report and coordinate-operation resources | Data/GIS review and conformance test plan |
| G3-D10 Platform support candidate | One primary OS/CPU/package matrix, PostgreSQL/PostGIS exact versions and dependency inventory | Reproducible validation plan; no support claim before G5/G6 |
| G3-D11 Observability/operations | Health, metrics, logs, audit, alerts, incident handling and support boundaries | Operations review; no invented SLA/RPO/RTO |
| G3-D12 Traceability and decision record | Every material design choice maps to ADR, invariant, scenario, owner and evidence | G3 traceability report and explicit PO acceptance |

### G3 technical constraints

- Modular Monolith is the default application architecture; do not split services without an evidence-backed need.
- PostgreSQL + core PostGIS is the persistence reference; pgRouting remains optional; no separate graph database in the baseline.
- Canonical topology and optical connectivity are explicit relational domain relationships; geometry never creates connectivity.
- Large binary evidence and heavy raster/point-cloud/CAD/BIM payloads use the ADR-009 storage abstraction; metadata and references remain governed.
- Tenant context and authorization must be enforced in every data path, not delegated to UI filters.
- All material writes have attributable identity, temporal semantics, audit and transaction boundaries.
- Imports are staged and reconciled; derived projections are rebuildable and never become canonical authority.
- Database version selection is a candidate decision until AVERGEO installation, migration, security and recovery validation is complete.

### Candidate platform decision

Evaluate PostgreSQL 19 + PostGIS 3.7.0 first, with PostgreSQL 18 + PostGIS 3.7.0 as a controlled alternate. PostGIS 3.7.0 upstream lists PostgreSQL 14–19 and requires GEOS 3.10+, PROJ 6.1+ and libgmp. The selected AVERGEO matrix must also pin exact OS, CPU, driver/runtime, GEOS/PROJ packages, extensions, licensing, package provenance and security lifecycle.

Do not support both versions merely because both are upstream-compatible; each additional major version adds a permanent migration, security and regression-test obligation.

### G3 exit criteria

- [ ] G2 accepted.
- [ ] All G3-D01–D12 reviewed and versioned.
- [ ] No unresolved high-severity architecture/security finding without approved treatment.
- [ ] Domain model, service contracts and persistence constraints trace to accepted ADRs and G1 scenarios.
- [ ] One primary platform candidate and one explicit alternate decision.
- [ ] Migration, backup/restore and evidence-storage design reviewed.
- [ ] Threat model independently reviewed.
- [ ] Product Owner explicitly accepts G3.

**Current state:** BLOCKED — G2 is OPEN / NOT PASSED. No G3 technical design approval is claimed.

## 4. G4 — Implementation authorization and controlled build

**Objective:** authorize a bounded first implementation increment after G3 approval.

### Proposed implementation increments

| Increment | Scope | Required dependencies | Exit evidence |
|---|---|---|---|
| I-00 Foundation | Repository engineering standards, CI, configuration/secrets boundary, error model, structured logging and build provenance | G3 approved | Reproducible build, dependency inventory, code review |
| I-01 Security foundation | Tenant context, identity integration seam, authorization policy enforcement, security audit and protected-action middleware | I-00; ADR-005 | Negative authorization tests and tenant isolation evidence |
| I-02 Asset core | Asset identity, external identifiers, ownership/responsibility, lifecycle and temporal history | I-01; ADR-001/006 | IDV and DM scenario evidence |
| I-03 Physical network | Nodes, segments, routes, cable installation/traversal, containment and explicit topology | I-02; ADR-002 | Topology invariant evidence |
| I-04 Optical core | Cable construction, fibers, endpoints, splices, terminations, mating, patching and passive paths | I-03; ADR-003 | Fiber continuity and negative trace evidence |
| I-05 Logical/capacity core | Circuits, endpoints, mappings, allocations, capacity and concurrency safeguards | I-04; ADR-004 | Allocation and concurrency evidence |
| I-06 GIS foundation | CRS-aware representations, source/derived lineage and spatial quality metadata | I-02/I-03; ADR-007 | CRS/axis/quality scenario evidence |
| I-07 Governed data exchange | Import staging, validation, reconciliation, evidence storage and exports | I-01–I-06; ADR-008/009 | Idempotency, conflict, integrity and authorization evidence |
| I-08 Operations baseline | Installation, upgrade, monitoring, backup/restore procedures for selected profile | I-00–I-07 | Reproducible package and operational rehearsal |

### G4 authorization record must specify

- exact repository, branch strategy and protected-branch rules;
- selected increment(s), deliverables, owners and non-goals;
- language/runtime/framework and supported versions;
- code review, dependency, licence and supply-chain policy;
- schema ownership, migration review and backup preconditions;
- synthetic fixture and customer-data prohibition/authorization;
- definition of done and scenario links;
- stop conditions, rollback/recovery limits and defect escalation;
- explicit approval for any external service, paid API or customer data use.

### G4 exit criteria

- [ ] G3 accepted.
- [ ] G4 scope and increments approved by Product Owner.
- [ ] Repository/CI/code-review controls established.
- [ ] Implementation changes are traceable to approved contracts and scenarios.
- [ ] No unresolved architecture deviation without ADR/change approval.
- [ ] Each increment has reproducible build and review evidence.

**Current state:** NOT AUTHORIZED — no source implementation is authorized by this framework.

## 5. G5 — Verification authorization and execution

**Objective:** prove that the implemented scope meets approved functional, integrity, security and operational requirements.

### Required verification layers

| Layer | Required activities | Minimum retained evidence |
|---|---|---|
| L0 Documentation | ADR/requirements/scenario/code traceability | Versioned traceability report |
| L1 Domain contracts | Pure domain rules, positive/negative cases and deterministic fixtures | Scenario run records and fixture hashes |
| L2 Component/persistence | Constraints, transaction boundaries, temporal rules, migration and concurrency | Automated test reports, DB logs and migration evidence |
| L3 Integration/security | APIs, tenant isolation, authorization, jobs, files, imports, exports, secrets and supply chain | Security test reports, audit evidence and negative results |
| L4 Operations | Install/upgrade, backup/restore, recovery, monitoring and network-independence | Signed package, restore logs, operational rehearsal |
| L5 Release candidate | End-to-end acceptance, support matrix and known limitations | Release-candidate report and signed acceptance |

### Mandatory G5 test domains

- all 78 approved G1 scenario records, with explicit Passed/Failed/Blocked and evidence;
- cross-tenant access through API, DB access paths, search, cache, file, tile, export, job and support workflows;
- identity, membership, delegation, service identities and privileged access;
- identity/merge/split/lifecycle and temporal reconstruction;
- topology, optical connectivity and false-connectivity negative cases;
- allocation concurrency, capacity, reservation and protection semantics;
- CRS, axis order, coordinate operations, unavailable grids and positional-quality boundaries;
- import replay/idempotency, conflict, atomicity, partial batch and explicit commit;
- evidence integrity, authorization, malware/quarantine and retention/disposition;
- migration interruption, upgrade path, backup/restore and historical-data preservation;
- package/dependency integrity and security advisory handling;
- representative On-Premises workload and resource envelope.

### G5 authorization and stop conditions

Before execution, record test environment, build, data classification, synthetic fixture version, tool permissions, test identities, evidence retention, destructive-test controls and rollback. Stop on cross-tenant disclosure, unauthorized state mutation, history loss, evidence integrity failure, unsafe migration, critical vulnerability or unexplained non-deterministic result.

### G5 exit criteria

- [ ] G4 implementation scope complete.
- [ ] G5 test authorization explicitly granted.
- [ ] Required P0 scenarios executed with evidence or documented blockers.
- [ ] No open critical/high security or data-integrity defect without approved treatment.
- [ ] Migration and restore evidence accepted.
- [ ] Performance results tied to a declared workload/hardware/configuration; no extrapolated promises.
- [ ] QA, Architecture, Security and Operations findings dispositioned.
- [ ] Product Owner accepts verification report.

**Current state:** NOT AUTHORIZED — G1 scenarios remain Not Run; no runtime validation is claimed.

## 6. G6 — Release readiness and authorization

**Objective:** authorize one exact product build for one exact supported deployment profile.

### Required release evidence pack

1. Release identity: semantic version, commit SHA, build ID, artifact digests and signed provenance.
2. Supported platform matrix: OS edition, CPU, runtime, PostgreSQL/PostGIS, dependencies and extension inventory.
3. Feature/edition/deployment matrix with explicit exclusions and entitlement behavior.
4. G5 verification report, scenario coverage, defects and known limitations.
5. Independent security review, vulnerability disposition, dependency/licence inventory and incident response.
6. Installation, configuration, upgrade, migration, rollback and recovery runbooks.
7. Backup/restore evidence including database, evidence binaries, configuration and key dependencies.
8. Tenant, identity, authorization, support-access and audit operating procedures.
9. Data classification, customer authority, retention, privacy and export/disposition responsibilities.
10. Monitoring, health, logs, incident escalation, support boundaries and customer responsibilities.
11. Documentation, administrator/operator guidance, release notes and data portability/export instructions.
12. Product Owner release decision and customer/operator acceptance for the selected profile.

### Release exclusions unless separately qualified

- Shared Cloud SaaS, Dedicated/Private Cloud, full air-gap and field-device offline sync.
- Unlisted OS/CPU/database combinations.
- Unvalidated vendor connectors, performance or availability commitments.
- Certification, legal compliance or standards conformance not independently assessed.
- Any feature or edition whose downgrade would violate core data preservation or security safeguards.

### G6 exit criteria

- [ ] G5 accepted.
- [ ] Exact release artifact and supported platform matrix frozen.
- [ ] Critical/high security and integrity findings resolved or formally rejected from release with justified risk treatment; non-waivable invariants cannot be waived.
- [ ] Installation, upgrade, backup/restore and recovery evidence accepted.
- [ ] Support/operations ownership and customer responsibilities approved.
- [ ] Data rights, privacy, retention and export obligations assigned for the release context.
- [ ] Known limitations and unsupported profiles published.
- [ ] Product Owner explicitly authorizes release.

**Current state:** NOT AUTHORIZED — no release candidate or production support claim exists.

## 7. Evidence and change-control rules

- Every gate decision records ID, version, date, approver, scope, evidence links, open risks and exclusions.
- Every test record identifies build, environment, fixture version, actor, run time, result and evidence artifact.
- A failed or blocked test cannot be silently removed from the baseline.
- A change to accepted ADR semantics requires an ADR revision and re-approval before dependent implementation/test changes.
- A customer-specific deferral must identify owner, reason, affected scope, mitigation and release exclusion.
- A merged PR is a repository event, not a gate decision.
- No standards label, compatibility statement or security claim is published without the evidence appropriate to that claim.

## 8. Current gate ledger

| Gate | State | Next action |
|---|---|---|
| G0 | PASSED — documentation/baseline scope only | Preserve baseline |
| G1 | PASSED — scenario/domain specification scope only; 78 records Not Run | Execute only after G5 authorization |
| G2 | OPEN / NOT PASSED | Independent Architecture/Security review, customer-context responsibility evidence, PO dossier acceptance |
| G3 | BLOCKED | Begin only after G2 accepted |
| G4 | NOT AUTHORIZED | Begin only after G3 accepted and implementation scope approved |
| G5 | NOT AUTHORIZED | Begin only after G4 completion and explicit test authorization |
| G6 | NOT AUTHORIZED | Begin only after G5 acceptance and release-specific authorization |

**Final disposition:** This is the single controlled path through the remaining gates. It is designed to avoid unnecessary documentation loops, but it does not manufacture technical, security, test or release evidence.
