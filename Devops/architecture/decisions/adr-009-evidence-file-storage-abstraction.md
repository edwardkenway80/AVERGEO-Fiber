# AVERGEO Fiber — ADR-009: Evidence and File Storage Abstraction

**Status:** Accepted at architectural-design level — D1–D24 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29; implementation validation deferred.  
**Priority:** P1  
**Date:** 2026-11-29  
**Decision owner:** Product Owner  
**Scope:** Evidence identity and lifecycle; file/object metadata; binary content storage abstraction; storage adapters; upload/download; integrity; security; versioning; evidence relationships; large-file transfer; local and air-gapped operation; backup, restore, portability, retention, legal hold, and controlled disposition.  
**Dependencies:** ADR-005, ADR-006  
**Related ADRs:** ADR-001, ADR-002, ADR-003, ADR-004, ADR-007, ADR-008, ADR-010, ADR-011, ADR-012  
**Implementation boundary:** This ADR defines product-level evidence and storage behavior. It does not select a filesystem, object-storage vendor, database, encryption product, malware-scanning engine, backup platform, file-transfer library, or deployment-specific storage topology.

## 1. Context

AVERGEO Fiber must preserve and make available evidence that supports infrastructure records and operational decisions. Examples include survey files, geospatial datasets, CAD/BIM models, photographs, field inspection forms, construction and As-Built packages, splice and test reports, OTDR/OLTS measurements, approvals, contracts, drawings, incident attachments, import source packages, exports, and other controlled documents.

Evidence is not the same thing as a file path or binary object. A file can be moved, replicated, versioned, quarantined, transformed, or migrated between storage systems while its business meaning and relationships remain stable. Conversely, the same bytes may be attached to different domain records for different purposes, and a changed file must not silently replace evidence that supported a previous approval or historical assertion.

The product must operate in Pro Local, Enterprise On-Premises/Air-Gapped, Dedicated/Private Cloud, and Cloud SaaS environments. Some deployments may have no internet access, no cloud object store, customer-controlled encryption keys, strict data residency, limited bandwidth, or large survey/point-cloud files. A single cloud vendor or machine-local filesystem path cannot be embedded in the canonical domain model.

The architecture must distinguish:
- an Evidence Record from the binary content it references;
- an Evidence Record from an external URL or temporary transfer location;
- the identity of a file version from a mutable storage locator;
- original source content from derived previews, conversions, thumbnails, and normalized copies;
- a successful upload from validated, accepted, or reviewed evidence;
- file integrity from authenticity, authority, or correctness;
- storage availability from domain-record validity;
- domain history, security audit, operational logs, and evidence content;
- retention and legal hold from ordinary storage cleanup.

## 2. Architectural foundations and boundaries

1. **ADR-005:** Tenant isolation, authorization, trusted actor context, protected actions, security audit, service identities, and privileged access govern every evidence operation and storage adapter.
2. **ADR-006:** Evidence identity, version history, provenance, temporal context, correction, retention, legal hold, archival, and controlled erasure follow the temporal/history contract. Evidence references must remain resolvable for the required retention period.
3. **ADR-008:** Imported source packages and attachments use the evidence/storage abstraction. ADR-008 owns ingestion, staging, validation, reconciliation, and commit; ADR-009 owns durable evidence identity and content-storage behavior.
4. **ADR-007:** Spatial evidence such as survey data, imagery, point clouds, CAD/BIM, and transformation grids retains its CRS, dimensionality, quality, and derivation metadata. ADR-009 stores and protects the content; it does not interpret spatial meaning.
5. **ADR-001–ADR-004:** Domain assets, topology, optical connectivity, circuits, allocations, and operational decisions own their domain semantics. Evidence supports those records but does not create or prove a domain relationship merely by being attached.
6. **ADR-010:** Offline transfer, delayed synchronization, duplicate delivery, and conflict behavior follow the synchronization contract. ADR-009 provides durable evidence identities and transfer capabilities.
7. **ADR-012:** Persistence, database technology, storage deployment, and migration mechanisms remain implementation decisions.

The Evidence & File Storage capability owns evidence identity, metadata, versioning, content access contracts, storage abstraction, integrity, and storage lifecycle. It does not own the business truth of the subject described by a file, the authority to approve a domain change, or the retention law applicable to a customer.

## 3. Decision drivers

