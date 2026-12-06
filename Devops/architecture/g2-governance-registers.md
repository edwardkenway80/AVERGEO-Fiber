# AVERGEO Fiber — G2 Governance Registers

**Record ID:** G2-GOV-REG-001  
**Version:** 0.1.0 — controlled working baseline  
**Status:** DRAFT — Product Owner and domain/customer authority decisions pending  
**Applies to:** G2-READINESS-001; ADR-001–ADR-012; G1-P0-SPEC-001 v1.0.0  
**Decision authority:** Product Owner for product policy; each customer/jurisdiction authority for its legal, contractual, operational and data-governance obligations  
**Implementation boundary:** Documentation only. This record does not authorize schema, code, database, migration, fixture, test, deployment or release work.

## 1. Reading rules and decision status

This document converts the G2 governance deliverables into explicit working registers. It does not invent missing business facts.

- **Established** means directly governed by an accepted ADR.
- **Proposed control** means a safe product-level control derived from accepted ADR semantics, pending detailed policy approval.
- **TBD — Product Owner** means a product decision is required.
- **TBD — customer/jurisdiction** means the applicable customer, asset owner, operator, contract or legal authority must supply the decision.
- **TBD — G3 design** means a technical design must define the mechanism after the governing policy is approved.
- A blank or TBD value is not permission to infer, default, overwrite, retain indefinitely, delete, disclose or grant access.
- Tenant isolation and least privilege apply to every register, workflow, integration, file, job, export and derived view under ADR-005.
- Domain authority, tenant security scope, organizational responsibility, commercial entitlement and deployment responsibility are separate dimensions.

Product-level first-release scope is recorded in [G2 Product Owner Decision Record](g2-product-owner-decisions.md). That record does not assign customer-specific legal authorities, actual data classifications, retention durations, residency, key custody or contractual service levels.

## 2. Data-domain authority register

The role names below are authority categories, not assigned people or organizations. A customer deployment must map them to named accountable organizations and approved principals before operational use.

