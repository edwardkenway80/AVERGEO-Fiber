# AVERGEO Fiber — ADR-010: Offline Synchronization and Conflict Lifecycle

**Status:** Accepted at architectural-design level — D1–D26 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29; implementation validation deferred.  
**Priority:** P2  
**Date:** 2026-11-29  
**Decision owner:** Product Owner  
**Scope:** Offline-capable clients, local working sets, operation identity, synchronization sessions, upload/download, acknowledgements, ordering/dependencies, idempotency, concurrency, conflict classification/resolution, authorization freshness/revocation, tombstones, evidence transfer, recovery, audit, and air-gap exchange.  
**Dependencies:** ADR-005, ADR-006, ADR-008, ADR-009  
**Related ADRs:** ADR-001, ADR-002, ADR-003, ADR-004, ADR-007, ADR-011, ADR-012  
**Implementation boundary:** Product-level synchronization semantics only. No client framework, local database, transport protocol, message broker, CRDT, sync engine, cryptographic product, or deployment topology is selected.

## 1. Context

Field engineers and network operators may work with intermittent, slow, expensive, or unavailable connectivity. They may need to inspect assets, capture observations, record work, collect measurements, attach evidence, and prepare proposed changes while disconnected. Some deployments are permanently or intermittently air-gapped.

Offline capability is not equivalent to caching screens or copying a database. A disconnected client may hold stale data, stale authorization, incomplete reference data, or a prior record version. Other users or integrations may change the same facts before reconnection. Operations may arrive late, out of order, more than once, or after a user/device has been revoked. Client clocks may be inaccurate or manipulated.

The product must distinguish local working data from authoritative server state; an offline observation or proposal from an accepted domain change; an operation from a transport request or batch; operation identity from record/evidence identity; client time from server-recorded and domain-effective time; delivery acknowledgement from validation and commit; retry from a new business operation; conflict from safe automatic merge; cached permission from current authorization; deletion from a tombstone; and evidence transfer from domain-operation acceptance.

Synchronization must preserve canonical identity, topology, optical continuity, logical allocation, temporal history, spatial semantics, evidence integrity, tenant boundaries, and authorization invariants.

## 2. Architectural foundations and boundaries

1. **ADR-005:** Trusted server-side security context, tenant isolation, authorization, membership, device/service identity, delegation, privileged access, and security audit govern synchronization. Cached permission is not permanent authorization.
2. **ADR-006:** Domain history, valid/effective time, transaction/recorded time, provenance, correction, retention, and legal hold remain authoritative. Client timestamps are claims, not server transaction time.
3. **ADR-008:** Incoming operations that propose authoritative changes use governed validation, source authority, reconciliation, and explicit commit. Synchronization cannot bypass ingestion rules.
4. **ADR-009:** Evidence identity, immutable versions, staged/resumable transfer, integrity verification, access, retention, and storage lifecycle govern attachments.
5. **ADR-001–ADR-004:** Identity, topology, optical connections, circuits, allocations, and operational state remain governed domain concepts. Offline edits cannot weaken their invariants.
6. **ADR-007:** Spatial representations, CRS, coordinate operations, positional quality, and lineage retain their explicit semantics.
7. **ADR-011:** Edition/module entitlements may limit offline capabilities but cannot change core domain meaning or weaken security.
8. **ADR-012:** Local/server persistence and transport implementation remain technology decisions.

The synchronization capability owns operation identity/lifecycle, exchange contracts, acknowledgements, replay protection, dependency handling, and conflict workflow. It does not own domain truth or the legal authority of a user.

## 3. Decision drivers

- Safe field capture in disconnected and low-connectivity environments.
- Stable operation identity and retry-safe delivery.
- Explicit local, pending, received, accepted, rejected, conflicted, and committed states.
- Current server-side authorization and revalidation at synchronization.
- Deterministic dependency handling without trusting client clocks.
- Domain-specific conflict resolution and preservation of critical invariants.
- Unambiguous partial acknowledgements and atomic groups.
- Safe deletion, revocation, stale reference data, and recovery.
- Resumable evidence transfer under ADR-009.
- Reproducible temporal provenance and security audit.
- Operation across local, on-premises, air-gapped, and cloud deployments.

## 4. Options considered

### Option A — Whole-record last-write-wins replication
Simple to prototype, but client clocks and arrival order are unreliable, fields may have different authority, and concurrent edits can erase valid work. Unsafe for identity, ownership, topology, optical continuity, circuits, allocation, and accepted As-Built state. **Rejected as a general strategy.**

