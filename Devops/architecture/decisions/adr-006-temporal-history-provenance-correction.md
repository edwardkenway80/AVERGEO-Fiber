AVERGEO Fiber — ADR-006: Temporal History, Provenance, Correction and Retention
Status: Proposed — complete decision set submitted for Product Owner review; no decisions are recorded as accepted yet
Priority: P1
Date: 2026-11-29
Publication target: main (not published by this document)
Decision owner: Product Owner
Scope: Temporal semantics, historical records, provenance, correction, reconstruction, retention, archival, legal hold, and controlled erasure.
Dependencies: ADR-001, ADR-005
Related ADRs: ADR-002, ADR-003, ADR-004, ADR-007, ADR-008, ADR-009, ADR-010, ADR-012
1. Context
AVERGEO Fiber must preserve trustworthy knowledge about infrastructure assets, physical network structures, optical connectivity, logical circuits, resource allocations, operational states, and the decisions made about them.

These facts change over time. A cable may be installed, rerouted, repaired, or retired. A fiber splice may be replaced. An asset's ownership or operational responsibility may change. A circuit allocation may be revised. An imported record may later be found inaccurate. A measurement may describe a condition observed at one time but only be received by the platform later.

A system that stores only the latest value cannot reliably answer questions such as:
- What did the platform believe about this asset at a specified past time?
- What was actually effective in the field at that time, based on the evidence now available?
- When did the platform first receive or record a fact?
- Which person, organization, source system, process, or integration supplied it?
- Which source data, rules, approvals, and transformations produced a derived result?
- Was a value corrected later, and what was previously recorded?
- Which historical relationships, topology, allocations, and states were valid at a selected time?
- Which records must be retained, archived, restricted, or erased under an applicable policy?
The architecture must distinguish the time a fact is asserted to apply from the time the platform records or learns that fact. It must also distinguish a business/domain history from security audit logs, source evidence, and derived analytical results.
1.1 Existing architectural foundations
- ADR-001 establishes stable asset identity, identity succession, ownership/responsibility distinctions, lifecycle governance, and the requirement not to erase necessary identity history. It explicitly leaves temporal implementation, provenance, retention, and erasure to ADR-006.
- ADR-002 defines physical topology, routes, segments, and installation relationships. Their historical validity must be reconstructable without inferring connectivity from geometry.
- ADR-003 defines cable construction, fibers, endpoints, splices, terminations, passive paths, and tracing. Changes to physical continuity must preserve prior states and their evidence.
- ADR-004 defines logical circuits, services, resource allocations, capacity, protection, and change revalidation. Historical reconstruction must not confuse past allocations or circuit states with current ones.
- ADR-005 defines tenant boundaries, trusted actor context, authorization, security audit, and privileged access. Historical data and provenance remain subject to its access-control rules.
- ADR-008 will govern ingestion, import, validation, and reconciliation. ADR-006 defines the history and provenance that ingestion must preserve, not the import protocol itself.
1.2 Problem statement
The product needs a consistent temporal and provenance contract across modules and deployment profiles, without forcing every domain object into one storage pattern or turning every change into an immutable event stream.

The architecture must preserve the difference between:
1. a fact and the record that asserts it;
2. the time a fact was effective and the time it was recorded;
3. an original assertion and a later correction;
4. a source observation and an authoritative accepted fact;
5. a domain event and a security audit event;
6. historical truth as currently understood and what the platform knew at an earlier point;
7. a source record and a derived result;
8. retention of business history and retention of personal or sensitive information.
2. Decision drivers
1. Reconstruct domain state at a past effective time.
2. Reconstruct what the platform knew or recorded at a past system time.
3. Preserve corrections without silently rewriting prior assertions.
4. Attribute facts and changes to accountable human or machine agents.
5. Preserve source, transformation, policy, and approval lineage.
6. Support delayed, backdated, imported, and retrospectively corrected information.
7. Maintain consistency across assets, topology, fiber connectivity, circuits, allocations, and workflows.
8. Preserve tenant isolation and authorization boundaries defined by ADR-005.
9. Support local, air-gapped, customer-controlled, and Cloud deployments.
10. Avoid mandatory event-sourcing, database, or storage technology choices at the domain-decision stage.
11. Support retention schedules, legal holds, archival, privacy obligations, and controlled erasure.
12. Make historical records interpretable, exportable, and verifiable over time.
13. Avoid claiming a level of certainty or precision that the source evidence does not provide.
14. Keep implementation validation distinct from architectural approval.
3. Considered architectural options
Option A — Current-state overwrite
Store only the latest value and overwrite previous values when facts change.

Advantages: Simple current-state reads and low initial storage complexity.

Disadvantages: Cannot reliably reconstruct past state, loses correction history, weakens accountability, and makes delayed or backdated facts ambiguous.

Assessment: Rejected as the general domain-history model. A current-state projection may exist for efficient access, but it cannot be the only retained representation where history is required.
Option B — Universal event sourcing
Represent every domain change as an immutable event and derive all current state exclusively by replaying the event stream.

Advantages: Strong event chronology and replay-oriented reconstruction when correctly designed.

Disadvantages: Imposes substantial complexity on all modules, does not by itself solve valid-time semantics, source authority, correction, event ordering, privacy erasure, or external evidence retention. It is not required by the referenced standards.

