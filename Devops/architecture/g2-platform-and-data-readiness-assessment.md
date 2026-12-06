# AVERGEO Fiber — G2 Platform and Data Readiness Assessment

**Record ID:** G2-READINESS-001  
**Version:** 0.1.0 — assessment baseline  
**Status:** IN PROGRESS — G2 has not passed  
**Assessment baseline:** `main` at merge commit `43bbf7e0c8e38222044851c4384354cca939b438` (PR #4)  
**Decision owner:** Product Owner  
**Review roles:** Architecture, Security, Data/GIS, Platform/Operations  
**Scope:** ADR-001–ADR-012, G1-P0-SPEC-001 v1.0.0, canonical domain model, DAT traceability/deployment matrix, and deployment profiles.  
**Authorization boundary:** Documentation assessment only. No implementation, schema, database installation, extension activation, fixture generation/loading, runtime test, security test, benchmark, deployment, or release is authorized by this record.

## 1. Purpose and gate meaning

G2 determines whether the accepted domain and security semantics are sufficiently understood to proceed into G3 technical design without silently inventing missing policy, deployment, data-governance, or operational requirements.

G2 is not a database selection exercise: ADR-012 already selects PostgreSQL and core PostGIS as the reference direction. G2 must establish the product constraints, support obligations, data boundaries, and evidence required before G3 can make concrete technical designs.

G2 passage requires an accepted readiness dossier and explicit Product Owner acceptance after architecture/security review. A checklist, proposed matrix, or documentation commit alone does not pass the gate.

## 2. Baseline and constraints

1. ADR-001–ADR-012 are accepted at architectural-design level to their recorded scopes; this does not prove implementation readiness.
2. G0 and G1 documentation/domain-acceptance passed on 2026-12-06. G1-P0-SPEC-001 v1.0.0 contains 38 DM scenarios and 40 IDV/SECV decompositions. All 78 remain Not Run.
3. PostgreSQL is the reference relational platform and core PostGIS the reference spatial extension. The earlier PostgreSQL 18 + PostGIS 3.7.x planning target has been refreshed: PostgreSQL 19 + PostGIS 3.7.0 is now a leading G3 evaluation candidate, with PostgreSQL 18 + PostGIS 3.7.0 as an alternate. Upstream compatibility is not AVERGEO compatibility; see the [G2 Platform Compatibility Evidence Register](g2-platform-compatibility-evidence.md).
4. pgRouting is optional and evidence-dependent. A separate graph database is not in the baseline.
5. Tenant isolation, explicit graph/connectivity semantics, temporal provenance, evidence integrity, import reconciliation, and offline conflict governance are mandatory domain constraints; deployment-specific implementations remain open.
6. No customer source data may be used as a global acceptance fixture. Preserve the original GIS/customer study unchanged.
7. No fixed performance, availability, RPO, RTO, recovery, or scale promise may be published before representative workload and recovery evidence exists.

## 3. Readiness assessment register

The role-based accountable function, required reviewer, current evidence and remaining closure artifact for each of the 13 domains are detailed in [G2 Domain Accountability and Closure Matrix](g2-domain-accountability-and-closure-matrix.md). This assignment is functional, not a claim that named customer personnel or independent reviewers have been appointed.

Status meanings:
- **Accepted semantics:** the governing ADR establishes the domain rule.
- **Partially defined:** the rule exists, but product policy, deployment profile, or operational boundary is incomplete.
- **Open evidence/design:** the requirement is known; evidence or a G3 design decision is still required.
- **Deferred:** explicitly outside the current G2/P0 scope; must not be represented as supported.

| ID | Readiness domain | Governing baseline | Current assessment | Required G2 closure evidence |
|---|---|---|---|---|
| G2-01 | Tenant and organization isolation | ADR-005, ADR-011 | Accepted semantics; isolation profile realization open | Tenant data-flow and trust-boundary inventory; isolation profile requirements; privileged/support access boundaries; cross-tenant failure cases and reviewer sign-off |
| G2-02 | Identity, authentication and authorization | ADR-005 | Accepted semantics; identity provider and credential lifecycle choices open | Human, service, device and delegated identity inventory; trusted-context propagation map; protected-action catalogue; separation-of-duties and break-glass policy requirements |
| G2-03 | Data ownership and authority | ADR-001, ADR-005, ADR-008 | Accepted role separation; per-deployment source-of-record rules incomplete | Data-domain ownership/authority register covering owner, operator, maintainer, custodian, source system, correction authority, and import conflict authority |
| G2-04 | Temporal history, provenance and retention | ADR-006, ADR-009 | Accepted semantics; retention schedules and legal obligations are deployment/jurisdiction inputs | Data-class retention matrix; valid-time/transaction-time use cases; correction and reconstruction requirements; legal hold/erasure decision path; evidence lifecycle |
| G2-05 | Spatial reference and positional quality | ADR-007, ADR-012 | Accepted semantics; operational CRS catalogue and quality policy open | Supported CRS/coordinate-operation governance requirements; source-vs-derived geometry policy; epoch/vertical/dimensional needs; positional quality acceptance policy by use case and jurisdiction |
| G2-06 | Import, validation and reconciliation | ADR-008, ADR-010 | Accepted semantics; source-specific contracts and operational quarantine workflow incomplete | Source authority register; import trust zones; mapping/version ownership; validation/reconciliation states; atomicity/idempotency and rejection evidence requirements |
| G2-07 | Evidence and file storage | ADR-009, ADR-006, ADR-005 | Abstraction accepted; provider, encryption/key custody, scanning and recovery policy open | Evidence classification and metadata inventory; integrity verification; encryption/key custody responsibilities; malware/quarantine requirements; retention, export, deletion and restore obligations |
| G2-08 | Offline and air-gapped operation | ADR-010, ADR-005, ADR-008, ADR-009, ADR-011 | Lifecycle accepted; target operating profiles and trust/clock/key policy open | Offline eligibility by operation risk; device enrollment/trust; package signing and provenance; trusted-time/staleness rules; conflict ownership; transfer, replay and revocation procedures |
| G2-09 | Persistence and data lifecycle | ADR-012, ADR-006, ADR-011 | PostgreSQL/PostGIS direction accepted; supported combinations and migration/recovery evidence open | Database/extension/OS/architecture compatibility requirements; data-volume and workload envelope; schema ownership; upgrade/rollback constraints; backup/restore and recovery acceptance objectives |
| G2-10 | Deployment and operational profiles | ADR-005, ADR-009–ADR-012, DAT | Profiles described conceptually; support boundaries and operational responsibilities incomplete | Per-profile responsibility matrix, network assumptions, identity/secrets, monitoring, backup, patching, support access, data residency, offline operation and exit/portability requirements |
| G2-11 | Product editions and entitlements | ADR-011 | Entitlement architecture accepted; commercial feature/deployment matrix unresolved | Product Owner-approved capability taxonomy and edition/deployment compatibility decision; downgrade, grace, offline grant and data portability obligations |
| G2-12 | Security, privacy and threat boundaries | ADR-005, ADR-006, ADR-009–ADR-011 | Security invariants accepted; threat model and data classification not yet completed | Threat-boundary inventory; sensitive-data classification; trust boundaries; key/secret responsibilities; audit requirements; abuse cases and required independent review scope |
| G2-13 | Operational resilience and observability | ADR-006, ADR-009, ADR-010, ADR-012 | Principles present; service objectives and recovery procedures open | Service/dependency inventory; health and audit telemetry requirements; backup scope; restore validation objectives; incident, upgrade, rollback and disaster-recovery responsibilities |

## 4. Deployment profile baseline

The first-release product direction is recorded in [G2-PO-DEC-001](g2-product-owner-decisions.md): customer-controlled On-Premises is the primary target; Compact/local is evaluation-only; Dedicated/Private Cloud, Shared SaaS and full air-gap are deferred. These are product-scope decisions, not validated support claims. Product editions remain a separate dimension under ADR-011.

| Profile | G2 questions to resolve | Support claim |
|---|---|---|
| Compact/local installation | Single-organization assumptions, local identity, local backup, workstation/server boundary, update channel, local GIS/evidence storage | Not yet supported/validated |
| Customer-controlled On-Premises | Customer infrastructure ownership, OS/runtime/database support, network zones, identity integration, monitoring, patching, backup/restore, outbound-network independence | Not yet supported/validated |
| Dedicated / Private Cloud | Dedicated vs logically isolated resources, customer/provider responsibility, key custody, tenant boundaries, data residency, support access and recovery | Not yet supported/validated |
| Shared Cloud SaaS | Tenant isolation, privileged support, fleet upgrades, noisy-neighbor controls, tenant-scoped backup/restore, data residency, availability and incident responsibility | Not yet supported/validated |
| Air-gapped overlay/profile | Offline installation and update packages, dependency provenance, signature verification, reference data, offline entitlements, support and evidence transfer | Not yet supported/validated |

G2 must state which profiles are intended for the first product release and which are deferred. An air-gapped profile cannot be assumed to be a mere network toggle: its package, trust, entitlement, support, update, and recovery workflows require explicit scope.

## 5. Data governance and ownership deliverables

The controlled working registers are maintained in [G2 Governance Registers v0.1.0](g2-governance-registers.md). They cover:
1. Data-domain authority and correction/commit roles.
2. Candidate data classification vocabulary and handling questions; no final sensitivity labels assigned.
3. Record-class retention/disposition schedules; no durations invented.
4. Spatial CRS, coordinate-operation and positional-quality governance.
5. Field-level integration authority and system-of-record contracts.
6. Deployment responsibility questions across all five planning profiles.

**Status:** controlled working baseline. Product-level scope decisions are recorded in G2-PO-DEC-001. Customer-specific authorities, actual classification, retention durations, legal basis, data residency, key custody and contractual obligations remain open and must be supplied by the relevant customer/jurisdiction authority.

## 6. Database and platform compatibility evidence requirements

The ADR-012 reference direction remains PostgreSQL + core PostGIS. G2 records requirements; G3 will propose exact versions and packaging after fresh official-source review. Before any compatibility claim, evidence must identify:

- PostgreSQL major/minor version and support lifecycle.
- PostGIS version and compatibility with the selected PostgreSQL release.
- Required PROJ, GEOS and other transitive native-library versions.
- Supported operating systems, CPU architectures, package sources and offline package availability.
- Licensing and redistribution obligations for every dependency.
- Optional extension inventory and justification; pgRouting remains optional.
- Application/runtime compatibility, migration path, backup format and restore compatibility.
- Security advisory monitoring and end-of-support upgrade policy.

Upstream evidence has materially changed since the initial planning baseline: PostgreSQL 19 was released on 2026-11-19; PostGIS 3.7.0 documents PostgreSQL 14–19 compatibility and official Windows bundles list PostgreSQL 19 and 18 with PostGIS 3.7.0. PostgreSQL 19 + PostGIS 3.7.0 is therefore the first G3 candidate to evaluate, not an approved support combination. See [G2 Platform Compatibility Evidence](g2-platform-compatibility-evidence.md). No version combination is approved as supported merely because upstream projects document compatibility. AVERGEO compatibility requires reproducible installation, extension activation, migration, backup/restore, security and workload evidence under a separately authorized validation plan.

## 7. G2 risks and blockers

| Risk | Consequence | Required treatment |
|---|---|---|
| Tenant isolation is treated as only a database concern | Cross-tenant leakage through jobs, files, exports, caches or support paths | End-to-end data-flow and trust-boundary inventory |
| Customer source data becomes a universal fixture | Product core inherits customer-specific structure and sensitive data | Synthetic fixtures only; source-study preservation |
| CRS/accuracy policies are treated as globally uniform | Invalid spatial acceptance across jurisdictions and use cases | Configurable, purpose-aware governance; no universal threshold |
| Retention periods are invented centrally | Legal and contractual non-compliance | Jurisdiction/customer-owned retention schedule |
| PostgreSQL/PostGIS versions are hard-coded from dated ADR research | Unsupported or unpackageable deployment | Refresh upstream evidence at each G3 decision; evaluate PostgreSQL 19 + PostGIS 3.7.0 first and retain an evidence-based alternate |
| Air-gapped operation is treated as disconnected UI mode | Unverifiable packages, stale authorization, unsafe replay | Explicit signed package, trust, time, key, replay and support workflow |
| Backup is equated with snapshots | Unrecoverable data or missing evidence | Defined backup scope and restore evidence |
| SaaS support bypasses tenant authorization | Privileged cross-tenant access | Explicit support identity, scope, time limit, approval and audit |
| Edition downgrade removes required data | Loss of history/evidence or customer lock-in | ADR-011 preservation and export requirements |

## 8. G2 exit criteria

G2 may be proposed for Product Owner acceptance only when all criteria below have evidence and named owners:

- [ ] All 13 readiness domains have an accountable owner and a reviewed closure status.
- [ ] Tenant/security trust boundaries and protected operational paths are documented and reviewed.
- [ ] Data authority, classification, retention, spatial governance and integration authority registers are completed or explicitly deferred with owner, rationale and impact.
- [ ] Intended first-release deployment profiles are selected; unsupported/deferred profiles are explicit.
- [ ] Platform operations and customer/provider responsibilities are mapped for each selected profile.
- [ ] PostgreSQL/PostGIS and dependency compatibility requirements are captured without claiming unverified support.
- [ ] Backup, restore, upgrade, recovery, monitoring, incident and support requirements are stated without invented RPO/RTO or performance promises.
- [ ] Offline/air-gap scope and its trust, package, entitlement and recovery dependencies are explicit.
- [ ] Edition/deployment compatibility decisions are either approved or explicitly deferred outside the G2 prerequisite scope.
- [ ] Architecture and security review findings are recorded; unresolved high risks have owners and accepted treatment.
- [ ] Product Owner explicitly accepts the completed G2 dossier.

A deferred item is not automatically a blocker if its impact is bounded, its owner and rationale are recorded, and it is excluded from the first-release support claim. A deferred item cannot waive an ADR invariant or core security/data-integrity safeguard.

## 9. Work sequence

| Work item | Deliverable | Current state |
|---|---|---|
| G2-A — Deployment profile scope | First-release profile selection and exclusions | Product direction recorded; responsibility review pending |
| G2-B — Tenant/security trust boundaries | Identity, context, privileged access and data-flow inventory | Initial threat-boundary register drafted; Architecture/Security review pending |
| G2-C — Data authority and classification | Authority, classification and ownership registers | Working registers drafted; customer-specific assignments pending |
| G2-D — Temporal/evidence governance | Retention, legal hold, evidence and disposition requirements | Governance approach recorded; customer schedules and legal inputs pending |
| G2-E — Spatial and integration governance | CRS/quality and source authority registers | Product scope recorded; customer CRS and field-level contracts pending |
| G2-F — Platform compatibility requirements | Version/dependency/support matrix requirements | Upstream evidence refreshed; AVERGEO qualification not performed |
| G2-G — Operations and resilience | Backup/restore, monitoring, incident, upgrade and support requirements | Responsibility baseline recorded; operational evidence and customer contract inputs pending |
| G2-H — Cross-review and acceptance | Architecture/security findings and Product Owner decision | Open; independent review and explicit G2 acceptance not completed |

## 10. Explicit non-authorization and next gate

This assessment does not authorize:
- PostgreSQL/PostGIS installation or extension activation.
- Logical/physical schema, ORM, SQL migration, or application implementation.
- Fixture dataset generation/loading or any test implementation/execution.
- Security scanning, penetration testing, benchmark, load test, restore drill, or deployment.
- Customer data ingestion, production use, commercial support claim, or release.

After G2 is completed and explicitly accepted, G3 technical design may be proposed as a separate scope. G3 must translate accepted domain and readiness constraints into reviewed logical/physical models, service/API contracts, module boundaries, database constraints, compatibility matrix, migration/recovery design, and threat model. G3 acceptance still does not authorize implementation.

## 11. Supporting G2 records

- [G2 Governance Registers](g2-governance-registers.md)
- [G2 Product Owner Decision Record](g2-product-owner-decisions.md)
- [G2 Threat and Trust-Boundary Register](g2-threat-trust-boundary-register.md)
- [G2 Platform Compatibility Evidence Register](g2-platform-compatibility-evidence.md)
- [G2 External Review Findings and Unicode Hygiene](g2-review-findings-and-unicode-hygiene.md)
- [G2 Cross-Document Consistency Review](g2-cross-document-consistency-review.md)
- [G2 Domain Accountability and Closure Matrix](g2-domain-accountability-and-closure-matrix.md)
- [G3–G6 Controlled Delivery Framework](g3-g6-controlled-delivery-framework.md)

## 12. Change and evidence log

| Date | Change | Evidence / authority |
|---|---|---|
| 2026-12-06 | Assessment baseline opened from merged PR #4 | Main commit `43bbf7e0c8e38222044851c4384354cca939b438` |
| 2026-12-06 | G2 readiness assessment v0.1.0 drafted | Documentation-only; pending review and Product Owner acceptance |
| 2026-12-06 | Product-level first-release scope decisions recorded | G2-PO-DEC-001; customer-specific legal and operational inputs remain deferred |
| 2026-12-06 | Threat/trust-boundary inventory drafted | G2-SEC-BOUNDARY-001; Architecture/Security review and risk assessment pending |
| 2026-12-06 | Platform compatibility evidence refreshed | PostgreSQL 19 + PostGIS 3.7.0 added as G3 candidate; no AVERGEO compatibility validation |
| 2026-12-06 | PR #6 review and bounded Unicode scan recorded | G2-REVIEW-001; scan covers only the three PR #6 changed files |
| 2026-12-06 | Internal G2 cross-document consistency review completed | G2-CROSS-REVIEW-001; independent Architecture/Security review remains open |
| 2026-12-06 | G2 functional accountability and preliminary risk triage recorded | G2-ACCOUNTABILITY-001; likelihood/residual risk and independent review remain open |
| 2026-12-06 | Controlled G3–G6 delivery framework recorded | DELIVERY-G3-G6-001; downstream gates remain blocked/not authorized |

**Current gate result:** G2 = OPEN / NOT PASSED. No runtime or platform validation has been performed.