- Stable evidence references must survive file moves, storage migration, replication, and deployment changes.
- Domain metadata and binary storage must be separated by an explicit contract.
- Local, air-gapped, on-premises, and cloud deployments must use the same product-level semantics.
- Original bytes and accepted historical versions must not be silently overwritten.
- Integrity verification must be independent from claims of authenticity or correctness.
- Evidence access must be tenant-safe, least-privilege, attributable, and auditable.
- Large files and interrupted transfers must be supported without weakening integrity.
- File type, content, malware, and archive risks must be handled before content is trusted or exposed.
- Derived previews and conversions must remain distinguishable from originals.
- Backup, restore, portability, retention, legal hold, and deletion must be explicit and testable.
- The product must not expose internal filesystem paths, permanent public URLs, or vendor-specific locators as domain identity.

## 4. Options considered

### Option A — Store binary files directly in domain records

Files are embedded in domain database rows or domain-specific records.

**Advantages:** Simple transactional association for small payloads; one backup boundary may be possible.  
**Disadvantages:** Couples binary lifecycle and database scaling to domain persistence; can impair large-file handling, portability, and deployment choice; encourages domain tables to become file stores.  
**Decision:** Rejected as the general product contract. A deployment-specific implementation may store small objects this way behind the abstraction where justified.

### Option B — Store machine-local paths in domain records

Domain records contain filesystem paths and modules open those paths directly.

**Advantages:** Minimal initial implementation complexity; easy to prototype locally.  
**Disadvantages:** Paths are deployment-specific, mutable, security-sensitive, and not portable across machines or storage migrations. They expose implementation details and make historical references fragile.  
**Decision:** Rejected.

### Option C — Require one cloud object-storage vendor

All deployments use a mandatory cloud object store and its vendor-specific APIs.

**Advantages:** Mature object lifecycle, scalable transfer, and broad operational tooling in suitable environments.  
**Disadvantages:** Incompatible with air-gapped/local deployments and customer constraints; introduces vendor coupling and external-service dependency.  
**Decision:** Rejected as a mandatory product dependency.

### Option D — Governed evidence domain with a portable storage abstraction

The product owns stable Evidence Records, metadata, version and relationship semantics. Binary content is handled by a storage contract implemented by deployment-appropriate adapters.

**Advantages:** Stable domain references, portability, offline operation, controlled access, and replaceable storage backends.  
**Disadvantages:** Requires adapter contracts, consistency handling, integrity verification, and lifecycle coordination.  
**Decision:** Selected.

## 5. Approved architectural decisions

### D1 — Separate Evidence Record identity from binary content

**Decision:** An Evidence Record shall be a first-class governed domain record with a stable opaque identity. It is distinct from the bytes, storage object, storage key, filesystem path, URL, filename, or transfer session used to hold or deliver its content.

An Evidence Record may refer to one or more content versions or representations under explicit rules. A single binary object may be referenced by multiple Evidence Records only where the relationship and access semantics are independently authorized and traceable.

### D2 — Use immutable opaque identifiers for evidence and content versions

**Decision:** Evidence Record identity and Evidence Version identity shall be stable and non-semantic. They must not encode tenant names, filesystem paths, customer identifiers, filenames, or storage-vendor details.

Storage locators are adapter-managed implementation references and may change without changing Evidence Record identity. A content digest is an integrity identifier for bytes, not a substitute for Evidence Record identity or proof of the real-world subject.

### D3 — Separate authoritative metadata from binary storage

**Decision:** The product's governed metadata record is authoritative for evidence identity, classification, relationships, provenance, version status, access policy, and retention disposition. The storage adapter is responsible for binary content persistence and retrieval under the storage contract.

Metadata shall include, as applicable:
- Evidence Record and version identifiers;
- tenant and permitted organizational scope;
- evidence category and business purpose;
- display filename and declared media type;
- detected media type and size;
- source/creator/submitter and capture/receipt context;
- content digest and algorithm identifier;
- version, lifecycle, review, and integrity status;
- retention class, legal-hold state, and classification;
- storage adapter reference, without exposing it as public domain identity;
- domain relationship references and provenance.

A storage adapter's metadata or object tags must not become the sole authoritative source for business meaning or access policy.

### D4 — Provide a deployment-neutral storage contract

