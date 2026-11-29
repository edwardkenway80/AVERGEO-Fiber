# AVERGEO Fiber — ADR-008: Import, Validation and Reconciliation

**Status:** Accepted at architectural-design level — D1–D24 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29; implementation validation deferred.  
**Priority:** P1  
**Date:** 2026-11-29  
**Decision owner:** Product Owner  
**Scope:** Governed ingestion of external and field data; source and dataset identity; source authority; staging; mapping; identity matching; layered validation; spatial/CRS handling; conflict classification; reconciliation; commit and rollback boundaries; idempotency; provenance; security; and operational accountability.  
**Dependencies:** ADR-001, ADR-005, ADR-006, ADR-007  
**Related ADRs:** ADR-002, ADR-003, ADR-004, ADR-009, ADR-010, ADR-011, ADR-012  
**Implementation boundary:** This ADR defines product-level behavior and governance. It does not select an ETL framework, message broker, database, schema, file format library, API framework, workflow engine, or implementation architecture.

## 1. Context

AVERGEO Fiber receives data from network operators, contractors, survey teams, GIS and CAD/BIM systems, OSS/BSS platforms, field applications, asset registers, measurements, and customer-managed datasets. Incoming records may describe new assets, changes to known assets, spatial representations, network topology, cable construction, optical connections, logical circuits, allocations, observations, or supporting evidence.

An import is not merely a file upload or bulk database write. A source may be incomplete, stale, duplicated, internally inconsistent, spatially ambiguous, or authoritative for only part of the information it contains. Two sources may describe the same real-world asset with different identifiers or geometries. A source may be trusted for one attribute and not for another. An apparently valid record may conflict with a current relationship, an accepted As-Built representation, a tenant boundary, or a temporal assertion.

The product must therefore distinguish:
- receiving data from accepting it;
- source origin from source authority;
- source record identity from product Asset identity;
- syntactic parsing from semantic validation;
- validation findings from reconciliation decisions;
- a proposed change from an accepted authoritative change;
- successful processing from successful domain commit;
- a retry from a new import operation;
- an imported assertion from a verified real-world fact.

The import process must be reusable across Pro Local, Enterprise On-Premises/Air-Gapped, Dedicated/Private Cloud, and Cloud SaaS deployments. It must not require an always-online service or a single centralized source registry.

## 2. Architectural foundations and boundaries

1. **ADR-001:** Product identity is stable and distinct from external identifiers. External identifiers are namespace-scoped; identity matching must not rely on geometry alone. Merge, split, succession, ownership, and lifecycle semantics remain governed by ADR-001.
2. **ADR-002:** Network topology is explicit. Geometry, intersections, shared coordinates, route alignment, or imported connectivity claims do not create graph relationships.
3. **ADR-003:** Cable construction and optical continuity use explicit typed resources and relationships. Imported splice, termination, mating, or passive-path claims require domain validation and must not be inferred from proximity.
4. **ADR-004:** Logical circuits, services, resource allocations, capacity, protection, and operational readiness remain governed by their own domain rules. Import cannot bypass allocation concurrency or activation controls.
5. **ADR-005:** Tenant isolation, trusted actor context, authorization, protected actions, service identities, and security audit apply to every import stage, preview, report, reconciliation, commit, retry, and export.
6. **ADR-006:** Imported assertions and changes preserve valid/effective time, recorded/transaction time, provenance, correction links, historical reconstruction, retention, and lawful disposition.
7. **ADR-007:** Geometry purpose, CRS, coordinate operations, dimensionality, positional quality, uncertainty, and spatial representation authority remain explicit. Import must preserve source coordinates and spatial provenance.
8. **ADR-009:** Source packages, attachments, evidence, and large files use the governed evidence/file-storage abstraction; import records must not depend on machine-local paths.
9. **ADR-010:** Offline-created operations, delayed uploads, duplicate retries, and synchronization conflicts follow the offline synchronization contract. This ADR defines the ingestion behavior, not the full offline protocol.
10. **ADR-012:** Persistence, transaction mechanisms, staging storage, queues, and migration technology remain implementation decisions.

## 3. Decision drivers