| Domain / record family | Governing authority | Authoritative source / system of record | Permitted writers | Correction / approval authority | Import authority | Downstream consumers and constraints |
|---|---|---|---|---|---|---|
| Asset identity, external identifiers, lifecycle and succession | Asset Owner; Product rules govern identity semantics | Canonical AVERGEO domain record after authorized acceptance; external sources remain attributed assertions | Authorized asset-data stewards and approved import operations | Asset Owner or explicitly delegated authority; ambiguous identity requires review | Source-specific authority and reconciliation contract under ADR-008 | Network inventory, topology, circuits, reports; identity must not be inferred from geometry |
| Legal ownership, operator, maintainer, custodian and responsible party | Relevant legal owner and contractually designated parties | Explicit, temporally governed responsibility assertions | Authorized party/role administrators | Authority applicable to the specific responsibility type; no role is implied by another | Import may propose only fields for which source authority is declared | Security, work management, audit; tenant membership does not establish asset ownership |
| Network nodes, segments, routes and topology | Asset Owner / Network Operator according to customer governance | Accepted canonical topology records; design and source datasets remain separate assertions | Authorized network engineers and approved importers | Designated topology authority; acceptance workflow TBD per customer | ADR-008 source authority + topology validation | Routing, tracing, capacity; geometry coincidence never creates connectivity |
| Cable construction, fibers, splices, terminations and passive paths | Network Operator / designated optical engineering authority | Explicit accepted physical connectivity records | Authorized optical engineers and controlled field/import workflows | Designated optical authority; dual-control requirements TBD | Source-specific; no implicit splice or continuity from measurements or proximity | Optical trace, circuits, evidence; physical relations remain distinct and historical |
| Logical circuits, services, resource allocations and capacity | Network Operator plus relevant service/commercial authority | Canonical circuit/allocation state; external OSS/BSS values are scoped source assertions | Authorized operations and integration identities | Technical and operational approval roles; commercial approval where applicable | Integration contract identifies system of record per field | Service operations, capacity reports; reservation is not allocation and service is not circuit |
| Organization, tenant membership, user and service identities | Tenant administrator / customer identity authority; platform security rules govern enforcement | Trusted identity and membership records validated by the server | Approved identity lifecycle processes and authorized tenant administrators | Tenant security authority; privileged changes separately governed | Approved identity provider / provisioning contract | Authorization and audit; organizational membership alone grants no resource access |
| Security policy, permission, delegation and privileged support | Tenant security owner; platform security invariants are non-waivable | Versioned authorization policy and security audit records | Explicit policy administrators within authorized scope | Separation-of-duties and approval policy; emergency access requires review | No import may bypass policy validation | Every protected action; UI visibility is not authorization |
| Domain history, provenance, correction and temporal assertions | Owning domain authority under ADR-006 | Canonical temporal records plus preserved source provenance | Authorized domain workflows and governed correction operations | Authority of the affected domain assertion | Import authority can propose; reconciliation and commit are separate | Historical reconstruction, audit, reporting; correction does not erase prior truth |
| Spatial representations, CRS and positional quality | Asset Owner / survey or GIS authority designated by customer; CRS registry governance TBD | Accepted versioned representation with source and transformation provenance | Authorized survey/GIS stewards and approved spatial importers | Spatial acceptance authority per purpose and use case | Source CRS/authority must be explicit; unknown CRS is unresolved, not guessed | Maps, engineering, analytics; geometry validity is not topology or positional fitness |
| Import packages, source records and reconciliation outcomes | Source owner for origin; Product/customer data steward for acceptance | Preserved received package plus staged import/reconciliation record; canonical state only after authorized commit | Scoped import service and authorized reviewers | Domain owner for resulting field/record; commit authority separately approved | Integration owner declares source scope and field-level authority | Domain modules; no implicit overwrite, merge, split or last-write-wins |
| Evidence records, versions and binary content | Evidence metadata authority; underlying domain owner controls business meaning | Governed Evidence Record metadata and immutable finalized version references; storage adapter holds bytes | Authorized evidence submitters and storage service identities | Domain approval authority for evidence acceptance; disposition authority under retention policy | Source package origin preserved; receipt is not acceptance | Domain history and approvals; file path/URL is not identity and digest is not authenticity |
| Offline operations, devices and sync acknowledgements | Tenant/Device authority and relevant domain owner | Server-accepted operation history; device-local state is provisional until reconciled | Enrolled devices and scoped service identities | Server-side revalidation; domain conflict authority resolves conflicts | Signed/controlled transfer packages under approved air-gap profile | Sync, audit, field workflows; client clocks and cached permissions are not authoritative |
| Entitlements, editions and module capability grants | Product Owner for catalogue/edition policy; tenant grant authority for scope | Versioned capability catalogue and scoped entitlement grant records | Authorized licensing/grant administration | Product Owner for catalogue; grant issuer/tenant authority for grant scope | Signed/validated grants only; no user permission implies entitlement | Capability evaluation; entitlement never replaces authentication or authorization |
| Derived indexes, caches, graph projections, tiles and analytics | Owning domain remains authoritative; projection owner is operational | Rebuildable derived projection with source version and freshness metadata | Controlled projection/analytics jobs | Owning domain authority for source correction; projection operator for rebuild | Derived outputs are not imported as canonical truth without explicit contract | Search, maps and analytics; stale projections must disclose freshness and cannot override canonical state |
| Platform diagnostics, operational logs and telemetry | Platform operator / customer operations owner according to profile | Explicitly identified operational telemetry store | Scoped platform/customer services | Security/operations policy owner | External monitoring integrations under scoped contracts | Operations and incident response; must not leak tenant data and must not replace domain/security audit |

**Required completion before production use:** map each role to an accountable organization/principal, identify authoritative systems and field-level scope, approve correction/commit rights, and record customer-specific exceptions. These assignments are currently TBD.

## 3. Data classification register

The categories below are the Product Owner-accepted product classification vocabulary under G2-PO-DEC-001. They are category names only, not assigned sensitivity levels or legal classifications. Actual records, legal status and handling controls remain customer/jurisdiction decisions.