**Decision:** All modules shall interact with content through a stable storage abstraction. The contract shall support, as applicable:
- create/stage content;
- finalize or commit a content object;
- retrieve content through an authorized operation;
- stream or range-read large content;
- inspect content metadata and integrity;
- copy/replicate or migrate content;
- mark content for retention, archival, or disposition;
- delete eligible content under an authorized disposition;
- report availability and storage-operation failures.

The contract shall not expose vendor-specific SDK types or filesystem paths to domain modules. Adapters may expose deployment-specific operational capabilities behind explicit capability declarations.

### D5 — Support multiple storage adapter classes without mandating one vendor

**Decision:** Product deployments may use one or more governed adapters appropriate to their environment, including:
- local managed filesystem storage;
- customer-managed network or on-premises storage;
- object storage through a portable adapter contract;
- cloud-provider object storage through optional provider adapters;
- removable or controlled offline media workflows where explicitly governed.

A deployment may combine adapters by classification, tenant, evidence category, size, or policy. No cloud service is mandatory. A deployment must declare which capabilities it supports and any limitations.

### D6 — Storage locators and temporary access URLs are never evidence identity

**Decision:** Internal paths, object keys, signed URLs, download tokens, CDN URLs, and temporary transfer locations shall not be exposed as durable Evidence Record identifiers or embedded as the sole reference in domain history.

Externalized access shall use authorized, scoped, revocable or expiring access mechanisms appropriate to the deployment. A temporary URL must not grant broader access than the authenticated request and must not be treated as a permanent bookmark.

### D7 — Preserve original content and make evidence versions explicit

**Decision:** Once an Evidence Version is finalized, its content bytes shall be treated as immutable. Replacing a file creates a new Evidence Version or a new Evidence Record according to the business meaning and explicit versioning policy; it does not overwrite the previous finalized bytes.

Version history shall preserve, where applicable:
- version identity and sequence;
- content digest and size;
- received/created time and actor;
- source and provenance;
- reason for revision or replacement;
- review/acceptance state;
- relationships to prior/superseding versions;
- retention and legal-hold context.

A new version does not automatically inherit approval or acceptance from an earlier version.

### D8 — Distinguish evidence identity, version, and content deduplication

**Decision:** Content deduplication may be used as a storage optimization only when it preserves Evidence Record identity, version semantics, authorization isolation, and retention behavior.

Deduplication must not expose whether another tenant or organization possesses particular content. Cross-tenant deduplication that creates observable existence, timing, size, or access side channels is prohibited unless a formally approved security design demonstrates isolation. The product must be able to retain separate governed evidence records even when their bytes are identical.

### D9 — Verify content integrity with explicit algorithms and lifecycle points

**Decision:** The product shall support cryptographic content digests with an explicit algorithm identifier and digest value. A deployment policy shall identify approved algorithms and migration behavior as cryptographic guidance evolves.

Integrity shall be calculated or verified at defined lifecycle points, including receipt/finalization and retrieval or scheduled verification where required. A mismatch shall be recorded as an integrity failure and shall prevent the affected content from being represented as verified.

A matching digest demonstrates byte-level consistency against the recorded digest; it does not prove who created the content, whether the content is truthful, or whether it is legally admissible.

### D10 — Treat upload as a staged, controlled lifecycle

**Decision:** Evidence content shall follow a governed lifecycle with at least these observable states:

1. **Initiated** — an authorized upload intent and scope are created.
2. **Receiving** — bytes are being transferred into a non-authoritative staging area.
3. **Received** — transfer completed; content is not yet trusted or accepted.
4. **Inspection Pending** — integrity, media, policy, and security checks are pending.
5. **Quarantined** — content is isolated due to suspicious, unsupported, or policy-blocked conditions.
6. **Available for Review** — required technical checks passed; business review may still be pending.
7. **Accepted / Approved** — an authorized workflow has accepted the evidence for its declared purpose.
8. **Rejected** — evidence was rejected with a reason and retained or disposed according to policy.
9. **Archived / Restricted** — content is retained but ordinary access or processing is limited.
10. **Disposition Pending / Disposed** — authorized retention disposition is in progress or completed.

Implementations may add internal states but must preserve these meanings. Transfer completion, technical inspection, and business approval are separate facts.

### D11 — Validate content type and content structure defensively

**Decision:** The platform shall not trust filename extensions or client-declared MIME types as proof of actual content type.

Validation shall consider, as applicable:
- declared filename and media type;
- detected signature/content type;
- file size and configured limits;
- parser-level structural validation for supported formats;
- archive entry count, nesting, expansion ratio, and path traversal risks;
- malformed or polyglot content;
- active content or embedded executable/script risks;
- supported format and version profile;
- tenant, classification, and workflow policy.