- No incoming data may become authoritative merely because it was parsed or imported successfully.
- Source identity, dataset version, record identity, authority, and provenance must be explicit.
- Preview and mapping must precede authoritative commit.
- Matching must preserve uncertainty and must never silently merge distinct assets.
- Validation must cover syntax, structure, references, domain semantics, spatial meaning, security scope, and temporal consistency.
- Invalid, unresolved, or conflicting records must be explainable and recoverable without corrupting accepted state.
- Reconciliation decisions must be attributable, reviewable, and reproducible.
- Commit atomicity, partial success, retry, and rollback behavior must be explicit for each governed import class.
- Repeated delivery of the same logical operation must not duplicate accepted domain effects.
- The same product contract must work for file imports, API integrations, scheduled synchronization, and field submissions.

## 4. Options considered

### Option A — Direct write with compensating cleanup
Incoming records are parsed and written directly to authoritative domain records, with cleanup or compensating updates after errors.

**Advantages:** Simple initial pipeline; low staging overhead.  
**Disadvantages:** Exposes authoritative state to partially processed data; makes identity conflicts, provenance, validation, and rollback difficult; risks destructive overwrites and tenant leakage.  
**Decision:** Rejected as the general product contract.

### Option B — Format-specific isolated importers
Each connector or file format implements its own mapping, validation, conflict, and commit rules.

**Advantages:** Format-specific flexibility; teams can optimize individual connectors.  
**Disadvantages:** Duplicated safety rules, inconsistent provenance, incompatible retry semantics, and unpredictable behavior across deployments and modules.  
**Decision:** Rejected as the governing model. Specialized adapters remain permitted behind a shared contract.

### Option C — Governed staged ingestion with explicit reconciliation and commit
Incoming data is captured as a source package, staged, mapped, validated, matched, reconciled, and committed through an authorized and attributable operation. Domain-specific adapters may vary, but the lifecycle, safety invariants, and outcome contract are shared.

**Advantages:** Protects authoritative state; supports reproducibility, explainability, retries, partial outcomes where authorized, and multiple deployment profiles.  
**Disadvantages:** Requires staging lifecycle management, policy versioning, conflict workflows, and additional operational controls.  
**Decision:** Selected.

## 5. Approved architectural decisions

### D1 — Import is a governed domain operation

**Decision:** All external or field-originated data that may create or change authoritative domain records shall pass through a governed ingestion contract. Direct writes that bypass required identity, validation, authorization, provenance, or reconciliation controls are not an approved import path.

An import may create candidates, observations, evidence references, or proposed changes without making them authoritative. Acceptance is a distinct decision and outcome.

### D2 — Distinguish source, dataset, delivery, record, and product identity

**Decision:** The model shall distinguish at least these concepts:
- **Source System:** the identifiable external system, organization-managed application, device class, or governed source endpoint.
- **Source Dataset:** a logical collection with a defined subject, scope, schema/format, authority context, and version or snapshot identity.
- **Source Delivery:** one received package, API response window, synchronization submission, or transfer instance.
- **Source Record:** a record within a source dataset, identified in its source namespace.
- **Import Operation:** one controlled attempt to process a delivery under a specific mapping and policy context.
- **Product Record / Asset:** the canonical AVERGEO domain identity and record governed by the relevant domain ADR.

A file name, upload timestamp, row number, or transient URL is not by itself a stable source identity.

### D3 — Source record identity must be namespaced and stable

**Decision:** A source record shall be identified using the source-system and dataset context plus the source's stable record key or a governed composite identity. Namespace rules must prevent unrelated sources from colliding.

Where a source provides no stable record key, the adapter must declare the fallback identity strategy and its limitations. A content hash may identify a particular payload/version, but must not automatically be treated as the enduring identity of a real-world asset.

Source key changes, dataset re-publication, and source-system replacement must be traceable; they must not silently create or merge Product Assets.

### D4 — Source origin and authority are separate, scoped properties

**Decision:** The platform shall record where data originated independently from whether that source is authorized or accepted as authoritative for a particular subject, attribute, relationship, representation, or workflow.

Authority shall be governed by a versioned source-authority policy that may be scoped by:
- tenant and organization;
- source system and dataset;
- domain entity or information class;
- attribute or relationship group;
- geography, network, project, or operational scope;
- representation purpose (for example Design, Construction, Survey, or accepted As-Built);
- effective period and applicable workflow.

No source is globally authoritative for every field merely because it is a recognized integration.

### D5 — Preserve the received source package and its identity

**Decision:** Each delivery shall have a stable identity and retain, or reference through ADR-009, the received source package or an integrity-verifiable representation sufficient for the configured retention and reproducibility requirements.