| Candidate class | Examples in AVERGEO context | Classification level | Minimum handling questions / proposed controls | Decision owner | Status |
|---|---|---|---|---|---|
| Public / reference | Public standards metadata, approved public reference layers, published product documentation | TBD | Confirm rights, source licence, attribution, integrity and whether redistribution is permitted | Product Owner / data-rights owner | Not classified |
| Internal operational | Network inventory, work orders, non-public operational status, internal reports | TBD | Define tenant scope, role access, export controls, audit and disclosure restrictions | Asset Owner / Network Operator | Not classified |
| Geospatially sensitive | Detailed network routes, node locations, duct/cable paths, critical infrastructure geometry, high-resolution imagery | TBD | Determine critical-infrastructure sensitivity, precision disclosure, map/export restrictions, residency and customer policy | Asset Owner / jurisdiction authority | Not classified |
| Personal information | User profiles, identity attributes, actor attribution, contact details, field-worker/device associations | TBD | Identify data subjects, purpose, lawful basis, minimization, access, correction, retention and rights-handling obligations | Relevant controller/customer privacy authority | Not classified |
| Security-sensitive | Credentials, tokens, keys, security policy, tenant membership, privileged sessions, security audit details | TBD | Secret handling, key custody, least privilege, rotation, restricted audit access, incident procedures; secrets must not enter logs | Security Owner | Not classified |
| Commercial / contractual | Customer contracts, pricing, service commitments, entitlement grants, project budgets and commercial approvals | TBD | Contractual confidentiality, segregation, permitted recipients, export and retention obligations | Contract / commercial owner | Not classified |
| Evidence and technical records | Survey files, CAD/BIM, photographs, OTDR/OLTS, splice reports, As-Built packages, approvals, import packages | TBD per evidence category | Classify metadata and content independently where needed; integrity, provenance, malware/quarantine, access, legal hold and version handling | Evidence owner + underlying domain owner | Not classified |
| Customer-provided source data | GIS/CAD/BIM/CSV/field packages and third-party datasets | TBD per source and payload | Record origin, rights, sensitivity, CRS, source authority, transfer method, permitted processing and deletion/return obligations | Customer data owner | Not classified |
| Derived / analytical | Graph projections, generalized geometry, tiles, KPI aggregates, forecasts and caches | TBD based on source and derivation | Inherit or reassess sensitivity; preserve lineage, freshness and tenant scope; prevent declassification by aggregation assumptions | Owning domain + data governance authority | Not classified |
| Backup / replica / offline copy | Backups, snapshots, replicas, exports, offline packages and removable media | TBD based on contained data | Preserve source classifications and applicable holds; define encryption, access, location, expiry and disposition propagation | Backup/recovery owner + data owner | Not classified |

### Classification decision rules

1. No classification label is assigned by this draft. The Product Owner must approve the product vocabulary; customers/jurisdictions assign actual data according to applicable obligations.
2. Classification must be evaluated at both metadata and binary-content levels where their sensitivity differs.
3. Derived, copied, cached, exported, backed-up and offline data must not automatically become less sensitive than their source.
4. Unknown classification is an unresolved state; it is not equivalent to Public.
5. Access control remains tenant- and resource-scoped under ADR-005 regardless of classification.
6. Data residency, encryption-at-rest requirements, key custody, breach notification, data-subject rights and cross-border transfer remain customer/jurisdiction decisions until documented.

## 4. Retention and disposition register

ADR-006 requires record-class schedules and explicitly rejects a universal product-wide retention period. No duration, statutory period or deletion deadline is established here.