Unsupported or ambiguous content shall be rejected, quarantined, or retained in an explicitly restricted state according to policy. Parsing one format successfully does not establish that the content is safe or semantically correct.

### D12 — Malware and content security controls are policy-governed

**Decision:** Deployments shall define appropriate malware/content inspection controls for the threat model and supported content types. Inspection may include malware scanning, sandboxing, content disarm/reconstruction, or specialized parsers where justified.

The product shall distinguish **not scanned**, **scan pending**, **scan passed**, **scan failed**, and **scan unavailable**. Where policy requires scanning, unavailable inspection shall not silently become a pass. Air-gapped deployments may use locally managed engines and signature updates or an approved controlled review process; no external scanning service is mandatory.

A scan result is time- and engine/version-dependent evidence, not a permanent guarantee that a file is harmless.

### D13 — Model evidence relationships explicitly and with typed semantics

**Decision:** Evidence shall be linked to domain subjects through explicit, governed relationship types. Examples include supporting, documents, records, depicts, measures, verifies, approves, supersedes, or is attached to a workflow.

A generic untyped reference or unrestricted polymorphic pointer is not sufficient for relationships that carry business or security meaning. Relationship rules shall define permitted subject types, cardinality, scope, effective period, and authorization as applicable.

Attaching evidence to an Asset, Network Node, Cable, Fiber, Splice, Circuit, Incident, Work Order, Import Operation, or Approval does not by itself validate the subject or prove that the described event occurred.

### D14 — Keep evidence review and business approval separate from technical validation

**Decision:** File integrity, media validation, malware scanning, metadata extraction, and format parsing are technical processing outcomes. Evidence review and business approval are separate governed decisions.

Where a workflow requires review, the record shall capture reviewer/approver identity, trusted context, decision, reason, time, scope, and the exact Evidence Version reviewed. Approval of one version does not automatically approve a later version. A reviewer must not be represented as having reviewed unavailable, inaccessible, or unverified content.

### D15 — Preserve provenance and capture context

**Decision:** Evidence provenance shall record, where known and applicable:
- creating, capturing, submitting, receiving, or exporting agent;
- source system, organization, device, or field process;
- capture time, source-reported time, receipt time, and recorded time as distinct concepts where relevant;
- location and spatial metadata where appropriate;
- related project, work, survey, import, incident, or approval context;
- transformation, normalization, extraction, or redaction activities;
- original source reference and prior-version links;
- applicable policy and tool versions.

Missing or uncertain provenance remains explicit. The platform must not invent a capture location, author, timestamp, or source identity.

### D16 — Derived representations must remain linked to the original

**Decision:** Thumbnails, previews, transcodes, OCR text, extracted metadata, normalized documents, redacted copies, converted GIS/CAD/BIM files, and other derivatives shall be identified as derived representations, not silently substituted for original content.

A derived representation shall retain its source Evidence Version, derivation activity, tool/model/version, relevant parameters, generation time, and integrity metadata where material. Derivatives shall have their own access, retention, and review rules as needed. A preview is not automatically the authoritative evidence object.

### D17 — Enforce tenant and resource authorization on every evidence operation

**Decision:** Every create, upload, inspect, preview, download, stream, copy, export, share, restore, migrate, archive, and disposition action shall be authorized server-side under ADR-005 for the exact tenant, organization, resource scope, and protected action.

Storage adapters must not become an alternate authorization path. Direct access to underlying storage must be restricted to the adapter's service identity and authorized operational roles. Cross-tenant existence, filenames, metadata, errors, object sizes, and access patterns must not be disclosed without authorization.

### D18 — Record security-relevant evidence access and administrative actions

**Decision:** Security audit shall capture access and lifecycle actions at the level required by ADR-005 and applicable policy, including sensitive preview/download/export, permission changes, privileged access, quarantine release, legal-hold changes, restore, migration, and disposition.

Audit records shall identify the actor/service, tenant/security context, target Evidence Record/version, action, outcome, time, and relevant correlation/reference information. Audit logs are distinct from Evidence Records and ordinary application diagnostics.

### D19 — Support resumable and large-file transfer safely