### Option B — Manual file export/import only
Useful for controlled air-gap transfer, but without operation identity and acknowledgement contracts it has weak retry, dependency, duplicate, and conflict semantics. **Not selected as the core model.** Package exchange may be a transport profile of the approved contract.

### Option C — Operation-based synchronization with server validation and explicit conflicts
Clients record uniquely identified operations against a known base/version. The server validates authorization, dependencies, current state, and domain rules before authoritative effects. It is auditable and supports partial outcomes. **Selected.**

### Option D — Universal CRDT-based domain replication
Some structures can merge mathematically, but CRDTs do not resolve authorization, source authority, legal approval, identity, topology, optical continuity, or allocation semantics. **Rejected as a universal architecture.** Narrow use for non-authoritative data requires a separate decision and proof.

## 5. Approved architectural decisions

### D1 — Separate local working state from authoritative state
Offline clients maintain a clearly identified local working state. Local edits, observations, drafts, and queued operations are not authoritative server state merely because they are stored locally or shown as saved. User interfaces distinguish local-only, pending, received, accepted, rejected, conflicted, and committed outcomes. Local success must not imply server acceptance.

### D2 — Synchronize operations, not blind database snapshots
The canonical synchronization unit is an explicit typed operation/command with stable identity, target, intent, base context, payload, dependencies, and provenance. Whole-record/database snapshot replication is not an approved general method for authoritative state. Versioned snapshots may refresh read models and reference data if kept distinct from commands.

### D3 — Give every logical operation a stable idempotency identity
Each logical client operation has a unique opaque Operation ID, generated once and preserved across retries, reconnection, transport changes, and batch regrouping. Idempotency is scoped by tenant/security context. Reuse of an ID with materially different content is a conflict/security signal, not a new valid operation.

### D4 — Separate operation, session, batch, record, evidence, and acknowledgement identities
Operation ID, Synchronization Session ID, Batch ID, Domain Record ID, Evidence Record/Version ID, and Acknowledgement ID are distinct. A retry may use a new session/batch while retaining original Operation IDs. Batch status never replaces per-operation outcomes.

### D5 — Govern client/device identity
Offline-capable clients operate under a registered device/client identity or explicitly approved equivalent. Device identity, user principal, tenant membership, and service identity remain separate under ADR-005. Registration, assignment, capability, credential lifecycle, revocation, and retirement are governed. Device identity alone does not authenticate a human or authorize a domain operation.

### D6 — Constrain offline authorization and revalidate at synchronization
Offline access may use a locally verifiable capability only within deployment-defined scope, expiry, and risk policy. The client cannot create or expand permissions. At synchronization, the server revalidates principal, device status, membership, current policy, resource scope, and protected action. Revoked users/devices, expired credentials, and removed memberships cannot gain authority because an operation was queued earlier.

The product distinguishes permission to view a working set, create a local draft, submit an operation, and commit an authoritative change. These permissions may differ; approval/commit may require connectivity.

### D7 — Bind operations to tenant, actor, and trusted context
Each operation carries verifiable context binding it to originating tenant, principal, device/client, and intended scope. Client fields are claims to verify, not trusted authority. Background jobs preserve initiating actor, device, purpose, and authorization chain. Missing or unverifiable context blocks protected effects.

### D8 — Declare operation intent and offline eligibility
Each operation type declares whether it is locally capturable as an observation, editable as a draft, queueable for validation, eligible for narrowly defined automatic acceptance, approval-required, online-only, or prohibited offline. No universal editability is assumed. Identity merges, critical topology changes, optical splices, ownership transfers, circuit activation, and resource allocation remain subject to their domain-specific authorization and validation.

### D9 — Capture base version and concurrency preconditions
An operation changing an existing record includes the known base revision/version or equivalent precondition and the intent/properties/relationships it proposes to change. The server compares that context with current authoritative state and intervening changes. Missing or stale base context is not silently treated as current.

### D10 — Do not trust client clocks for authoritative ordering
Client capture time, client sequence, server receipt time, server transaction/recorded time, and domain-effective time are distinct. The server assigns authoritative receipt/recorded time and preserves client-reported time with source/uncertainty where relevant. Client clocks cannot determine authoritative ordering, retention triggers, security audit order, or temporal truth alone.