Assessment: Not selected as a mandatory product-wide architecture. Event-oriented records may be appropriate for selected domains or workflows when justified by ADR-012 and implementation design.
Option C — Governed temporal records with explicit provenance and controlled projections
Preserve relevant assertions, state transitions, and domain records with explicit temporal semantics, provenance, correction links, and policy-governed retention. Permit current-state projections and implementation-specific storage strategies, provided they preserve the required historical behavior.

Advantages: Supports both operational current-state access and historical reconstruction, allows different domain patterns, and avoids premature technology commitments.

Disadvantages: Requires clear temporal semantics, correction governance, retention policy, and disciplined consistency controls.

Assessment: Recommended. This ADR adopts Option C.
4. Architectural decisions
D1 — Separate business facts, records, events, and projections
Decision: The architecture shall distinguish domain facts/assertions, records that capture them, domain events describing business occurrences or transitions, and derived/current-state projections.

Approved design rules proposed for review:
1. A domain fact/assertion is a claim about an entity, relationship, state, measurement, responsibility, or other domain subject.
2. A record is the retained information and metadata that documents an assertion, transaction, observation, decision, or activity.
3. A domain event describes a meaningful business occurrence or accepted state transition. Not every field edit must be modelled as a domain event.
4. A projection is a derived representation optimized for reading, reporting, search, or computation. It is not automatically the authoritative historical record.
5. The architecture may use relational history, temporal tables, append-only records, event streams, snapshots, or combinations where appropriate.
6. The product must not require universal event sourcing.
7. A projection may be rebuilt only from retained authoritative inputs and documented transformation logic; if those inputs are unavailable, the projection must disclose that limitation.
8. A projection must not silently become authoritative merely because it is faster or easier to query.
Consequence: Operational performance can be optimized without sacrificing the ability to explain and reconstruct governed history.
D2 — Distinguish temporal dimensions
Decision: Temporal information shall distinguish, where applicable, at least the following concepts:
- Valid time / effective time: when the assertion is claimed to apply in the real or business domain.
- Transaction time / recorded time: when the platform accepted or recorded the assertion.
- Event time / occurrence time: when the described business occurrence is said to have happened.
- Observation time: when a measurement, inspection, or observation was actually made.
- Receipt time: when the platform or receiving system obtained the information, where this differs from its recording time.
- Processing time: when an automated activity processed or transformed the information, where relevant.
Rules:
1. These timestamps are not interchangeable.
2. A record may have only the temporal dimensions relevant to its meaning; the model must not invent precision or dates that are not known.
3. A source-provided timestamp and a platform-generated timestamp must remain distinguishable.
4. Unknown, approximate, estimated, or disputed time values must be represented as such rather than silently converted into exact values.
5. A date-only fact must not be silently converted into a precise instant.
6. The domain must identify which temporal dimension governs each lifecycle, relationship, measurement, and business assertion.
Consequence: Delayed reporting and retrospective corrections can be represented without rewriting when the platform actually learned a fact.
D3 — Support bitemporal semantics where historical questions require them
Decision: The domain model shall support bitemporal semantics for facts and relationships whose effective history and recorded history must both be reconstructed.

Rules:
1. Bitemporal semantics distinguish the interval during which a fact is valid in the domain from the interval during which the platform regarded that assertion as recorded/current knowledge.
2. The product shall apply bitemporal history to information classes for which retrospective correction, backdating, auditability, or historical reconstruction is materially required.
3. Not every technical field, cache, ephemeral session, or transient calculation must be bitemporal.
4. A temporal interval must define its boundary convention consistently. The recommended logical convention is a half-open interval [start, end) to avoid overlapping boundary instants; implementation must document its representation.
5. Open-ended intervals must be represented explicitly, not by an arbitrary far-future timestamp.
6. A correction to a previously recorded assertion must close or supersede its prior recorded-time applicability and create a new assertion, while preserving the prior record.
7. Valid-time overlap or gaps must be governed by the semantics of the specific domain relationship; there is no universal rule that all historical intervals must be non-overlapping.
Consequence: The product can answer both “what was effective then?” and “what did the platform believe then?” without requiring bitemporal columns on every object.
D4 — Use explicit temporal policy by information class
Decision: Each governed information class shall declare its temporal requirements.

The policy for an information class shall identify, where applicable:
1. Whether history is required.
2. Which temporal dimensions apply.
3. Whether the record is authoritative, provisional, observed, imported, derived, or informational.
4. Whether corrections are append-only, versioned, or handled through a domain-specific lifecycle.
5. Whether historical relationships must be reconstructable.
6. Applicable retention and archival classification.
7. Whether legal hold, restricted access, or privacy erasure may apply.
8. Required provenance and evidence.
9. Required precision and timezone semantics.
10. The authority permitted to accept, correct, supersede, or retire the record.
A class-specific policy may be stricter than the common minimum, but it must not weaken core identity, tenant isolation, integrity, or attribution invariants.

Consequence: Temporal rigor is proportionate to the business meaning and risk of each information class.
D5 — Preserve prior assertions when correcting authoritative information
Decision: A correction shall be represented as a governed new assertion or correction record linked to the prior assertion, rather than an untraceable destructive overwrite.