Capture metadata shall include, where available and applicable:
- source system and dataset identity;
- source record key strategy;
- source schema/format and declared version;
- delivery identifier and receipt time;
- source-declared capture, publication, or effective time;
- content hash or equivalent integrity evidence;
- declared CRS and relevant spatial metadata;
- licensing, usage rights, classification, and sensitivity;
- initiating actor or service identity and tenant/security context.

Missing metadata remains explicitly unknown; it must not be fabricated.

### D6 — Use a staged import lifecycle

**Decision:** The canonical lifecycle shall distinguish the following states. Implementations may use additional internal states but must preserve these observable meanings:

1. **Received** — delivery accepted for controlled processing; no domain acceptance implied.
2. **Inspected** — package integrity, format, and declared metadata assessed.
3. **Staged** — source records captured in an isolated, non-authoritative staging scope.
4. **Mapped** — source fields and structures mapped through an identified mapping version.
5. **Validated** — applicable validation profiles executed and findings recorded.
6. **Matched** — candidate links to existing Product Records resolved or explicitly left unresolved.
7. **Reconciliation Pending** — differences and proposed dispositions await policy or authorized review.
8. **Ready to Commit** — required checks and approvals have passed for the selected commit scope.
9. **Committed** — authorized domain changes accepted, with transaction and provenance evidence.
10. **Partially Committed** — only where the declared import policy explicitly permits independently committed units; each unit has a separate outcome.
11. **Rejected / Quarantined** — data or operations are prevented from authoritative commit for a recorded reason.
12. **Cancelled / Expired** — processing stopped under a governed action or lifecycle policy.

A job status must not conceal per-record outcomes. A job can be completed while containing rejected records, but the summary must disclose the exact outcome counts and commit scope.

### D7 — Mapping and transformation rules are explicit and versioned

**Decision:** Source-to-domain mapping shall be represented by an identifiable, versioned mapping definition or adapter contract. It shall define, as applicable:
- source field and structure interpretation;
- target domain concepts and permitted write scope;
- data type, units, code-list, enumeration, and normalization rules;
- defaulting and missing-value behavior;
- identifier namespace and matching inputs;
- relationship and collection handling;
- geometry and CRS interpretation;
- transformation and derivation rules;
- field-level authority and conflict behavior;
- validation profile references;
- mapping version and compatibility constraints.

Implicit defaults that alter business meaning are prohibited. A mapping change must not retroactively change the interpretation of an already committed import; the mapping version used must remain identifiable.

### D8 — Separate normalization from correction and enrichment

**Decision:** Technical normalization required to parse or represent data consistently shall be distinguishable from business correction, inferred enrichment, and authoritative domain change.

Examples include whitespace normalization, encoding conversion, unit conversion, code-list mapping, geometry transformation, inferred identifiers, and derived attributes. Each material transformation shall identify its rule/version and preserve source values or a recoverable source reference as required by policy.

An adapter must not silently convert a guessed value into an asserted source fact.

### D9 — Identity matching is evidence-based and uncertainty-preserving

**Decision:** Matching an incoming Source Record to a Product Record shall produce an explicit match assessment, not an implicit identity mutation.

Permitted outcomes include:
- exact source-key match within a valid namespace;
- confirmed match using approved identity evidence;
- candidate match requiring review;
- multiple plausible candidates / ambiguous;
- no match / candidate for creation;
- rejected match due to incompatible identity evidence.

Matching may consider external identifiers, owning organization, source-system keys, asset class, documented lineage, and other approved evidence. Geometry, proximity, address similarity, naming similarity, or attribute similarity may support candidate ranking but shall never independently prove identity.

A match score is evidence for triage, not authorization to merge or overwrite. Ambiguous matches must remain unresolved until an authorized resolution is recorded.

### D10 — Import matching must not perform implicit merge, split, or succession

**Decision:** Import shall not silently merge, split, replace, aggregate, or supersede Product Assets. Such operations must invoke the explicit identity-succession semantics and authorization rules of ADR-001, with the required predecessor/successor lineage and historical preservation.

A source's assertion that two records are duplicates is a reconciliation input, not a Product Asset merge command.

### D11 — Apply layered validation with explicit scope

**Decision:** Validation shall be composable and shall evaluate all applicable layers, including:

1. **Package validation:** readability, integrity, malware/security scanning where applicable, archive limits, file structure, and declared format.
2. **Syntax and schema validation:** encoding, required fields, data types, cardinality, structural constraints, and schema/version compatibility.
3. **Reference validation:** identifier namespaces, foreign references, code lists, organization/source references, and unresolved dependencies.
4. **Domain validation:** entity-specific rules, lifecycle transitions, typed relationships, compatibility, and domain invariants under ADR-001–ADR-004.
5. **Spatial validation:** CRS resolution, coordinate interpretation, geometry structure, dimensionality, positional-quality metadata, and purpose-aware fitness under ADR-007.
6. **Temporal and provenance validation:** effective/recorded times, source timestamps, actor/source attribution, policy versions, and correction links under ADR-006.
7. **Security and scope validation:** tenant, organization, authorization, protected-action, and trusted-context checks under ADR-005.
8. **Cross-record and batch validation:** uniqueness, duplicate detection, referential consistency, graph integrity, allocation conflicts, and batch-level dependencies.
9. **Reconciliation validation:** proposed changes against current authoritative state, source authority, accepted representations, and concurrent modifications.

Not every validation layer applies to every data class; applicability must be declared by the versioned import profile. Skipping a layer must be explicit and justified, never inferred from missing implementation.

### D12 — Validation profiles and findings are versioned and explainable

**Decision:** Validation shall use an identifiable, versioned profile appropriate to the source, dataset, domain scope, customer policy, and intended workflow.

Each finding shall provide, where applicable:
- stable finding code and rule/profile version;
- severity and disposition requirement;
- affected source record and field/relationship;
- concise explanation and machine-readable context;
- expected or permitted value/range where meaningful;
- remediation guidance;
- whether the finding blocks commit;
- whether an authorized exception is possible;
- the evidence and policy context used.

Severity classes shall distinguish at least blocking errors, warnings, and informational findings. A warning does not become a pass, and an exception does not erase the original finding.

Changing a validation profile must not silently rewrite the recorded result of a previous import. Revalidation under a new profile creates a separately attributable result.

### D13 — Missing, unknown, and invalid values remain distinct

**Decision:** Import semantics shall distinguish absent values, explicit nulls, unknown values, invalid values, not-applicable values, and values intentionally withheld or redacted, where the source format and domain support those distinctions.

A missing source value must not be interpreted as a request to clear a current domain value unless an explicit, authorized field-level update contract says so. Unknown positional quality, unknown CRS, and unresolved identity must not be converted into zero error, a guessed CRS, or a confirmed match.

### D14 — Invalid and unresolved records are isolated from authoritative state

**Decision:** Records that fail blocking validation, have unresolved critical references, or contain ambiguous identity or authority conflicts shall be rejected or quarantined from authoritative commit according to the import profile.

Quarantine shall preserve the source reference, findings, and provenance under access and retention policy. Quarantined data must not appear as authoritative inventory or be used as valid topology, optical continuity, circuit capacity, or operational state.

A quarantined record may be corrected and resubmitted through a new attributable processing attempt; prior findings and outcomes remain traceable.

### D15 — Reconciliation compares proposed state with authoritative state

**Decision:** Reconciliation shall compare incoming assertions with the current applicable Product Record and relevant historical/temporal context, rather than simply replacing stored values.

For each proposed change, the platform shall identify:
- the matched target or proposed new record;
- source and authority context;
- current authoritative value/relationship/representation;
- incoming value/relationship/representation;
- material difference and affected scope;
- temporal applicability;
- relevant domain and security constraints;
- validation findings and policy versions;
- proposed disposition and required authority.

Reconciliation is not merely a visual diff; it is a governed decision about whether and how an incoming assertion may affect the domain.

### D16 — Use explicit conflict classes and dispositions

**Decision:** Reconciliation shall classify material differences into governed categories, including:
- no material change;
- new candidate record;
- accepted source update within declared authority;
- lower-authority or stale-source conflict;
- concurrent modification conflict;
- identity ambiguity or duplicate candidate;
- incompatible domain relationship or invariant violation;
- spatial/CRS/quality conflict;
- temporal overlap or backdating conflict;
- missing or withdrawn source assertion;
- unauthorized or out-of-scope change;
- policy/version incompatibility.

Permitted dispositions shall include accept, reject, defer, quarantine, request source correction, retain current authoritative value, create a new representation/version, or escalate for authorized review. A disposition must record its actor/process, reason, scope, and policy context.

### D17 — No implicit authoritative overwrite or last-write-wins

**Decision:** Incoming values shall not automatically overwrite authoritative data merely because they are newer by receipt time, have a higher apparent precision, or arrived through a successful import.