### D11 — Model operation dependencies and ordering explicitly
Operations may depend on prior operations, reference data, evidence uploads, or domain records. Dependencies have explicit identifiers and outcomes. An operation with unresolved, rejected, unauthorized, or unavailable required dependencies cannot be applied. Independent operations may proceed only where policy allows.

### D12 — Define a complete operation lifecycle
The lifecycle distinguishes Draft, Queued, Transmitting, Received, Validating, Accepted, Committed, Rejected, Conflicted, Deferred, Cancelled/Withdrawn, and Superseded. Receipt, acceptance, and commit are different facts. Transport/session states are separate from operation states. Implementations may add internal states while preserving these meanings.

### D13 — Make acknowledgements durable and explicit
Server acknowledgements distinguish receipt, validation, acceptance, commit, rejection, conflict, deferral, and retryable transport failure. They identify Operation ID, session/batch, outcome, server time, relevant record references, conflict details, and permitted retry guidance. Clients persist acknowledgements. Lost acknowledgements followed by retry cannot duplicate authoritative effects.

### D14 — Support partial batch outcomes without ambiguity
A batch declares whether it is transport grouping, independent operation processing, or an atomic group. Partial success is permitted only where operation contracts and domain transaction boundaries allow it. Failure of an atomic group means none of its authoritative effects is committed. Every operation has an explicit outcome.

### D15 — Require server validation and reconciliation before commit
Every operation affecting authoritative state passes applicable ADR-008 validation, source-authority, reconciliation, and commit controls or an equivalent governed domain command path. Server re-evaluates current state, policy, references, dependencies, and invariants. Client-side validation is advisory only.

### D16 — Classify conflicts explicitly
Conflict classes include concurrency, field/value, relationship, identity, topology/continuity, allocation/capacity, source/actor authority, authorization, temporal, spatial, evidence, dependency, deletion/tombstone, and schema/policy conflicts. Severity and permitted resolution are domain-specific. Unknown or ambiguous cases remain unresolved rather than being downgraded to harmless.

### D17 — Prohibit general last-write-wins and blind overwrite
No general last-write-wins or whole-record replacement applies to authoritative domain state. Arrival order, client timestamp, device sequence, apparent precision, or newest local edit does not establish truth. Identity, ownership, topology, optical continuity, circuit, allocation, accepted As-Built, and security state require governing domain rules and cannot be silently overwritten.

### D18 — Limit automatic merge to explicit safe policies
Automatic merge is permitted only where operation type declares merge semantics; changed properties are demonstrably independent or governed by deterministic rules; no invariant, authority, temporal, security, or approval condition is weakened; and current state/policy are rechecked. Otherwise the operation is conflicted or deferred. Different JSON properties do not automatically imply safe merge.

### D19 — Make conflict resolution governed and attributable
Permitted outcomes include accept proposal, retain current state, merge under approved rule, request correction, defer, reject, create a new proposal, or escalate. Resolution records conflict and operation identities, base/current/proposed references, resolver, trusted context, reason, policy version, evidence considered, time, and resulting change. Original operations and conflict history are preserved.

### D20 — Propagate deletion through governed tombstones
Offline deletion is not immediate physical erasure. Where removal must propagate, a durable tombstone/equivalent marker records identity, scope, time, reason, and provenance. It distinguishes retirement, relationship removal, withdrawal, correction, and lawful erasure. Tombstones prevent stale clients resurrecting removed records and follow ADR-006 retention/erasure rules. Expiry accounts for maximum offline duration and recovery behavior.

### D21 — Synchronize evidence through ADR-009's independent lifecycle
Evidence metadata and binary content are related but distinct operations. Stable Evidence Record/Version identities and staged resumable integrity-verified transfer follow ADR-009. Dependent domain operations declare whether evidence may still be transferring or must be received, verified, or accepted before commit. Incomplete evidence is not represented as available/accepted; retries do not duplicate evidence or domain effects.

### D22 — Treat reference data and offline working sets as versioned snapshots
Offline working sets/reference data carry tenant/scope, snapshot/version identity, generated time, freshness/validity metadata, and permitted offline use. Stale data is identifiable. Server-side validation uses current authoritative references and may reject, defer, or request review when the offline basis is obsolete.

### D23 — Support interruption, retry, replay protection, and recovery
Sessions/batches tolerate interruption, duplicate delivery, client restart, server retry, and lost acknowledgements. The contract supports resumable exchange where useful, durable client outbox/server receipt, replay detection, bounded retry, per-operation acknowledgements, restart recovery, local queue integrity checks, and explicit terminal/non-terminal failures. Replaying a committed operation returns its known outcome without repeating its effect.