Rules:
1. A correction must identify the record/assertion being corrected, the correction reason, the responsible actor or process, and the applicable temporal context.
2. The correction must distinguish whether it changes:
   - the claimed real-world effective period;
   - the platform's recorded understanding;
   - descriptive metadata;
   - source attribution;
   - or a derived projection.
3. The prior assertion remains historically resolvable unless a lawful retention/erasure action requires otherwise.
4. The corrected assertion becomes authoritative only after the applicable domain authority and workflow requirements are satisfied.
5. A correction does not imply that the original actor acted improperly; it may reflect new evidence, delayed reporting, source correction, or an earlier mistake.
6. The system must preserve the difference between correction, supersession, withdrawal, cancellation, reversal, and a new subsequent event.
7. A correction must not silently rewrite dependent historical facts, approvals, measurements, or records.
8. A correction that changes a domain invariant must trigger the applicable impact analysis or revalidation defined by ADR-002, ADR-003, or ADR-004.
9. Where the prior assertion cannot be safely retained in full, the system must preserve the maximum lawful correction metadata and integrity evidence permitted by applicable policy.
Consequence: The product can explain what changed, why it changed, who authorized it, and what the prior record said.
D6 — Preserve source provenance and distinguish authority from origin
Decision: Every material assertion shall preserve its origin and its authority status separately.

Rules:
1. Provenance may identify a human agent, organization, source system, integration, device, survey, measurement instrument, automated process, or derived dataset.
2. Origin does not automatically establish authority.
3. A source system may be authoritative for one information class and merely contributory for another.
4. The record shall preserve the source identifier and source namespace where available, consistent with ADR-001 and ADR-008.
5. The record shall preserve acquisition/receipt context and the source-provided time where available.
6. The platform shall distinguish source-reported, platform-validated, authorized, accepted, disputed, rejected, and superseded assertions where relevant.
7. Conflicting sources must remain distinguishable until resolved through the applicable authority and reconciliation policy.
8. The platform must not silently upgrade a source record to authoritative status merely because it was imported successfully.
9. Provenance completeness and confidence must not be represented as certainty about the underlying real-world fact.
Consequence: AVERGEO can explain both where information came from and why it is or is not treated as authoritative.
D7 — Adopt a provenance model compatible with entity, activity, and agent concepts
Decision: Provenance shall be representable using concepts compatible with the W3C PROV model: Entity, Activity, and Agent, including generation, usage, derivation, attribution, association, and delegation relationships where applicable.

Rules:
1. A provenance Entity may be a source dataset, document, measurement, domain record, or derived result.
2. A provenance Activity may be a survey, import, validation, correction, calculation, approval, transformation, or export.
3. A provenance Agent may be a person, organization, software service, device, or other accountable actor.
4. Provenance relationships shall record which inputs were used, which outputs were generated, and which agents or responsible organizations were associated with the activity, to the level required by policy.
5. Delegation and acting-on-behalf-of relationships must remain explicit where relevant and consistent with ADR-005.
6. Provenance may be partial where the source does not provide complete information; missing provenance must be disclosed, not fabricated.
7. W3C PROV-O is an interoperability vocabulary and conceptual reference, not a mandate to use RDF, OWL, or a graph database internally.
Consequence: Provenance can be exchanged or mapped to external systems without forcing the product's entire domain model into one ontology.
D8 — Separate domain history, security audit, and operational logs
Decision: The architecture shall maintain distinct purposes and governance for:
1. Domain history: business facts, accepted changes, state transitions, corrections, and relationships.
2. Security audit: authentication, authorization decisions, privileged operations, access attempts, and security-relevant actor context, governed by ADR-005.
3. Operational/diagnostic logs: runtime diagnostics, errors, performance, and service-health information.
4. Evidence records: documents, images, measurements, approvals, and other supporting material, with storage abstraction governed by ADR-009.
Rules:
- These record classes may be correlated by stable references and trace identifiers, but they are not interchangeable.
- A diagnostic log is not proof that a domain change was accepted.
- A domain history record does not replace security audit evidence.
- Security audit records must not be weakened by ordinary domain correction workflows.
- Operational logs may have shorter retention than domain or security records, subject to applicable legal and security requirements.
- Access, integrity, retention, and disclosure policies must be appropriate to each class.
Consequence: The platform avoids both missing accountability and uncontrolled accumulation of unrelated logs.
D9 — Govern event ordering, timestamp quality, and clock uncertainty
Decision: Temporal ordering shall use explicit timestamp quality and causality semantics rather than assuming that timestamps alone establish a globally reliable order.

Rules:
1. Platform-generated timestamps shall use a consistent, documented time standard and be normalized for comparison.
2. Source timestamps shall retain their source timezone/offset and original representation where required for interpretation and evidence.
3. UTC is the recommended common comparison basis for instants; the source's original offset or timezone context must not be discarded where it carries meaning.
4. The product shall preserve precision as supplied or reliably observed; it must not imply millisecond or nanosecond accuracy when only minute/day precision is known.
5. If ordering matters, use explicit sequence, causal reference, version, or transaction ordering in addition to timestamps.
6. Clock skew, offline device time, delayed synchronization, and uncertain device clocks must be represented or assessed where material.
7. A later timestamp does not automatically mean a fact is newer, more authoritative, or causally subsequent.
8. Conflicting or impossible temporal orderings must be surfaced for resolution rather than silently normalized.
Consequence: The product remains reliable across disconnected field work, external systems, and deployments with imperfect clocks.
D10 — Version governed definitions and decision context
Decision: Historical records shall retain references to the versions of governed definitions and policies that materially affected their creation or interpretation.