A field or relationship may be automatically accepted only where a versioned source-authority policy explicitly grants that source write authority for the exact scope and the proposed change passes all required validation, concurrency, temporal, and security checks.

Last-write-wins is not an acceptable general reconciliation policy for identity, ownership, topology, optical connectivity, logical allocation, accepted As-Built state, or other safety-critical domain facts.

### D18 — Distinguish record-level, unit-level, and batch-level atomicity

**Decision:** Every import profile shall declare its commit atomicity boundary before execution. Supported conceptual policies are:

- **Atomic batch:** all records in the declared batch commit together or none do.
- **Atomic independent units:** independently valid and complete units may commit separately; dependencies within each unit remain atomic.
- **Record-level commit:** permitted only for data classes whose records are genuinely independent and whose partial outcome is safe and explicitly approved.

The product shall not silently fall back from an atomic policy to partial success. Dependencies between records, graph structures, identity operations, relationships, and domain transactions must be included in the atomicity analysis.

The chosen policy, scope, committed units, rejected units, and failure reason must be visible in the final report. Rollback or compensation behavior must preserve ADR-006 history and must not pretend that an already accepted real-world action never occurred.

### D19 — Commit is a separately authorized and revalidated action

**Decision:** Preview, mapping, validation, and reconciliation do not grant permission to commit. Commit requires a trusted server-side actor/service context and authorization under ADR-005 for the exact tenant, organization, domain scope, and protected action.

Immediately before commit, the platform shall recheck material assumptions that may have changed since preview, including target version/concurrency token, source authority, validation profile, policy version, tenant scope, and relevant domain invariants.

Where a required assumption is stale or unresolved, commit shall be blocked or returned for revalidation. A user-interface permission or client-supplied actor/tenant identifier is not an authorization boundary.

### D20 — Idempotency is a first-class import contract

**Decision:** Each logical delivery/operation shall have a stable idempotency identity scoped to its source and security context. Retries of the same logical operation must not duplicate accepted domain effects.

Idempotency shall distinguish:
- same operation retried after timeout or lost acknowledgement;
- same source dataset delivered again as a new delivery;
- new source version containing unchanged records;
- changed payload under a reused source key;
- intentionally repeated business event.

A repeated operation with the same key and equivalent payload returns or resumes its known outcome. Reuse of the same key with materially different content is a conflict and must not be treated as a successful duplicate. Idempotency does not mean ignoring legitimate new versions or subsequent business events.

### D21 — Preserve temporal history and provenance for every material import effect

**Decision:** Every accepted domain effect shall retain the provenance and temporal context required by ADR-006, including the source dataset/delivery/record, import operation, mapping and validation versions, relevant transformation, reconciliation disposition, trusted actor or service, reason, and effective/recorded time where applicable.

An import correction creates a governed correction or superseding assertion; it does not silently rewrite the earlier accepted assertion. Rejected, quarantined, and superseded attempts remain traceable under the applicable retention and privacy policy.

### D22 — Spatial data must retain its source meaning and transformation lineage

**Decision:** Spatial imports shall follow ADR-007. They must preserve source coordinates and declared CRS metadata, distinguish CRS assignment/correction from coordinate transformation, identify the coordinate operation and required resources, and retain the resulting representation's lineage.

Unknown or ambiguous CRS must not be guessed. Geometry repair, snapping, simplification, reprojection, or coordinate transformation shall be explicit derived operations with method/version/provenance. A spatial validation pass does not establish network topology or physical connectivity.

### D23 — Imports are tenant-scoped, least-privilege, and accountable

**Decision:** Every source package, staged record, validation result, preview, reconciliation item, commit, retry, report, and evidence reference shall be scoped and protected under ADR-005.

The trusted security context must be established server-side. Background jobs and service identities must carry verifiable initiating-actor, tenant, organization, purpose, and authorization context. Cross-tenant source references, identifiers, errors, search results, exports, and reconciliation suggestions must not disclose protected information.

### D24 — Govern source rights, sensitive data, and operational lifecycle

**Decision:** Import governance shall record and enforce applicable data classification, source licence/usage rights, contractual restrictions, personal/sensitive-data handling, retention class, and permitted processing purpose to the extent required by policy.

The platform shall support cancellation, expiry, retry limits, controlled purge/disposition, and cleanup of temporary staging data without prematurely deleting records or evidence subject to ADR-006 retention or legal hold. A successful import does not grant the product or customer rights to redistribute the source dataset.