### D24 — Govern synchronization retention and expiry
Offline queues, envelopes, acknowledgements, conflicts, snapshots, tombstones, and cached evidence references have governed retention/expiry. Expiry considers unresolved work, legal hold, audit obligations, device revocation, maximum offline duration, and tombstone propagation. Unresolved user work is not silently discarded. ADR-006 and deployment policy govern retention; no universal duration is imposed.

### D25 — Provide observable synchronization health and user-visible state
Clients/admins can distinguish last successful synchronization, pending operations, transfers, rejected/conflicted/deferred operations, stale reference data, device status, and required actions subject to authorization. Progress must not claim server commit before durable acknowledgement. Errors are actionable without leaking cross-tenant data, storage locators, secrets, or protected details.

### D26 — Support controlled air-gap and package-based synchronization
Air-gapped deployments may exchange integrity-protected packages through controlled media or transfer stations. Packages contain operation envelopes, dependencies, evidence manifests/references, and acknowledgements. Import is not automatic commit. The destination verifies integrity/authenticity as configured, scope, schema/policy compatibility, replay status, dependencies, authorization, and conflicts. Packages do not carry unrestricted credentials or bypass destination policy.

## 6. Cross-decision invariants

The following 26 invariants are part of the approved architectural baseline:

1. Local working state is not server-authoritative without server acknowledgement and required commit outcome.
2. Authoritative synchronization uses explicit operation contracts, not blind database snapshots.
3. Operation identity is stable across retries and distinct from session, batch, record, evidence, and acknowledgement identities.
4. Reusing an Operation ID with materially changed content is a conflict.
5. Device, user, tenant membership, and service identities remain distinct.
6. Cached offline authorization never grants permanent or expanded server authority.
7. Every protected operation is reauthorized under current server-side context at synchronization.
8. Revoked users/devices or removed memberships cannot commit queued protected changes.
9. Offline eligibility is declared per operation type and risk.
10. Changes to existing records carry base-version/concurrency context or justified alternative.
11. Client clocks do not determine authoritative transaction order or recorded time.
12. Dependencies and operation ordering are explicit.
13. Receipt, validation, acceptance, commit, rejection, conflict, and deferral are distinct outcomes.
14. Acknowledgements are durable and retries do not duplicate effects.
15. Batch status never hides individual operation outcomes.
16. Partial commit occurs only where explicitly permitted; atomic groups remain atomic.
17. Client validation never substitutes for server validation/reconciliation.
18. No general last-write-wins or blind overwrite applies to authoritative facts.
19. Automatic merge is limited to explicitly governed safe semantics.
20. Ambiguous conflicts remain visible and unresolved.
21. Conflict resolution is authorized, attributable, reproducible, and preserves original history.
22. Tombstones prevent stale clients resurrecting removed data and follow ADR-006.
23. Evidence transfer follows ADR-009 integrity, version, access, and retention semantics.
24. Stale offline reference data is identified; current server state governs commit.
25. Retry, interruption, replay, and restart preserve operation identity and known outcomes.
26. Expiry does not silently discard unresolved work or required history.

## 7. Boundaries with related ADRs

| ADR | Responsibility boundary |
|---|---|
| ADR-001 — Asset identity and lifecycle | Canonical Asset identity, succession, ownership, and lifecycle. Synchronization cannot merge/recreate identity implicitly. |
| ADR-002 — Physical network graph | Nodes, segments, routes, installation, and topology. Offline graph edits are proposals subject to current validation. |
| ADR-003 — Cable and optical continuity | Cable construction, fibers, splices, terminations, and optical paths. Offline observations do not create accepted continuity. |
| ADR-004 — Logical circuits and allocation | Circuits, services, allocation, capacity, protection, and change impact. Synchronization cannot silently allocate or activate. |
| ADR-005 — Tenant and security | Tenant boundaries, identity, trusted context, authorization, device/service identity, and security audit. |
| ADR-006 — Temporal history and provenance | Valid/transaction time, correction, provenance, retention, and erasure. Client claims remain separate from server time. |
| ADR-007 — Spatial representation and CRS | Spatial representations, CRS, transformations, and positional quality. Offline edits preserve source and quality context. |
| ADR-008 — Import and reconciliation | Staged ingestion, authority, validation, reconciliation, idempotency, and commit. Sync reuses these controls. |
| ADR-009 — Evidence and file storage | Evidence identity, immutable versions, storage, integrity, resumable transfer, and retention. |
| ADR-011 — Optional modules and editions | Module/edition boundaries; entitlements cannot weaken core invariants. |
| ADR-012 — Persistence and migration | Implementation persistence choices; ADR-010 remains technology-neutral. |