Examples include:
- lifecycle and transition policies;
- authorization/approval policy identifiers where relevant to the domain decision;
- validation rules and data specifications;
- network construction or compatibility specifications;
- capacity and allocation rules;
- calculation methods and transformation definitions;
- import mappings and reconciliation rules;
- classification vocabularies and configurable profiles.
Rules:
1. A record must identify the applicable version or provide an equivalent reproducible reference when the version materially affects its meaning.
2. Updating a policy or configuration must not retroactively alter the meaning of an earlier decision without an explicit, recorded re-evaluation.
3. A new policy version does not automatically invalidate historical decisions.
4. Where re-evaluation is required, its result is a new attributable record linked to the earlier decision.
5. Version references must remain resolvable for the retention period of the records that depend on them.
Consequence: Historical decisions remain interpretable even after the product's rules and customer configuration evolve.
D11 — Apply temporal semantics to relationships, not only entities
Decision: Relationships whose real-world or business validity changes over time shall have explicit temporal history.

Examples include:
- asset ownership, operation, maintenance, custody, and responsibility (ADR-001);
- organization and tenant-scoped responsibility associations (ADR-005);
- cable traversal and installation on network segments (ADR-002);
- fiber splices, terminations, patch connections, and passive paths (ADR-003);
- circuit-to-physical mapping, resource allocations, protection assignments, and service associations (ADR-004).
Rules:
1. Ending a relationship does not erase the fact that it existed.
2. A relationship's validity interval must not be inferred from the current status of either endpoint unless the domain rule explicitly defines that behavior.
3. Historical reconstruction must evaluate the relationship and the relevant endpoint identities at the requested time.
4. Relationship changes must preserve their reason, authority, and provenance where material.
5. A relationship's historical existence does not imply that it remains currently active.
6. Temporal relationship semantics must not create connectivity or ownership implications beyond those explicitly defined by the relevant ADR.
Consequence: The system can reconstruct historical networks and responsibilities without confusing present relationships with past ones.
D12 — Define historical reconstruction as an explicit query contract
Decision: The product shall support governed historical reconstruction for information classes designated as historically reconstructable.

A reconstruction request shall make clear, where relevant:
1. The subject, resource, or scope being reconstructed.
2. The requested effective/valid time.
3. Whether the user requests the platform's knowledge as recorded at a past transaction time.
4. Tenant and organizational context, subject to ADR-005.
5. Whether the result includes accepted facts only or also provisional, disputed, rejected, and superseded assertions.
6. The applicable version of definitions or policies.
7. Data gaps, uncertain timestamps, missing evidence, and unresolved conflicts.
8. Whether the result is an exact reconstruction, a qualified reconstruction, or an incomplete reconstruction.
Rules:
- “As effective at time T” and “as recorded/known at time T” are different queries.
- The system must not present a reconstruction as complete if required historical inputs have been deleted, were never captured, or cannot be resolved.
- Reconstructed results must retain references to the underlying records and policy versions.
- A current-state snapshot is not sufficient evidence of historical state unless its temporal scope and derivation are documented.
- Historical reconstruction must not bypass current authorization or legal restrictions; historical access is governed by ADR-005 and applicable policy.
Consequence: Historical views become explainable, reproducible to a stated level, and safe to interpret.
D13 — Preserve derivation lineage for calculated and analytical outputs
Decision: Material derived results shall retain sufficient lineage to identify their source inputs, processing activity, method/version, execution context, and output.

Examples include capacity calculations, network trace results, quality scores, impact assessments, reports, analytics, and model-assisted outputs where they affect operational decisions.

Rules:
1. The system shall distinguish measured, source-reported, manually asserted, calculated, estimated, and model-generated values.
2. A derived value shall not be presented as a directly observed fact.
3. Where material, the record shall retain input references, transformation or algorithm version, relevant parameters, execution time, and responsible service/agent.
4. Reproducibility requirements shall be proportionate to the business and safety impact of the result.
5. If source inputs or methods are no longer available, the result must disclose that exact reproduction is not guaranteed.
6. A change to source data or method must not silently rewrite a previously issued report or decision record.
7. Recalculation creates a new result linked to the previous result and its inputs.
8. Model outputs must retain model/version and relevant human review/approval context where used for authoritative decisions.
Consequence: Derived information can be trusted to a declared level without confusing a calculation with ground truth.
D14 — Preserve evidence references without coupling history to file storage
Decision: Historical and provenance records shall reference supporting evidence through stable governed identifiers and metadata, while the storage mechanism remains abstracted under ADR-009.