| Record class | Retention trigger | Duration / schedule | Hold / restriction | Disposition and copies | Authority / evidence required |
|---|---|---|---|---|---|
| Asset identity, succession and ownership history | Creation, supersession, transfer or retirement event | TBD — customer/jurisdiction/contract | Preserve required identity and legal history; exact constraints TBD | Governed archival/correction/erasure only where lawful; preserve lineage as required | Asset Owner + legal authority; versioned decision and disposition evidence |
| Network topology and physical connectivity history | Accepted design/as-built/change event | TBD | Operational, safety, regulatory and contractual holds TBD | Controlled archival; no deletion that silently breaks required traceability | Network Operator / Asset Owner |
| Circuit, allocation, service and capacity history | Reservation, allocation, activation, change, suspension or termination | TBD | Contractual/service dispute holds TBD | Preserve historical state needed for reconstruction; disposition rule TBD | Technical and commercial authority |
| Domain history and correction provenance | Record assertion/correction | TBD by record class | Legal hold and restricted-access policy TBD | Correction links and integrity evidence retained according to approved schedule | Owning domain authority |
| Security audit and privileged-access records | Security event creation | TBD — security policy and applicable law | Incident/legal hold; restricted access | Controlled archival/disposition; immutable backup limits documented | Security Owner + legal authority |
| Operational logs and telemetry | Log/event creation | TBD — operational need and law | Incident investigation hold where applicable | Shorter schedule may be appropriate but must not remove domain/security evidence | Platform/customer Operations + Security |
| Evidence metadata and finalized content versions | Evidence receipt/finalization/approval, depending on category | TBD per evidence category and linked domain | Legal hold, approval dependency, contract and litigation hold | Version-aware disposition across primary storage, replicas, indexes, exports and offline media | Evidence Owner + domain owner + legal authority |
| Import source packages and reconciliation records | Package receipt and import completion/rejection | TBD per source rights and audit need | Dispute, provenance, contractual and legal hold | Preserve source package and mapping/version evidence as required; secure disposition when authorized | Data steward + source owner |
| Personal information | Collection/purpose start or relationship end, as legally determined | TBD — jurisdiction/controller decision | Legal claim, statutory obligation or other lawful restriction | Rights handling and erasure subject to lawful exceptions and linked copies | Controller/privacy authority |
| Offline packages and device caches | Package issuance, expiry, revocation or device return | TBD — offline policy | Incident/forensic hold where authorized | Revocation, secure expiry/deletion and transfer evidence; offline media lifecycle TBD | Tenant security owner + device custodian |
| Backups, replicas, exports and derived copies | Backup/export creation and policy cycle | TBD — backup and source-class schedule | Holds must propagate to relevant copies | Define expiry, overwrite/cryptographic inaccessibility and restore-time disposition reconciliation | Backup/recovery owner + data owner |

### Mandatory retention schedule fields

Every approved schedule must record: record class and scope; jurisdiction/customer/contract; trigger; duration and calculation rule; start/end semantics; legal basis or contractual authority; archival action; legal-hold trigger/release authority; access restrictions; linked evidence and dependencies; backups/replicas/exports/offline copies; deletion/erasure method and technical limits; exception process; policy version; approver; and verifiable disposition evidence.

**Open decision:** no retention duration may be published or implemented until the responsible customer/jurisdiction authority supplies and approves the schedule. Legal hold overrides ordinary disposition within its authorized scope. Backup expiry and offline media must be addressed explicitly rather than assuming deletion of the primary record is sufficient.

## 5. Spatial governance register

| Governance item | Product-level rule established by ADR-007 | Operational authority / configurable decision | Current status |
|---|---|---|---|
| First-release spatial scope | 2D fiber-network GIS is the initial operational scope; CRS is explicit, coordinate operations are traceable, representations are versioned and positional quality is purpose-specific | Product Owner scope accepted; customer GIS/survey authority supplies CRS, grids and use-case thresholds | Product scope accepted; customer profiles TBD |
| CRS registry/catalogue | CRS is explicit metadata; registry resolution is governed and versioned; offline operation must be considered | Product Owner defines supported registry governance; customer GIS authority selects applicable CRS catalogue and local definitions | Catalogue/version policy TBD |
| Source CRS assignment | Preserve source coordinates; assignment/correction is distinct from coordinate transformation | Source data owner/survey authority supplies evidence; unresolved CRS remains unresolved/quarantined | Authority workflow TBD |
| Coordinate operations | Explicit, qualified, reproducible operation with provenance; missing grids or ambiguity must be surfaced | GIS authority approves operation policy, area/epoch/accuracy requirements and permitted fallback | Operation catalogue TBD |
| Dynamic CRS and coordinate epoch | Support where applicable; do not guess missing epoch | Survey/GIS authority declares applicability and source epoch quality | Customer use-case decision TBD |
| Axis order, units and dimensions | Axis order, units, Z and vertical reference must be explicit | API and integration owners declare coordinate contracts; customer defines vertical reference needs | Interface contracts TBD |
| Geometry purpose and authority | Multiple representations may coexist; purpose and acceptance are distinct | Asset Owner/GIS authority defines design, survey, construction, as-built and display authority | Acceptance matrix TBD |
| Positional quality and uncertainty | Evidence-based, purpose-aware; no universal accuracy threshold | Customer engineering authority defines thresholds per use case, jurisdiction and scale | Thresholds TBD |
| Geometry validity and topology | Separate validation domains; geometry intersection/snapping never creates network connectivity | GIS authority defines geometry validation; network authority separately approves topology | Separation established; detailed profiles TBD |
| Repair, snapping and generalization | Preserve original; derived result records method, parameters and lineage | Authorized GIS workflow approves repair and intended use | Workflow TBD |
| Spatial history and retention | Follow ADR-006; preserve prior representations and lineage | Data owner and legal authority define retention and legal hold | Linked to retention register |
| Raster, point cloud, CAD/BIM and 3D | Scope and semantics explicit; large payload storage follows ADR-009 | Product Owner chooses first-release supported formats; customer defines source rights, CRS and quality | Release scope TBD |
| Spatial APIs and exports | Declare CRS and coordinate semantics; enforce tenant-safe access | API owner and customer integration authority approve contracts and export restrictions | API contract TBD |