**Decision:** The storage contract shall support streaming and, where justified by deployment and file size, chunked/resumable transfer. Transfer sessions shall be bound to an authorized actor/service, tenant, Evidence Record/version intent, and expiry policy.

Chunk order, expected length, chunk integrity, final content digest, duplicate chunk handling, interruption, retry, and finalization shall be explicit. Incomplete transfers remain non-authoritative staging content and must be subject to expiry and cleanup rules. A successful chunk upload does not imply a finalized Evidence Version.

### D20 — Define consistency between metadata and binary content

**Decision:** Evidence metadata and binary content may be stored in separate systems, but the product must define a recoverable lifecycle for their consistency.

The contract shall distinguish:
- upload intent created but no bytes received;
- bytes staged but metadata finalization failed;
- metadata created but content unavailable;
- content finalized but domain relationship not committed;
- interrupted copy or migration;
- deletion/disposition requested but not completed.

The product shall not report an Evidence Version as available/verified until required content finalization and integrity checks succeed. Reconciliation and orphan cleanup shall be controlled, attributable, and retention-aware. Implementations may use staged objects, commit markers, manifests, or other mechanisms, but the domain behavior must remain consistent.

### D21 — Govern backup, restore, replication, and disaster recovery

**Decision:** Each deployment shall define backup and recovery objectives for evidence metadata and binary content, including their relationship and consistency requirements.

Policies shall specify, as applicable:
- backup scope and schedule;
- content and metadata consistency points;
- encryption and key dependencies;
- retention and off-site or offline copies;
- replication lag and failure behavior;
- restore order and reference verification;
- recovery objectives and service limitations;
- integrity verification after restore;
- legal hold and retention preservation across backup copies.

A metadata backup without its required binary content, or binary backup without resolvable metadata, shall not be represented as a complete evidence recovery. Backup retention and eventual backup expiry must respect applicable legal hold and disposition policy.

### D22 — Support storage migration and portability without changing evidence identity

**Decision:** Content may be moved between adapters, storage classes, regions, devices, or vendors without changing Evidence Record or Evidence Version identity.

Migration shall preserve or verify content bytes, digest algorithm/value, version relationships, access classification, retention/hold state, provenance, and domain references. Migration shall be observable and recoverable; source content must not be removed until the destination is verified and the configured cutover/retention conditions are met.

Vendor-specific object keys, bucket names, mount paths, and endpoints remain adapter implementation details. Export and migration formats shall provide sufficient metadata and integrity manifests to reconstruct governed evidence references.

### D23 — Apply classification, retention, legal hold, and disposition policies

**Decision:** Evidence shall carry a governed classification and retention context appropriate to its purpose, source, tenant, contract, and applicable legal obligations.

Retention and disposition follow ADR-006 and customer/deployment policy; no universal retention period is imposed. Legal hold suspends ordinary disposition only within its authorized scope. Restriction, archival, anonymization/redaction, cryptographic key destruction, and deletion are distinct operations and must not be reported interchangeably.

Disposition shall consider primary content, derivatives, replicas, caches, staging areas, exports under product control, and backup lifecycle. Where immediate removal from immutable backups is not feasible, the product must accurately disclose the residual retention and enforce access restrictions until eligible expiry.

### D24 — Govern external evidence references and unavailable content

**Decision:** The product may record references to evidence held in external systems, but an external URL or connector pointer shall be modeled as an external reference, not falsely represented as a locally preserved binary Evidence Version.

External references shall capture source identity, access method, responsible system, reference time, available integrity/metadata evidence, authorization requirements, and availability status where supported. Their availability and retention depend on the external system and contract.

If external content is unavailable, revoked, moved, or access is denied, the product must disclose that status and must not imply that the content was reviewed or preserved. Where durable evidence is required, the workflow must capture a governed copy or an approved preservation package.

## 6. Cross-decision invariants

The following 26 invariants are part of the approved architectural baseline:

1. Evidence Record identity is distinct from binary bytes, filenames, paths, URLs, and storage locators.
2. Evidence Version identity is stable and distinct from content digest identity.
3. Storage locators are replaceable adapter details and never canonical domain identity.
4. Evidence metadata and business relationships remain governed independently from binary storage.
5. A file upload or transfer completion does not imply technical validation, business acceptance, or approval.
6. Finalized Evidence Version content is immutable; replacement creates a new version or record.
7. Approval applies to the exact Evidence Version reviewed.
8. Content integrity does not prove authenticity, authority, truth, or legal admissibility.
9. Content digests include an explicit algorithm identifier and do not replace evidence identity.
10. Deduplication must not leak cross-tenant content existence or weaken retention semantics.
11. Declared MIME type and filename extension alone never establish actual content type.
12. Required security inspection that is unavailable is not silently treated as passed.
13. Quarantined or unverified content is not exposed as approved evidence.
14. Original content and derived representations remain distinguishable and traceable.
15. Evidence relationships are explicit, typed, scoped, and authorized.
16. Attachment to a domain record does not prove the truth of the file's contents or create domain relationships.
17. Evidence provenance and capture-time uncertainty are preserved; missing facts are not fabricated.
18. Every evidence operation is subject to tenant/resource authorization and trusted server-side context.
19. Underlying storage access is restricted; adapters do not bypass product authorization.
20. Sensitive evidence access and privileged lifecycle actions are security-audited.
21. Incomplete transfer content remains non-authoritative and expires under governed cleanup policy.
22. Metadata and binary consistency failures are detectable, recoverable, and not hidden by a success status.
23. Backup and restore must preserve resolvable metadata/content relationships and integrity evidence.
24. Storage migration does not change Evidence Record or Evidence Version identity and does not delete source content before verified cutover.
25. Retention, legal hold, restriction, and disposition follow ADR-006 and applicable policy, not a universal product default.
26. External references are not represented as preserved local evidence; unavailable content is disclosed accurately.

## 7. Boundaries with related ADRs

| ADR | Responsibility boundary |
|---|---|
| ADR-001 — Asset identity and lifecycle | Defines Asset identity, identity succession, ownership, and lifecycle. Evidence may document these subjects but does not redefine their identity. |
| ADR-002 — Physical network graph | Defines nodes, segments, routes, and physical relationships. Evidence may support inspection or as-built acceptance but does not create connectivity. |
| ADR-003 — Cable and optical continuity | Defines cable construction, fibers, splices, terminations, and optical paths. Test reports and diagrams are evidence; their attachment does not create continuity. |
| ADR-004 — Logical circuits and allocation | Defines circuits, services, resource allocation, capacity, and protection. Evidence may support approval or measurement but does not create an allocation or activation. |
| ADR-005 — Tenant and security | Defines tenant isolation, authorization, trusted context, privileged access, and security audit. ADR-009 applies those controls to evidence and storage operations. |
| ADR-006 — Temporal history and provenance | Defines temporal assertions, evidence references, provenance, correction, retention, legal hold, and erasure. ADR-009 defines evidence identity, version, and content-storage behavior. |
| ADR-007 — Spatial representation and CRS | Defines spatial semantics, CRS, positional quality, and transformations. ADR-009 stores spatial files and derivatives without interpreting or altering those semantics implicitly. |
| ADR-008 — Import and reconciliation | Defines ingestion, mapping, validation, reconciliation, and commit. ADR-009 provides durable storage and evidence references for source packages and attachments. |
| ADR-010 — Offline synchronization | Defines offline operation and synchronization conflict handling. ADR-009 provides resumable content transfer and stable evidence identity. |
| ADR-012 — Persistence and migration | Selects persistence and implementation mechanisms. ADR-009 defines required storage behavior without selecting a technology. |

## 8. Validation requirements — future work, not executed

The following EV-001–EV-030 requirements are a proposed validation baseline for later implementation planning. They are not runtime tests, do not imply implementation exists, and do not constitute an approved execution authorization.