## 6. Cross-decision invariants

The following 26 invariants are part of the approved architectural baseline:

1. Receipt or parsing never makes data authoritative.
2. Source origin and source authority are distinct.
3. Source identity and Product Asset identity are distinct.
4. Source record keys are interpreted within an explicit namespace.
5. A content hash identifies content integrity/version, not automatically a real-world asset.
6. Geometry or proximity alone never proves identity.
7. Ambiguous identity is not silently resolved or merged.
8. Import never silently performs Asset merge, split, succession, or aggregation.
9. Every material mapping/transformation is attributable to a versioned rule.
10. Missing, null, unknown, invalid, and not-applicable values are not conflated.
11. Missing values do not clear authoritative values without explicit update semantics.
12. Validation applicability and profile version are identifiable.
13. A warning, exception, or quarantine is not represented as an unqualified pass.
14. Invalid or unresolved records cannot enter authoritative state outside an explicitly governed exception path.
15. Import does not infer topology, splicing, termination, optical continuity, allocation, or service activation from geometry or co-location.
16. CRS and coordinate operations are explicit; unknown CRS is never guessed.
17. Source data and derived/transformed representations remain distinguishable.
18. Incoming data cannot overwrite authoritative values solely due to receipt time or apparent precision.
19. Reconciliation decisions are explicit, scoped, attributable, and reviewable.
20. Commit authorization is independent from preview or validation permission.
21. Commit rechecks material concurrency and policy assumptions.
22. Atomicity and partial-commit rules are declared before execution and disclosed afterward.
23. A retry of the same logical operation does not duplicate accepted domain effects.
24. Every accepted material effect preserves required temporal history and provenance.
25. Tenant boundaries and trusted actor context apply to all stages, reports, and background work.
26. Import profiles and validation outcomes do not authorize implementation technology or waive domain invariants.

## 7. Boundaries with related ADRs

| ADR | Responsibility boundary |
|---|---|
| ADR-001 — Asset identity and lifecycle | Defines canonical identity, external identifier namespaces, matching evidence principles, merge/split/succession, ownership, and lifecycle. ADR-008 invokes those rules; it does not redefine them. |
| ADR-002 — Physical graph and routes | Defines topology and physical network relationships. ADR-008 validates imported graph assertions but cannot infer connectivity from geometry. |
| ADR-003 — Cable and optical continuity | Defines construction, fibers, endpoints, splices, terminations, passive paths, and tracing. ADR-008 imports explicit claims and validates them against these rules. |
| ADR-004 — Logical circuits and allocation | Defines circuits, services, capacity, protection, and resource allocation. ADR-008 cannot bypass resource-allocation concurrency or readiness gates. |
| ADR-005 — Tenant and security | Defines tenant isolation, authorization, trusted context, privileged actions, and security audit. ADR-008 applies these controls throughout ingestion. |
| ADR-006 — Temporal history and provenance | Defines temporal semantics, correction, provenance, reconstruction, retention, legal hold, and erasure. ADR-008 supplies source and process context to that contract. |
| ADR-007 — Spatial representation and CRS | Defines geometry purpose, CRS, transformations, positional quality, and spatial history. ADR-008 preserves and validates those semantics. |
| ADR-009 — Evidence and file storage | Defines storage abstraction and file lifecycle. ADR-008 references source packages and evidence without prescribing binary storage. |
| ADR-010 — Offline synchronization | Defines offline synchronization and conflict resolution. ADR-008 provides the shared ingestion/reconciliation contract for incoming operations. |
| ADR-012 — Persistence and migration | Selects persistence and implementation mechanisms. ADR-008 mandates behavior, not a database or ETL technology. |

## 8. Validation requirements — future work, not executed

The following IM-001–IM-030 requirements are a proposed validation baseline for later implementation planning. They are not runtime tests, do not imply implementation exists, and do not constitute an approved execution authorization.