## 6. Integration authority register

The first-release integration boundary is governed file-based GIS/data exchange plus documented versioned API contracts. Prebuilt OSS/BSS/NMS/EMS/SDN/ERP/CRM connectors are deferred. Each selected integration must be completed at field/domain level; naming a system as an endpoint does not make it authoritative for every field.

| Integration / source category | Possible data exchanged | System-of-record decision | Authority and conflict rule | Idempotency / replay / audit | Status |
|---|---|---|---|---|---|
| Customer GIS / CAD / BIM | Asset geometry, route, design and as-built representations, attributes | TBD per field and representation; AVERGEO canonical state only after authorized acceptance | Source authority scoped to declared fields; no geometry-based identity/connectivity inference | ADR-008 staged import, versioned mapping, preserved package and reconciliation evidence | Contract TBD |
| OSS / BSS | Circuits, services, customer/service identifiers, allocations, service status | TBD per field; technical vs commercial authority must be explicit | No service/circuit conflation; conflict disposition and commit authority explicit | Stable source keys, idempotency, replay and temporal provenance | Contract TBD |
| NMS / EMS / SDN | Device inventory, operational state, alarms, measurements and configuration facts | TBD per field and freshness; observations do not automatically overwrite authoritative inventory | Source trust is purpose-specific; measurements do not create physical connectivity | Timestamp/clock provenance, duplicate handling, conflict classification and audit | Contract TBD |
| ERP / CRM / contract systems | Organizations, contracts, projects, commercial status, budgets | TBD by business domain; external legal/commercial authority retained | No implicit ownership, tenant membership or entitlement transfer | Versioned mapping, approvals, scoped service identity and audit | Contract TBD |
| Identity provider / directory | User principal, authentication and lifecycle attributes | Customer identity authority for identity lifecycle; AVERGEO server owns trusted tenant authorization context | Membership and permissions revalidated server-side; no client-supplied trusted context | Provisioning/deprovisioning audit, revocation handling and least privilege | Contract TBD |
| Survey / field collection / measurement systems | Survey points, geometry, OTDR/OLTS, inspection and test evidence | Source remains origin; acceptance authority depends on subject and workflow | Preserve raw source, CRS, instrument/context and uncertainty; measurement does not create connectivity | Package identity, evidence digest, device/time provenance and duplicate detection | Contract TBD |
| Document management / evidence repositories | Evidence metadata, binary content, approvals and references | AVERGEO Evidence Record metadata is authoritative for AVERGEO identity/access; external repository authority for its own content | Storage adapter is not domain authority; stable references and access checks required | Content version/digest, transfer integrity, access audit and retention linkage | Contract TBD |
| Monitoring / observability | Health, metrics, traces and operational logs | Operational platform/customer monitoring authority; not canonical domain state | Tenant-sensitive telemetry minimized; logs do not replace security/domain audit | Correlation, redaction, retention and incident linkage | Contract TBD |
| Offline devices / transfer stations | Operations, evidence packages, reference data and acknowledgements | Server accepted state is authoritative; device state remains provisional | Eligibility, tenant scope, device identity, revocation and conflicts revalidated | Operation IDs, signed packages where applicable, replay protection and explicit acknowledgements | Contract TBD |

**Integration contract minimum:** named parties and system owners; data domains/fields; direction and purpose; authoritative source per field; schema/API version; source identity and namespace; classification and transfer restrictions; tenant and actor context; validation and conflict policy; idempotency and replay; temporal/CRS semantics; evidence and audit; failure/quarantine/recovery; retention; revocation; and contract owner.

## 7. Deployment responsibility matrix

Customer-controlled On-Premises is the primary first-release target; Compact/local is limited to development, demonstration and controlled evaluation; Dedicated/Private Cloud, Shared SaaS and full air-gap are deferred. These are product-scope decisions, not validated support claims. The responsibility matrix records the accepted default split and remaining customer/contract-specific assignments.