| ID | Scenario | Required outcome |
|---|---|---|
| EV-001 | Upload a file and finalize an Evidence Version | Stable Evidence Record/version identities and metadata are created; storage locator is not exposed as identity. |
| EV-002 | Move finalized content to another storage adapter | Evidence identity, version, provenance, and domain references remain unchanged. |
| EV-003 | Replace an approved file with revised bytes | A new version is created; prior version and its approval remain traceable. |
| EV-004 | Two Evidence Records contain identical bytes | Separate business identities and access policies remain independently enforceable. |
| EV-005 | Attempt cross-tenant content deduplication | No content-existence or access side channel is exposed. |
| EV-006 | Stored bytes differ from recorded digest | Integrity failure is recorded; content is not represented as verified. |
| EV-007 | Retrieve content and verify digest | Retrieved bytes match the recorded algorithm/value or a failure is reported. |
| EV-008 | Client declares a false MIME type or extension | Detected content is validated independently; unsupported/mismatched content is blocked or quarantined. |
| EV-009 | Upload archive with path traversal or excessive expansion | Archive is rejected/quarantined under policy; extraction cannot escape its controlled boundary. |
| EV-010 | Required malware scanning service is unavailable | State remains scan-unavailable/pending; no false pass or approval is recorded. |
| EV-011 | Malicious or suspicious content is detected | Content is quarantined; ordinary preview/download and domain acceptance are blocked. |
| EV-012 | Upload a large file with interrupted network transfer | Transfer resumes safely; incomplete content remains staged and non-authoritative. |
| EV-013 | Retry a chunk or upload request | Duplicate transfer operations do not corrupt content or create duplicate finalized versions. |
| EV-014 | Finalize a transfer with missing or reordered chunks | Finalization fails or remains pending; digest/length checks detect incomplete content. |
| EV-015 | Metadata finalization fails after bytes are staged | No false available state; recoverable staging/orphan state is identifiable and reconciled. |
| EV-016 | Content finalization succeeds but domain linking fails | Content remains safely addressable under governed state; no broken or falsely committed domain relationship. |
| EV-017 | User without permission requests preview or download | Server denies access; no storage locator or protected metadata is disclosed. |
| EV-018 | User attempts access using another tenant's Evidence ID | Access is denied without revealing cross-tenant existence. |
| EV-019 | Privileged administrator changes access or releases quarantine | Action is authorized, scoped, and recorded in security audit. |
| EV-020 | Attach evidence to a domain record | Typed relationship and authorization are enforced; attachment alone does not alter domain state. |
| EV-021 | Generate thumbnail, OCR, or converted representation | Derivative links to original version and records tool/version/parameters and integrity metadata. |
| EV-022 | Approve an Evidence Version then upload a new version | Approval remains associated only with the version actually reviewed. |
| EV-023 | Restore metadata and binary content from backup | References resolve and content integrity is verified; incomplete recovery is disclosed. |
| EV-024 | Restore content without required metadata or metadata without content | Recovery is marked incomplete; evidence is not represented as fully available. |
| EV-025 | Migrate content to a new adapter and simulate failure | Source remains intact until destination verification and governed cutover succeed. |
| EV-026 | Apply legal hold to evidence and derivatives | Ordinary disposition is suspended within hold scope; all relevant copies are tracked. |
| EV-027 | Expire retention for eligible evidence | Disposition follows policy across managed copies, derivatives, caches, and staging; outcome is attributable. |
| EV-028 | External evidence URL becomes inaccessible | External-reference status is disclosed; platform does not claim a preserved or reviewed local copy. |
| EV-029 | Operate in air-gapped deployment | Required upload, inspection, retrieval, integrity, and lifecycle functions operate without mandatory external services. |
| EV-030 | Export evidence package for migration or customer handover | Package includes content, stable identifiers, metadata, version/relationship manifest, provenance, and integrity verification data within authorized scope. |

## 9. Operational and governance consequences

### Positive consequences

- Evidence references remain stable across local, on-premises, air-gapped, and cloud deployments.
- Domain modules do not depend on vendor-specific paths or storage APIs.
- Original evidence and later revisions remain historically distinguishable.
- Integrity, security inspection, business review, and approval are separate auditable outcomes.
- Large files and interrupted transfers can be handled without treating partial content as complete evidence.
- Backup, restore, migration, and retention have explicit product-level requirements.
- Evidence can support asset, network, construction, operations, import, and approval workflows without becoming the source of domain truth.

### Costs and trade-offs

- A storage abstraction and adapters add implementation and operational complexity.
- Staging, quarantine, derivatives, replicas, and backups require storage lifecycle controls.
- Large-file transfer and integrity verification consume bandwidth and processing resources.
- Malware inspection and format validation capabilities vary by deployment; unsupported or offline conditions must remain visible.
- Retention and legal-hold behavior require customer/deployment policy and may constrain deletion or migration.
- Backup consistency across metadata and content requires coordinated operational procedures.

### Principal risks and mitigations