| ID | Scenario | Required outcome |
|---|---|---|
| IM-001 | Receive the same delivery twice with the same operation key | The second attempt resolves to the prior outcome; no duplicate domain effects. |
| IM-002 | Reuse an idempotency key with changed payload | Conflict is reported; changed content is not silently accepted as the original operation. |
| IM-003 | Two source systems use the same record key | Namespaces keep records distinct unless explicit identity evidence resolves them. |
| IM-004 | One source record has no stable key | Declared fallback identity and its limitations are recorded; no fabricated durable identity. |
| IM-005 | Source claims two Product Assets are duplicates | No merge occurs without the ADR-001 governed identity operation and authorization. |
| IM-006 | One incoming record matches multiple candidate Assets | Match remains ambiguous and is routed for authorized resolution. |
| IM-007 | Geometry/proximity is the only matching evidence | No confirmed identity match is produced. |
| IM-008 | Source is trusted for geometry but not ownership | Only the authorized spatial scope may be proposed/accepted; ownership remains unchanged. |
| IM-009 | Newer delivery contains a lower-authority value | Existing authoritative value is not overwritten; conflict and source authority are disclosed. |
| IM-010 | Required source metadata is absent | Missing provenance/CRS/time metadata remains unknown and is reported; no values are invented. |
| IM-011 | Source schema version is unsupported | Import is rejected or quarantined before authoritative commit with a clear compatibility finding. |
| IM-012 | Mapping version changes after a prior commit | Historical import remains interpretable using its original mapping version. |
| IM-013 | Missing field arrives for an existing record | Current value is preserved unless explicit field-level clearing semantics are authorized. |
| IM-014 | A record violates a domain invariant | Commit is blocked or the record quarantined; authoritative state remains unchanged. |
| IM-015 | Imported line geometry crosses a network segment | No node, branch, or physical connection is inferred from the crossing. |
| IM-016 | Imported fiber endpoints are co-located without splice evidence | Optical continuity is not created. |
| IM-017 | Source CRS is unknown or ambiguous | Coordinates remain unresolved/quarantined; no guessed transformation occurs. |
| IM-018 | Geometry is transformed or repaired during import | Source representation is preserved and derived output records operation/method/version lineage. |
| IM-019 | Positional quality is unknown | Unknown is retained; it is not treated as zero error or an automatic pass. |
| IM-020 | Batch includes valid, invalid, and conflicting records under atomic-batch policy | No partial authoritative commit occurs; per-record findings and batch failure are reported. |
| IM-021 | Batch uses explicitly approved independent-unit policy | Only complete independent units commit; dependencies remain atomic and each outcome is reported. |
| IM-022 | Failure occurs during commit | Declared atomicity is honored; no unreported partial domain effects remain. |
| IM-023 | Target record changes after preview but before commit | Concurrency check detects stale state and requires revalidation/reconciliation. |
| IM-024 | Same operation is retried after lost acknowledgement | Previously committed outcome is returned/resolved without duplicate effects. |
| IM-025 | Unauthorized user attempts preview, reconciliation, or commit outside scope | Server denies the protected action; no protected cross-tenant data is disclosed. |
| IM-026 | Background import executes under a service identity | Trusted initiating actor, service identity, tenant, scope, and correlation context remain attributable. |
| IM-027 | Backdated source correction is accepted | Valid/effective time and recorded/transaction time remain distinct; prior assertion is historically traceable. |
| IM-028 | Source dataset is withdrawn or licence expires | Policy-governed restriction/disposition is applied without silently rewriting accepted domain history. |
| IM-029 | A quarantined record is corrected and resubmitted | New processing attempt is attributable; prior findings and outcomes remain traceable. |
| IM-030 | Import report is exported | Report reflects actual committed/rejected/quarantined outcomes, policy versions, source scope, and tenant authorization; it does not claim success for uncommitted records. |

## 9. Operational and governance consequences

### Positive consequences

- One consistent ingestion contract can serve files, APIs, scheduled integrations, and field submissions.
- Authoritative domain state is protected from unvalidated bulk writes and silent source overwrites.
- Identity ambiguity and source-authority conflicts become explicit and reviewable.
- Import outcomes can be reproduced and explained using source, mapping, validation, policy, and actor provenance.
- Retries and partial failures have declared semantics rather than connector-specific assumptions.
- Spatial and domain integrity remain aligned with ADR-001 through ADR-007.
- Local, air-gapped, on-premises, and cloud deployments can apply the same product-level safety rules.

### Costs and trade-offs

- Staging and source-package retention require storage and lifecycle governance.
- Mapping, validation, authority, and reconciliation policies require versioning and administration.
- Some imports will require human review, delaying automatic processing.
- Large datasets may require partitioning and independently committed units, which must be carefully declared.
- Source systems with poor identifiers or incomplete metadata may produce unresolved records rather than immediate authoritative inventory.

### Principal risks and mitigations