| Responsibility | Compact / local (evaluation only) | Customer-controlled On-Premises (primary target) | Dedicated / Private Cloud (deferred) | Shared Cloud SaaS (deferred) | Air-gapped overlay (deferred) |
|---|---|---|---|---|---|
| Infrastructure, host and network operation | Evaluation host owner TBD | Customer accountable for infrastructure, host, network zones and OS | Deferred | Deferred | Deferred |
| Application installation and upgrades | Evaluation-only procedure TBD | Customer/operator installs approved product packages; supplier provides release artifacts, installation guidance and product updates under contract | Deferred | Deferred | Deferred |
| Database and PostGIS operations | Evaluation only | Customer or customer-contracted operator owns database/PostGIS operations, patching and backup/restore | Deferred | Deferred | Deferred |
| Tenant provisioning and isolation | Single evaluation tenant only; safeguards remain | Customer appoints tenant/organization administrators; platform tenant boundary and server-side authorization remain mandatory | Deferred | Deferred | Deferred |
| Identity provider and credential lifecycle | Evaluation identity only | Customer owns IdP and principal lifecycle; product enforces validated identity and membership context | Deferred | Deferred | Deferred |
| Authorization policy and privileged access | Customer/tenant security owner TBD | Customer security owner; support exception policy TBD | Joint boundary and scoped support access TBD | Provider privileged support requires explicit scoped, approved, time-bound and audited access | Offline privileged access and later review process TBD |
| Encryption and key custody | Local key owner and recovery responsibilities TBD | Customer key custody expected to be decided contractually | Customer/provider key custody split TBD | Provider-managed vs customer-managed keys TBD | Offline key generation, rotation, escrow/recovery and revocation TBD |
| Data classification, residency and privacy | Customer/jurisdiction decision | Customer/jurisdiction decision | Contract and jurisdiction decision | Provider/customer shared obligations; residency region TBD | Customer/jurisdiction decision; transfer media controls |
| Evidence storage, integrity and malware handling | Adapter, quarantine and scanner responsibility TBD | Customer-selected storage/inspection services TBD | Contracted storage and inspection boundary TBD | Provider storage/inspection obligations TBD | Offline scanning, transfer station and content provenance TBD |
| Backup, restore and disaster recovery | Evaluation data only | Customer or contracted operator owns backup, restore and recovery execution; product supplier documents product-specific recovery requirements | Deferred | Deferred | Deferred |
| Monitoring, audit and incident response | Local operator and security owner TBD | Customer SOC/operations and product support boundary TBD | Joint incident and evidence handling TBD | Provider detection/response plus customer notification/cooperation TBD | Local logs, transfer evidence and delayed incident reporting TBD |
| Import, integration and source authority | Local source owner and steward TBD | Customer integration owner TBD | Contract-defined | Provider integration platform vs customer source authority TBD | Package issuer, courier/transfer custodian and import reviewer TBD |
| Offline devices and field operations | Optional; enrollment and custody TBD | Customer device owner and sync operator TBD | Customer field device governance TBD | Provider sync service; customer device owner duties TBD | Explicit air-gap transfer, signing, validation and reconciliation chain TBD |
| Support, data export and exit | No production support commitment | Customer controls customer data export and access; supplier support is contract-scoped, approved, time-limited and audited; exit/deletion terms remain contractual | Deferred | Deferred | Deferred |

The accepted On-Premises split is a product default, not a substitute for a customer contract. Before production use, each customer must name the accountable/responsible organizations and principals, define exceptions, and complete a RACI/contract annex including subprocessors and external identity/storage providers.

## 8. Cross-register invariants

1. Tenant scope is enforced end-to-end; no file, export, cache, graph projection, job, integration or support path is exempt.
2. Asset ownership, tenant membership, organization hierarchy, operator responsibility and support authority remain distinct.
3. Source origin is not source authority. Authority is field-, purpose-, tenant- and time-scoped.
4. Imports are staged, validated, reconciled and separately committed; no implicit authoritative overwrite or last-write-wins.
5. Domain history, security audit, operational logs and evidence content remain distinct but appropriately linked.
6. Retention is record-class and jurisdiction/customer-aware; no universal duration is invented.
7. Legal holds and disposition decisions propagate to linked evidence and applicable copies; technical limits are disclosed.
8. CRS, coordinate operation, positional quality and geometry purpose are explicit; spatial coincidence never creates topology.
9. Evidence identity is independent of binary storage location; finalized versions and integrity provenance are preserved.
10. Offline state is provisional until server-side authorization and reconciliation; client clocks and cached authority are not trusted.
11. Derived data remains non-authoritative, tenant-safe, versioned and freshness-aware.
12. Core security and data-integrity safeguards cannot be made optional by edition or deployment profile.