Rules:
1. Evidence references shall preserve the relationship between a record and the supporting file, measurement, document, or external evidence item.
2. Evidence metadata should identify source, capture/receipt context, content type, creation time where known, integrity information where supported, and access classification.
3. A file path or temporary URL must not be the sole long-term identity of evidence.
4. Moving or migrating evidence storage must not break historical references.
5. Evidence replacement must create a new version or record and preserve the prior reference where retention permits.
6. A missing or inaccessible evidence object must be disclosed; the platform must not imply that the evidence was reviewed.
7. Evidence retention and deletion follow the applicable retention and legal-hold policies.
Consequence: History remains portable across local, air-gapped, on-premises, and cloud storage implementations.
D15 — Govern retention by record class and purpose
Decision: Retention shall be governed by documented schedules for distinct record classes, not by one universal product-wide retention period.

A retention schedule shall identify, as applicable:
- record class and purpose;
- responsible tenant/organization and accountable role;
- applicable jurisdiction and contractual/regulatory basis;
- retention trigger and period;
- event that starts or ends the period;
- archival or disposition action;
- legal-hold interaction;
- privacy/sensitivity classification;
- dependencies and linked evidence;
- review authority and policy version.
Rules:
1. The product shall provide policy mechanisms and metadata to support retention governance; it shall not invent universal statutory periods.
2. Retention schedules may differ by jurisdiction, customer, record class, contract, and legal obligation.
3. A shorter operational-log retention period must not accidentally delete domain history or evidence still subject to retention.
4. A record must not be deleted solely because it is no longer current.
5. Retention policy changes must be versioned and attributable.
6. Disposition must be authorized, traceable, and demonstrably applied to the intended scope.
7. Backups, replicas, search indexes, exports, and derived copies must be considered in disposition design; deleting only the primary record is not sufficient if retained copies remain subject to the same obligation.
8. The product must document any technical limits on immediate deletion from immutable backups or offline media and provide an appropriate lifecycle for expiry or cryptographic inaccessibility where legally acceptable.
Consequence: The product can support different customers and jurisdictions without embedding one country's retention law as a global default.
D16 — Support legal hold and controlled suspension of disposition
Decision: Records subject to a valid legal, regulatory, investigation, or contractual hold shall be protected from ordinary disposition for the scope and duration of that hold.

Rules:
1. A legal hold must identify its authority, scope, issuing/approving role, effective time, review conditions, and release authority.
2. A hold may apply to specific records, subjects, tenants, projects, time ranges, or record classes.
3. A hold must suspend conflicting ordinary retention/deletion actions only for its authorized scope.
4. Holds must be reviewed and released through attributable actions.
5. The platform must not infer that every record is legally held merely because a related record is held.
6. Access to held records remains governed by authorization and applicable confidentiality restrictions.
7. Hold metadata itself is protected and retained according to its own policy.
Consequence: Ordinary lifecycle automation cannot destroy records that must be preserved for a defined legal or governance purpose.
D17 — Separate correction, erasure, anonymization, and destruction
Decision: The architecture shall treat correction, withdrawal, anonymization, pseudonymization, restriction, archival, and destruction as distinct operations.

Rules:
1. A request to correct inaccurate data is not automatically a request to erase its history.
2. A request to erase personal or sensitive data must be assessed against applicable law, contractual obligations, legal holds, and legitimate retention requirements by the responsible authority.
3. The product must not promise absolute immutability where lawful erasure or restriction may be required.
4. Where full erasure is required and permitted, it shall be executed through a governed, attributable disposition process that addresses primary records and relevant replicas, indexes, exports, backups, and derived copies.
5. Where some business history must lawfully remain but direct identifiers must be removed or restricted, the product may support controlled anonymization or pseudonymization, provided re-identification risk and linkability are assessed.
6. A tombstone or minimal disposition record may be retained only where lawful and necessary to preserve integrity, explain disposition, or prevent accidental reintroduction; it must not retain the erased content or become a backdoor to reconstruct it.
7. If erasure conflicts with legal hold or mandatory retention, the platform must record the restriction and outcome without claiming that erasure has occurred.
8. The applicable jurisdiction and legal interpretation remain outside the product's authority; customer/legal governance determines the lawful action.
Consequence: Historical integrity is balanced with privacy and lawful disposition rather than treated as an absolute prohibition on erasure.
D18 — Protect historical integrity and detect unauthorized alteration
Decision: Historical records and their provenance metadata shall be protected against unauthorized alteration, deletion, substitution, and loss, with integrity controls proportionate to their importance.

Rules:
1. Authorized annotations, corrections, additions, and dispositions must be explicit and attributable.
2. Historical records must not be silently rewritten through ordinary update operations.
3. Integrity mechanisms may include access controls, immutable or append-only storage, versioned records, checksums, cryptographic hashes, signed manifests, trusted timestamps, or independent archival controls, as selected during implementation.
4. A hash alone does not prove who created a record, when it was created, whether its source was truthful, or whether the hashed content was authoritative.
5. Integrity evidence must cover relevant metadata and relationships, not only file bytes.
6. Integrity verification failures must be surfaced as integrity incidents or data-quality exceptions; they must not be silently repaired by replacing evidence.
7. The implementation must consider privileged administrators and platform operators in its threat model.
8. No single technology or cryptographic mechanism is mandated by this ADR.
Consequence: The product defines an integrity outcome without prematurely selecting a storage or cryptographic design.
D19 — Enforce tenant-scoped temporal access and accountable historical disclosure
Decision: Historical records, provenance, and evidence remain subject to the tenant and authorization boundaries in ADR-005.