## 8. Validation requirements — future work, not executed

The following OS-001–OS-030 requirements are a proposed validation baseline for later implementation planning. They are not runtime tests, do not imply implementation exists, and do not authorize execution.

| ID | Scenario | Required outcome |
|---|---|---|
| OS-001 | Repeat same Operation ID and equivalent payload | One logical effect; retry returns known outcome. |
| OS-002 | Reuse Operation ID with changed payload | Idempotency conflict; changed content is not silently accepted. |
| OS-003 | Lose acknowledgement after commit, then retry | No duplicate domain effect; prior outcome is returned/reconstructed. |
| OS-004 | Restart client with queued operations | Durable outbox recovers identities, payloads, dependencies, and states. |
| OS-005 | Batch contains accepted and rejected independent operations | Per-operation outcomes explicit; batch summary shows partial results. |
| OS-006 | Atomic group contains one failing operation | No member is reported committed. |
| OS-007 | Network interrupts transfer | Session resumes/restarts without duplicate effects. |
| OS-008 | Operations arrive out of local sequence | Dependencies enforced; only independent permitted operations proceed. |
| OS-009 | Operation depends on rejected operation | Dependent operation blocked/deferred with reason. |
| OS-010 | Two users edit same field from same base | Conflict detected; no blind last-write-wins. |
| OS-011 | Two users edit independent fields | Merge only under explicit safe contract and invariant checks. |
| OS-012 | Target changed after offline edit | Base-version mismatch triggers revalidation/conflict handling. |
| OS-013 | Client clock is wrong or reset | Server time remains authoritative; client time retained as sourced claim. |
| OS-014 | User revoked while device offline | Queued protected operation denied/deferred at sync. |
| OS-015 | Device disabled/revoked | No protected effect committed; security audit records attempt. |
| OS-016 | Membership/permission changes offline | Current authorization blocks operation without cross-tenant disclosure. |
| OS-017 | Operation carries altered tenant/actor context | Verification fails; no impersonation/cross-tenant effect. |
| OS-018 | Offline operation proposes duplicate Asset | ADR-001 identity reconciliation; no implicit merge/duplicate authoritative Asset. |
| OS-019 | Concurrent topology change invalidates segment connection | Conflict detected; graph invariants preserved. |
| OS-020 | Concurrent splice/termination change affects FiberEnd | Optical continuity revalidated; incompatible connections not committed. |
| OS-021 | Two teams allocate same scarce resource offline | Allocation/capacity conflict; no over-allocation. |
| OS-022 | Offline edit uses stale CRS/reference profile | Spatial revalidation; incompatible semantics not silently accepted. |
| OS-023 | Required evidence transfer incomplete | Dependent operation remains blocked/deferred. |
| OS-024 | Evidence upload retry after lost acknowledgement | Same Evidence Version/outcome resolved idempotently under ADR-009. |
| OS-025 | Stale update targets tombstoned record | No resurrection; conflict is reported. |
| OS-026 | Tombstone reaches long-disconnected client | Governed removal applied; required local audit context retained. |
| OS-027 | Operation exceeds queue/authorization expiry | Controlled recovery/rejection; no silent commit or silent loss. |
| OS-028 | Reference/schema version obsolete | Incompatibility identified; reject/defer/migrate/request review. |
| OS-029 | Server policy changes between queue and sync | Current policy re-evaluated; cached validation cannot override it. |
| OS-030 | Conflict manually resolved | Actor, reason, policy, evidence, original operations, and result recorded. |

## 9. Operational and governance consequences

### Positive consequences
- Field teams capture work without representing disconnected edits as authoritative.
- Retries and lost acknowledgements do not duplicate business effects.
- Concurrent changes are visible and resolved under domain-specific rules.
- Revocation and permission changes take effect at synchronization.
- Critical identity, topology, optical, capacity, and circuit invariants are protected.
- Evidence transfer remains resumable and integrity-checked.
- Air-gap exchange uses the same operation and reconciliation semantics.
- Users can understand what is local, pending, committed, rejected, or conflicted.