| Risk | Mitigation |
|---|---|
| A trusted integration is treated as universally authoritative | Scope authority by source, domain, attribute, tenant, representation, and time. |
| Duplicate matching merges distinct Assets | Preserve ambiguity; require identity evidence and explicit ADR-001 operation. |
| Import silently overwrites newer or more authoritative facts | Reconcile against current state and recheck concurrency at commit. |
| Partial batch writes corrupt topology or relationships | Declare atomicity boundaries and preserve dependent units as atomic. |
| Retries duplicate records or operations | Stable idempotency identity and payload-conflict detection. |
| Unknown CRS or quality is guessed | Preserve unresolved state and require explicit spatial evidence. |
| Import jobs leak data across tenants | Trusted server-side context and authorization at every stage and output. |
| Validation rules change historical meaning | Retain mapping, profile, policy, and transformation versions used. |
| Quarantine becomes an uncontrolled secondary data store | Apply access, retention, expiry, legal-hold, and disposition policies. |

## 10. Standards and interoperability alignment

The following references inform the design. They do not automatically prescribe AVERGEO's internal schema, ETL implementation, source-authority policy, or transaction architecture.

1. **ISO 8000-110 — Data quality: Master data exchange characteristics.** Relevant to the quality and exchange characteristics of master data and the need for explicit exchange semantics. It does not define the full AVERGEO import lifecycle or authorize source data as authoritative.
2. **ISO 8000-120 — Data quality: Provenance.** Relevant to provenance information associated with master-data exchange. It does not replace ADR-006's temporal, audit, retention, or correction contract.
3. **W3C PROV-O.** Provides interoperable Entity, Activity, and Agent concepts for source packages, transformations, validation, reconciliation, and accepted outputs. It does not require the product to implement RDF/OWL internally.
4. **OGC API — Features.** Informs interoperable feature access and exchange. API conformance does not by itself provide identity matching, authority governance, safe reconciliation, or atomic domain commit.
5. **OGC GeoPackage.** Provides a portable container option for geospatial data exchange and offline workflows. It is not mandated as the product's sole import format or canonical persistence model.
6. **ISO 19111 and ISO 19162.** Inform CRS and coordinate-reference representation semantics used by spatial import. They do not prescribe the product's import workflow or source authority.
7. **ISO 19157-1.** Informs geographic-data quality description and evaluation. It does not set a universal positional-accuracy threshold.
8. **RFC 4180 (Common Format and MIME Type for Comma-Separated Values (CSV) Files).** Provides a reference for CSV syntax and interoperability. Syntactic CSV compliance does not imply schema, domain, identity, or authority validity.

Any future conformance claim must be assessed against the actual published edition, applicable scope, and implemented requirements. Referencing a standard here is not a claim of conformance.

## 11. Approval and implementation boundary

This ADR records the approved product-level ingestion and reconciliation contract. It does **not** authorize:
- application code, APIs, import adapters, ETL jobs, queues, or workflow implementation;
- database schema, ORM models, staging tables, migrations, indexes, or persistence selection;
- selection of a specific import/export library, message broker, file format, or validation engine;
- production source-authority policies, customer-specific mappings, or legal/licensing determinations;
- automated merge/split, bulk overwrite, or automatic conflict-resolution implementation;
- runtime, integration, performance, security, conformance, or acceptance testing;
- execution or closure of IM-001–IM-030.

Implementation and validation require separate scope approval, detailed design, synthetic fixtures, and recorded evidence. No implementation or runtime validation is claimed by this ADR.

## 12. Decision summary

AVERGEO Fiber adopts a **governed staged-ingestion and explicit-reconciliation model**. Incoming data is captured with source identity and provenance, mapped through versioned rules, validated against applicable domain, spatial, temporal, and security constraints, matched without guessing identity, and reconciled against authoritative state before a separately authorized commit. Source authority is scoped; ambiguous or invalid records remain isolated; atomicity and idempotency are explicit; and every accepted material effect preserves the history and provenance required by ADR-006. No import success, source timestamp, geometric similarity, or connector trust can silently override the canonical domain rules.

## 13. Approval record

- **Approved scope:** D1–D24 and the 26 cross-decision invariants, at architectural-design level.
- **Approval date:** 2026-11-29.
- **Decision owner:** Product Owner.
- **Validation status:** IM-001–IM-030 are future validation requirements; not executed.
- **Implementation authorization:** Not granted.
- **ADR closure:** Remains open pending separately authorized implementation validation and evidence review.