Rules:
1. A historical query must be authorized for the requested tenant, resource, time range, and information classification.
2. Historical access does not grant broader rights than access to the corresponding protected information under policy.
3. Cross-tenant provenance references must not expose another tenant's protected data.
4. Shared or externally sourced evidence must follow explicit sharing and authorization rules.
5. Exporting historical records or provenance must be an authorized action and must preserve relevant classification and disclosure metadata.
6. Privileged support access and emergency access follow ADR-005; historical access is not an exception.
7. Security audit of access and privileged disclosure remains governed by ADR-005, not replaced by domain history.
Consequence: Historical completeness does not become a route around tenant isolation or least privilege.
D20 — Preserve temporal integrity across transactions, concurrency, and failure
Decision: A logically atomic domain change shall preserve consistent temporal history, provenance, and current-state projections.

Rules:
1. A change that updates an authoritative fact and its required history must not leave one committed without the other.
2. A rejected or failed operation must not leave a misleading accepted history record.
3. A retry must not create duplicate accepted domain events or corrections when the operation is intended to be idempotent.
4. Concurrent changes must be detected and resolved according to explicit domain concurrency rules; last-write-wins is not a universal conflict policy.
5. Causal references and version checks must be used where needed to prevent stale updates from silently overwriting newer authoritative knowledge.
6. Derived projections may be updated asynchronously only if their freshness and consistency status are explicit and the authoritative history remains recoverable.
7. Failure recovery must preserve the relationship between domain records, provenance, evidence references, and security audit.
8. Detailed persistence, transaction, idempotency, and migration mechanisms are implementation decisions for ADR-012 and relevant integration/offline ADRs.
Consequence: History remains trustworthy under retries, concurrent work, and partial system failures.
5. Cross-decision invariants
The following invariants are proposed as the minimum common temporal and provenance contract:
1. A current-state value must not be the only retained representation where governed history is required.
2. Valid/effective time and recorded/transaction time must not be conflated.
3. Event, observation, receipt, and processing times must remain distinct where their meanings differ.
4. Unknown or approximate time must not be presented as exact.
5. Historical assertions must not be silently overwritten.
6. Every material correction must be attributable and linked to the prior assertion.
7. A correction must not erase the evidence that the earlier assertion existed, except where lawful disposition requires removal.
8. Source origin and authority status are separate.
9. Successful ingestion does not make source data authoritative.
10. Provenance must not be fabricated when source metadata is absent.
11. Domain history, security audit, operational logs, and evidence records remain distinct.
12. Material derived results must disclose their derivation class and retain sufficient lineage.
13. Historical relationships must be evaluated at the requested time; current relationships cannot be substituted.
14. Historical reconstruction must disclose uncertainty, gaps, and unresolved conflicts.
15. Policy/configuration versions that materially affect historical interpretation must remain resolvable.
16. Retention is governed by record class and applicable policy, not a universal product default.
17. Legal hold suspends ordinary disposition only within its authorized scope.
18. Correction, anonymization, restriction, and erasure are distinct operations.
19. Integrity controls do not by themselves prove the truth or authority of source content.
20. Historical access and disclosure remain subject to ADR-005.
21. A logically atomic accepted change must preserve its required history and provenance.
22. A projection or cache is not authoritative merely because it represents the latest state.
23. Historical facts do not imply current operational state, physical connectivity, ownership, allocation, or service activation.
24. ADR-006 defines temporal behavior and governance; it does not authorize schema, code, migration, or runtime implementation.
6. Boundaries with related ADRs
ADR	Responsibility boundary
ADR-001 — Asset identity and lifecycle	Defines identity, identity succession, ownership/responsibility, and lifecycle semantics. ADR-006 defines how their history and temporal provenance are retained and reconstructed.
ADR-002 — Physical network graph	Defines nodes, segments, routes, and physical installation semantics. ADR-006 preserves their time-dependent relationships; it does not redefine connectivity.
ADR-003 — Fiber construction and continuity	Defines fibers, endpoints, splices, terminations, passive paths, and tracing. ADR-006 preserves prior connection states and corrections; it does not redefine optical continuity.
ADR-004 — Logical circuits and allocation	Defines circuits, services, allocations, capacity, protection, and revalidation. ADR-006 preserves their temporal history and decision context.
ADR-005 — Tenant and security	Defines tenant isolation, authorization, security context, privileged access, and security audit. ADR-006 applies those controls to history and provenance; it does not replace security audit.
ADR-007 — Spatial representation and CRS	Defines geometry, CRS, spatial authority, and positional quality. ADR-006 preserves temporal versions and provenance of spatial representations; it does not define spatial semantics.
ADR-008 — Import and reconciliation	Defines ingestion, validation, matching, conflict handling, and reconciliation. ADR-006 defines the provenance and historical preservation obligations of those processes.
ADR-009 — Evidence and file storage	Defines evidence storage abstraction and file lifecycle. ADR-006 defines historical linkage, provenance, retention, and disposition requirements for evidence.
ADR-010 — Offline synchronization	Defines synchronization, conflict resolution, and disconnected operation. ADR-006 supplies temporal and provenance semantics for delayed/offline records.
ADR-012 — Persistence and migration	Selects storage, database, transaction, temporal-query, and migration mechanisms. ADR-006 defines required behavior but mandates no technology.