| Risk | Mitigation |
|---|---|
| Domain records depend on fragile local paths | Use stable Evidence IDs and adapter-managed locators. |
| Revised file silently replaces approved evidence | Immutable finalized versions and version-specific approvals. |
| Hash is mistaken for proof of authenticity | State integrity limits explicitly and preserve source/approval provenance. |
| Cross-tenant deduplication leaks information | Tenant-safe deduplication boundaries and authorization-independent identities. |
| Malicious files reach users or parsers | Staging, type detection, archive limits, inspection states, and quarantine. |
| Storage outage leaves metadata falsely available | Explicit consistency states, reconciliation, and recovery procedures. |
| Backup restores only metadata or only content | Coordinated recovery checks and resolvability/integrity verification. |
| Migration breaks references or loses evidence | Stable IDs, manifests, digest verification, and source retention until cutover. |
| Retention cleanup removes held evidence | ADR-006-aligned hold evaluation across managed copies and derivatives. |
| External links disappear while appearing preserved | Model external references separately and expose availability limitations. |

## 10. Standards and interoperability alignment

The following references inform the design. They do not prescribe AVERGEO's internal schema, storage vendor, retention schedule, encryption product, or approval workflow.

1. **W3C PROV-O.** Provides interoperable provenance concepts for evidence entities, capture/import/transform activities, and responsible agents. It does not require RDF/OWL internally and does not define evidence access authorization.
2. **RFC 9530 — Digest Fields.** Defines HTTP digest fields for communicating content digests. It informs interoperable transfer-integrity metadata but does not replace the product's Evidence Version identity, storage integrity lifecycle, or authenticity controls.
3. **RFC 9110 — HTTP Semantics.** Provides HTTP semantics relevant to representation metadata, conditional requests, and range requests for transfer. It does not mandate a particular resumable-upload protocol or storage backend.
4. **RFC 6838 — Media Type Specifications and Registration Procedures.** Provides the media-type registration framework. A declared media type remains untrusted input and must not replace content inspection.
5. **ISO 15489-1 — Information and documentation: Records management.** Informs records-management principles for evidence context, authenticity, reliability, integrity, and usability. It does not set AVERGEO's customer-specific retention periods or legal admissibility.
6. **ISO 14721 — Open Archival Information System (OAIS) Reference Model.** Informs long-term preservation, information packages, and archival responsibilities. It does not require AVERGEO to implement a complete OAIS repository or a specific archival product.
7. **ISO/IEC 27001 and ISO/IEC 27002.** Inform information-security management and control practices relevant to access, operations, suppliers, and information protection. Referencing them is not a certification or conformance claim.
8. **OWASP File Upload guidance.** Provides practical threat guidance for untrusted file uploads, validation, storage isolation, and content delivery. It is implementation guidance, not a substitute for product-specific threat modelling.

Any future conformance claim must be assessed against the applicable published edition, scope, and implemented controls. Referencing a standard here is not a claim of conformance or certification.

## 11. Approval and implementation boundary

This ADR records the approved product-level evidence and file-storage contract. It does **not** authorize:
- application code, storage adapters, upload/download APIs, transfer protocols, or file-processing jobs;
- database schema, ORM models, metadata tables, migrations, indexes, or persistence selection;
- selection or procurement of a filesystem, object-storage vendor, malware-scanning engine, backup platform, or encryption/key-management product;
- customer-specific retention schedules, legal-hold rules, data residency decisions, or legal determinations;
- production security-control configuration or external sharing policy;
- runtime, integration, performance, security, backup/restore, migration, or conformance testing;
- execution or closure of EV-001–EV-030.

Implementation and validation require separate scope approval, threat modelling, adapter contracts, deployment profiles, synthetic fixtures, and recorded evidence. No implementation or runtime validation is claimed by this ADR.

## 12. Decision summary

AVERGEO Fiber adopts a **governed Evidence Record and portable content-storage abstraction**. Evidence identity, metadata, relationships, provenance, versioning, access, and retention remain product-governed; binary content is handled through deployment-appropriate adapters without exposing paths or vendor locators as domain identity. Finalized versions are immutable, integrity is verifiable but is not confused with authenticity, and upload, inspection, review, approval, backup, migration, and disposition remain distinct controlled operations. The design supports local and air-gapped operation as well as cloud deployments without mandating a storage vendor.

## 13. Approval record

- **Approved scope:** D1–D24 and the 26 cross-decision invariants, at architectural-design level.
- **Approval date:** 2026-11-29.
- **Decision owner:** Product Owner.
- **Validation status:** EV-001–EV-030 are future validation requirements; not executed.
- **Implementation authorization:** Not granted.
- **ADR closure:** Remains open pending separately authorized implementation validation and evidence review.