## 9. Product Owner decisions and customer-specific inputs

Product-level decisions are recorded in [G2-PO-DEC-001](g2-product-owner-decisions.md). The decision record accepts or explicitly defers all ten G2-PO items; the remaining customer-specific inputs are tracked separately and must not be invented centrally.

| Decision ID | Disposition | Remaining input / closure condition |
|---|---|---|
| G2-PO-01 | ACCEPTED | Customer-controlled On-Premises is the primary first-release target; Compact/local is evaluation-only; Dedicated/Private Cloud, Shared SaaS and full air-gap are deferred. |
| G2-PO-02 | ACCEPTED | Single-customer, customer-controlled deployment initially; tenant security invariants remain mandatory; multi-tenant SaaS deferred. |
| G2-PO-03 | ACCEPTED — vocabulary only | Actual labels and handling obligations require customer/jurisdiction classification. Unknown data is not Public. |
| G2-PO-04 | DEFERRED — customer-specific | Named Asset Owner, Network Operator, stewards, approvers and tenant administrators must be appointed for each customer. |
| G2-PO-05 | ACCEPTED — governance approach | Record-class schedules and legal-hold/disposition controls; actual durations and legal basis remain customer/jurisdiction inputs. |
| G2-PO-06 | ACCEPTED — product scope | 2D fiber-network GIS core; advanced 3D, point-cloud, full CAD/BIM authoring and specialist spatial workflows deferred. |
| G2-PO-07 | ACCEPTED — integration boundary | Governed file-based GIS exchange and documented API contracts first; prebuilt OSS/BSS/NMS/EMS/SDN/ERP/CRM connectors deferred. |
| G2-PO-08 | ACCEPTED — responsibility baseline | Customer controls infrastructure and data operations; product supplier controls product artifacts and product maintenance; exact contract/support boundary remains customer-specific. |
| G2-PO-09 | ACCEPTED — no unsupported promises | No numeric SLA/RPO/RTO/performance promise until workload and recovery evidence exists. |
| G2-PO-10 | ACCEPTED — deferred capability | Full air-gap and field-device offline sync are outside first release; no vendor-hosted runtime dependency is required for core on-prem operations. |

## 10. Evidence and closure requirements

To close this register package and G2:
- Customer/jurisdiction authorities must supply actual classification, retention, privacy, residency, legal-hold and data-rights requirements before their data is processed.
- Domain owners and system-of-record contracts must be assigned for selected first-release domains/integrations.
- Spatial authority and purpose-specific quality requirements must be documented for selected workflows.
- The threat/trust-boundary register must receive Architecture and Security review; likelihood, impact, residual risk and risk owners must be recorded.
- The selected deployment responsibility model must be reviewed against a concrete customer operating context.
- Platform compatibility candidates must be reviewed and the G3 evidence plan approved; no support claim may precede validation.
- Architecture and Security reviewers must record findings and unresolved high risks with owners and treatment.
- Product Owner must explicitly accept the completed G2 dossier.

Supporting G2 records:
- [Product Owner decisions](g2-product-owner-decisions.md)
- [Threat and trust-boundary register](g2-threat-trust-boundary-register.md)
- [Platform compatibility evidence register](g2-platform-compatibility-evidence.md)
- [External review findings and Unicode hygiene](g2-review-findings-and-unicode-hygiene.md)
- [Cross-document consistency review](g2-cross-document-consistency-review.md)
- [Domain accountability and closure matrix](g2-domain-accountability-and-closure-matrix.md)
- [G3–G6 controlled delivery framework](g3-g6-controlled-delivery-framework.md)

**Current disposition:** governance registers are a structured working baseline. Product-level first-release choices are recorded, while customer-specific legal and operational assignments remain deferred. G2 remains OPEN / NOT PASSED; no AVERGEO platform compatibility or runtime validation is claimed.