7. Standards and reference alignment
The following references inform the design. They do not automatically prescribe AVERGEO's internal entities, schema, database, retention periods, or workflows.
7.1 ISO 15489-1:2016 — Records management
Relevance: Establishes concepts and principles for records, records metadata, records systems, responsibilities, controls, and processes across formats and technological environments. Its concepts of authenticity, reliability, integrity, usability, and cumulative provenance metadata support the record-management decisions in this ADR.

Boundary: It does not prescribe AVERGEO's bitemporal model, event-sourcing architecture, database schema, or universal retention periods. ISO's catalogue shows the 2016 edition as published and under revision in 2026; this ADR references the published edition and does not claim that a draft revision is a published standard.

Reference: https://committee.iso.org/standard/62542.html
7.2 W3C PROV-O — The PROV Ontology
Relevance: Provides an interoperable vocabulary for representing provenance using Entity, Activity, and Agent, including generation, usage, derivation, attribution, association, and delegation.

Boundary: PROV-O is a provenance ontology and interoperability model. It does not require RDF/OWL internally and does not define AVERGEO's business authorization, source-authority, or retention policies.

Reference: https://www.w3.org/TR/prov-o/
7.3 ISO 8000-120:2016 — Data quality: Provenance
Relevance: Provides a reference for representing and exchanging provenance information for master data, complementing the master-data exchange concepts in ISO 8000-110.

Boundary: It is not a complete temporal database model, a universal audit-log specification, or a complete domain provenance architecture. Any conformance claim requires a separate assessment of the standard's actual requirements and applicable scope.

Reference: https://www.iso.org/standard/62393.html
7.4 ISO 8601-1:2019 — Date and time representations
Relevance: Provides standardized representations for dates and times and supports consistent exchange of temporal values.

Boundary: A timestamp format does not by itself establish clock accuracy, causal ordering, event authority, time-zone interpretation, or bitemporal semantics. The product must preserve source precision and context.

Reference: https://www.iso.org/standard/70907.html (including Amendment 1:2022: https://www.iso.org/standard/81801.html)
7.5 ISO 55000:2024, ISO 55001:2024 and ISO 55013:2024
Relevance: The ISO 55000 family provides asset-management vocabulary, requirements, and guidance for managing data assets in support of asset-management objectives. It supports the need for reliable asset information and governed lifecycle evidence.

Boundary: These standards do not define AVERGEO's internal temporal schema, provenance graph, event model, or universal software retention policy.

References:
- https://www.iso.org/standard/83053.html
- https://www.iso.org/standard/83054.html
- https://www.iso.org/standard/82455.html
7.6 NIST SP 800-92 — Guide to Computer Security Log Management
Relevance: Provides guidance for planning and managing computer-security logs. It is relevant background for the operational discipline around security-log collection, retention, and management.

Boundary: It is not a domain-history or bitemporal data standard. ADR-005 remains the authority for AVERGEO security audit semantics. NIST has published work on a revision; this ADR does not claim that a draft revision is a final standard.

Reference: https://csrc.nist.gov/pubs/sp/800/92/final
8. Proposed validation requirements
The following scenarios are proposed validation requirements, not approved acceptance tests and not executed tests. They require later refinement into domain tests and implementation evidence after explicit implementation authorization.
ID	Validation requirement	Expected architectural outcome
TH-001	Record a fact with distinct effective and recorded times	Both temporal meanings remain distinguishable.
TH-002	Correct a backdated asset ownership assertion	Prior assertion remains historically resolvable; corrected effective period and correction time are recorded.
TH-003	Query what was effective at time T	Result uses valid-time semantics and relevant historical relationships.
TH-004	Query what the platform knew at transaction time T	Result excludes assertions not yet recorded at T.
TH-005	Record a date-only or approximate timestamp	No false precision is introduced.
TH-006	Receive a delayed external observation	Observation, receipt, and processing times remain distinguishable.
TH-007	Correct a source record after import	Source provenance and prior platform assertion remain traceable.
TH-008	Import two conflicting sources	Origin and authority remain distinct; no silent authoritative overwrite occurs.
TH-009	Attribute a derived capacity or quality result	Inputs, method/version, activity, and responsible agent are traceable to the required level.
TH-010	Change a governed policy version	Earlier decisions retain their original policy reference.
TH-011	End a cable-segment installation relationship	Historical traversal remains reconstructable without implying current installation.
TH-012	Reconstruct fiber continuity before a splice replacement	Prior splice/termination relationships are shown for the selected effective time.
TH-013	Reconstruct a circuit allocation at a past time	Historical allocation and capacity state are not confused with current state.
TH-014	Rebuild a current-state projection	Projection is derived from retained authoritative history and identifies its source/version.
TH-015	Simulate a failed domain change	No partial accepted history/provenance is left behind.
TH-016	Retry an idempotent correction or event	Duplicate accepted records are not created.
TH-017	Apply a legal hold to a scoped record set	Ordinary disposition is suspended only for the authorized scope.
TH-018	Apply a retention disposition after expiry	Only eligible records and copies are disposed of under the applicable policy.
TH-019	Process a lawful erasure request	The result reflects legal review, scope, copies, holds, and permitted minimal disposition evidence; no false success is reported.
TH-020	Attempt unauthorized historical access across tenants	ADR-005 tenant isolation and authorization deny the access.
TH-021	Detect altered historical evidence or metadata	Integrity failure is surfaced and not silently overwritten.
TH-022	Reconstruct a period with missing evidence or uncertain time	Result explicitly reports gaps and uncertainty rather than claiming completeness.
TH-023	Export a historical record and provenance	Export preserves stable references, temporal meaning, and applicable classification metadata.
TH-024	Process offline records with skewed device clocks	Timestamp quality and causal/version context are considered; timestamp order alone is not trusted.