### Costs and trade-offs
- Offline clients need durable queues, operation contracts, and recovery behavior.
- Each domain must define offline eligibility, concurrency, and conflict rules.
- Server revalidation may reject work that appeared valid offline.
- Long offline periods increase stale-reference, authorization, and tombstone complexity.
- Partial acknowledgements and atomic groups require clear UX and monitoring.
- Device registration, credential rotation, revocation, and local data protection add operational duties.

### Principal risks and mitigations

| Risk | Mitigation |
|---|---|
| Stale client overwrites authoritative changes | Base-version checks and no general last-write-wins. |
| Revoked device submits queued work | Server-side user/device reauthorization. |
| Retry duplicates effects | Stable Operation IDs, idempotency ledger, durable acknowledgements. |
| Operations arrive out of order | Explicit dependencies and server validation. |
| Client clock manipulates chronology | Separate client-reported and server-recorded time. |
| Merge breaks domain invariants | Domain-specific validation and conflict resolution. |
| Stale client resurrects deleted data | Tombstones and governed expiry. |
| Evidence accepted before complete | ADR-009 transfer/integrity dependency. |
| Offline queue loses work | Durable outbox, warnings, recovery/export, and audit. |
| Air-gap package bypasses policy | Verify scope, integrity, replay, schema, authority, authorization, and reconciliation. |

## 10. Standards and interoperability alignment

These references inform the design; they do not prescribe AVERGEO's internal operation model, database, synchronization protocol, conflict policy, or offline authorization lifetime.

1. **RFC 9110 — HTTP Semantics.** Informs request semantics, conditional requests, status handling, and representation transfer; it does not define an offline synchronization lifecycle or domain conflict policy.
2. **RFC 9333 — HTTP Cache-Control Extensions for Stale Content.** Informs stale-content handling; it does not grant offline authorization or determine whether stale domain data may be edited.
3. **RFC 8949 — Concise Binary Object Representation (CBOR).** May inform compact exchange in constrained environments; it is optional and does not prescribe AVERGEO's operation envelope or transport.
4. **W3C PROV-O.** Provides provenance concepts for agents, activities, and entities; it does not define synchronization ordering, idempotency, authorization, or conflict resolution.
5. **W3C Web Authentication (WebAuthn).** May inform strong authentication where supported; it does not define offline authorization or synchronization security context.
6. **ISO/IEC 27001 and ISO/IEC 27002.** Inform information-security management and controls; referencing them is not a certification or conformance claim.
7. **OWASP Mobile Application Security guidance.** Informs secure local storage, authentication, transport, and threat modelling; it is implementation guidance, not a synchronization protocol.

Any future conformance claim must be assessed against the applicable published edition, scope, and implemented controls. References here are not claims of conformance or certification.

## 11. Approval and implementation boundary

This ADR records the approved product-level offline synchronization and conflict lifecycle. It does **not** authorize:
- application code, mobile/PWA implementation, local outbox, sync engine, background worker, or transport protocol;
- database schema, ORM models, migrations, local database technology, or event-broker selection;
- device-management infrastructure, credential/key product, or offline authorization lifetime configuration;
- CRDT adoption, automatic merge implementation, or domain-specific conflict policy beyond this baseline;
- customer-specific retention, legal policy, or security risk acceptance;
- runtime, integration, concurrency, security, performance, recovery, air-gap, or conformance testing;
- execution or closure of OS-001–OS-030.

Implementation and validation require separately approved scope, per-operation offline eligibility, domain conflict contracts, threat modelling, device lifecycle design, test fixtures, and recorded evidence. No implementation or runtime validation is claimed.

## 12. Decision summary

AVERGEO Fiber adopts **operation-based offline synchronization with stable idempotency identities, explicit dependencies, durable acknowledgements, server-side reauthorization, domain validation, and governed conflict resolution**. Local working state is distinct from authoritative state; client clocks and last-arrival order do not determine domain truth. Evidence transfer follows ADR-009, and air-gap package exchange uses the same verification and reconciliation rules. This model protects critical asset, topology, optical, circuit, allocation, temporal, spatial, and security invariants.

## 13. Approval record

- **Approved scope:** D1–D26 and the 26 cross-decision invariants, at architectural-design level.
- **Approval date:** 2026-11-29.
- **Decision owner:** Product Owner.
- **Validation status:** OS-001–OS-030 are future validation requirements; not executed.
- **Implementation authorization:** Not granted.
- **ADR closure:** Remains open pending separately authorized implementation validation and evidence review.