9. Security, privacy, and governance implications
1. Historical data may contain personal, commercially sensitive, security-sensitive, or infrastructure-sensitive information. Historical completeness does not imply unrestricted access.
2. Tenant isolation, membership, authorization, privileged access, and security audit remain governed by ADR-005.
3. Provenance can itself reveal sensitive information about people, organizations, devices, systems, locations, and operational processes. It must receive an appropriate classification.
4. Corrections and dispositions must be attributable, but attribution metadata must be minimized and retained according to applicable policy.
5. Retention schedules and legal holds must be defined by the responsible customer/tenant and applicable legal authority; AVERGEO must not invent jurisdictional obligations.
6. Cryptographic hashes and immutable storage can support integrity verification but cannot prove that the original assertion was truthful or that the actor had authority.
7. Historical exports must preserve the security classification and access restrictions applicable to the exported material.
8. Erasure and anonymization must be designed across the full data lifecycle, including replicas, backups, search indexes, exports, and derived data.
10. Consequences and trade-offs
Positive consequences
- Supports reconstruction of historical infrastructure and operational states.
- Separates what was effective from what the platform knew at a given time.
- Preserves correction history and accountable provenance.
- Supports delayed and offline information without falsifying chronology.
- Enables reproducible or qualified derivation of reports and analytical results.
- Supports differentiated retention, archival, legal hold, and lawful erasure.
- Avoids mandating one event model, database, or storage technology.
- Aligns with records-management and provenance concepts while retaining a product-specific domain model.
Costs and trade-offs
- More metadata and historical records increase storage and indexing requirements.
- Historical queries and reconstruction are more complex than current-state reads.
- Domain teams must classify information and define temporal policies.
- Corrections, revalidation, and retention workflows require explicit governance.
- Backups, exports, offline replicas, and derived data complicate disposition.
- Exact historical reconstruction may be impossible where prior data was never captured or has lawfully been erased; the product must disclose such limitations.
11. Non-goals and explicit implementation boundaries
This ADR does not:
1. Select a database, temporal-table feature, event broker, event store, graph database, or file-storage technology.
2. Mandate universal event sourcing or append-only storage for every field.
3. Define physical database tables, ORM entities, API endpoints, schemas, or migrations.
4. Set universal retention periods or provide legal advice for any jurisdiction.
5. Define a complete records-management product or legal case-management workflow.
6. Replace ADR-005 security audit, access control, or privileged-access rules.
7. Replace ADR-008 import and reconciliation protocols.
8. Define geometry versioning or CRS semantics owned by ADR-007.
9. Authorize implementation, schema changes, migrations, code generation, or runtime tests.
10. Claim that any validation requirement in Section 8 has been implemented or executed.
12. Decision and approval record
Current status: Proposed — complete decision set submitted for Product Owner review.

The proposed decision set consists of D1–D20 and the 24 cross-decision invariants in Section 5.

Approval must explicitly identify the accepted decision set. If the Product Owner accepts all decisions, the status may be changed to:
Accepted at architectural-design level — D1–D20 approved; implementation validation deferred.

Acceptance shall not imply:
- implementation authorization;
- database/schema or migration approval;
- runtime or integration test execution;
- validation of TH-001–TH-024;
- legal approval of any retention or erasure schedule.
If any decision is revised, rejected, or deferred, the approval record must identify it explicitly and the document status must reflect the remaining scope. The roadmap and DevOps index must be updated only after the approval decision is recorded.
13. References
1. ISO 15489-1:2016 — Information and documentation — Records management — Part 1: Concepts and principles. https://committee.iso.org/standard/62542.html
2. W3C PROV-O — The PROV Ontology. https://www.w3.org/TR/prov-o/
3. ISO 8000-120:2016 — Data quality — Part 120: Master data — Exchange of characteristic data — Provenance. https://www.iso.org/standard/62393.html
4. ISO 8601-1:2019 — Date and time — Representations for information interchange — Part 1: Basic rules. https://www.iso.org/standard/70907.html (including Amendment 1:2022: https://www.iso.org/standard/81801.html)
5. ISO 55000:2024 — Asset management — Vocabulary, overview and principles. https://www.iso.org/standard/83053.html
6. ISO 55001:2024 — Asset management — Asset management system — Requirements. https://www.iso.org/standard/83054.html
7. ISO 55013:2024 — Asset management — Guidance on the management of data assets. https://www.iso.org/standard/82455.html
8. NIST SP 800-92 — Guide to Computer Security Log Management. https://csrc.nist.gov/pubs/sp/800/92/final
End of ADR-006
