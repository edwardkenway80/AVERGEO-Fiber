# AVERGEO Fiber — Domain Validation Scenario Catalogue

**Status:** Product Owner-approved P0 catalogue scope under G1-P0-APPROVAL-001: DM-001–029 and DM-040–048 (38 scenarios total). P1 DM-030–036 and P2 DM-037–039 remain proposed. ID-001–018 and SEC-001–022 are approved P0 coverage obligations, not executable scenarios until decomposed. No scenarios executed.  
**Purpose:** Validate canonical domain rules and future ADR choices before schema or application implementation.  
**Implementation status:** Scenarios are specified, not executed.

## 1. Test design principles

- Scenarios validate domain behavior, not a particular database, API, UI, or deployment technology.
- Each scenario must define initial state, action, expected outcome, and evidence.
- A rejected operation must leave authoritative state unchanged unless the scenario explicitly specifies a safe partial outcome.
- Tests must distinguish validation failure, authorization failure, conflict, and unavailable/unknown data.
- Use synthetic identifiers and data. Do not use customer or jurisdiction-specific source records as global fixtures.
- Every accepted ADR must link to the scenarios that prove its decision.

## 2. Asset identity and lifecycle — ADR-001 decision coverage

The following ID scenarios are Product Owner-approved P0 design-validation coverage requirements under G1-P0-APPROVAL-001. They are requirement statements, not complete executable test cases; they remain unexecuted and require scenario-level setup/action/evidence decomposition before test use.

| ID | Scenario | Expected result |
|---|---|---|
| ID-001 | Change an external identifier | Internal Asset identity is unchanged. |
| ID-002 | Same value under different source systems | Both valid namespaces are supported. |
| ID-003 | Same value under different owning organizations | No false duplicate solely from the value. |
| ID-004 | Ambiguous import match | Review required; no automatic merge. |
| ID-005 | Confirmed duplicate merge | One survivor; predecessor identity/history preserved. |
| ID-006 | Physical aggregation of distinct assets | New identity and explicit predecessor lineage. |
| ID-007 | Split an incorrectly aggregated identity | Successor identities and predecessor lineage preserved. |
| ID-008 | Physical replacement | New identity; predecessor remains historically resolvable. |
| ID-009 | Ownership transfer | Identity unchanged; ownership history preserved. |
| ID-010 | Ownership change without operator change | Operator relationship remains unchanged. |
| ID-011 | Cross-tenant ownership transfer | No implicit access or tenant transfer. |
| ID-012 | Invalid lifecycle transition | Rejected without partial authoritative change. |
| ID-013 | Retire an asset with historical relationships | History remains queryable subject to policy. |
| ID-014 | Re-import the same source record | No silent duplicate creation. |
| ID-015 | Reused external identifier over time | Temporal ambiguity is explicitly resolved. |
| ID-016 | Geometry changes | Identity does not change solely due to geometry. |
| ID-017 | Cable construction hierarchy | Tubes/ribbons/fibers do not cause accidental Asset merge/split. |
| ID-018 | Reference to a superseded identity | Original reference remains resolvable and traceable. |

### Existing DM-001 — Stable identity despite external identifier change
**Setup:** One asset has a stable product identity and a customer-visible alias.  
**Action:** Change the alias and import a record referencing the former alias.  
**Expected:** The asset identity remains unchanged; alias history and matching provenance are retained; no duplicate asset is created silently.  
**Evidence:** Identity, alias history, import match result, audit event.

### DM-002 — Duplicate candidate during import
**Setup:** Two source records plausibly refer to one existing asset but lack a definitive matching key.  
**Action:** Run import preview.  
**Expected:** The system reports an ambiguous match requiring resolution; it does not merge or create authoritative duplicates automatically.  
**Evidence:** Candidate list, validation finding, unresolved import status.

### DM-003 — Controlled asset merge
**Setup:** Two duplicate asset identities have dependent network and historical records.  
**Action:** An authorized reviewer approves a merge.  
**Expected:** A canonical surviving identity is selected; references are reconciled; old identity remains traceable as superseded; historical facts are not silently rewritten.  
**Evidence:** Merge record, relationship migration report, before/after history.

### DM-004 — Invalid lifecycle transition
**Setup:** An asset is in the Proposed lifecycle phase under a versioned lifecycle policy that requires one or more intermediate phases before End of Life.  
**Action:** Attempt to transition the lifecycle phase directly from Proposed to End of Life.  
**Expected:** The transition is rejected with a policy-specific reason; the lifecycle phase and its history remain unchanged. Operational state, construction maturity, condition, data quality and approval status remain separate and unchanged.  
**Evidence:** Rejection result, applicable lifecycle-policy version, unchanged lifecycle history, and audit event.

### DM-005 — Retirement preserves history
**Setup:** A retired asset has historical cable, circuit, work, and evidence relationships.  
**Action:** Retire the asset.  
**Expected:** It is excluded from current availability but remains queryable for historical reconstruction and permitted reporting.  
**Evidence:** Current-state query and historical-state query.

## 3. Physical graph and spatial separation

### DM-006 — Segment requires valid endpoints
**Setup:** Create a candidate physical segment with one missing or unknown endpoint.  
**Action:** Validate/commit the segment.  
**Expected:** Commit is rejected; no traversable edge is created.  
**Evidence:** Validation finding and unchanged graph.

### DM-007 — Geometric crossing is not connectivity
**Setup:** Two route geometries cross at a map location but have no shared graph node or explicit connection.  
**Action:** Run topology trace between their endpoints.  
**Expected:** No connection is inferred from geometry intersection. Spatial intersection may be reported separately.  
**Evidence:** Map intersection result versus graph traversal result.

### DM-008 — Explicit node connects segments
**Setup:** Two segments share a valid explicit node with compatible connection rules.  
**Action:** Run path trace.  
**Expected:** The graph traversal recognizes the connection; result includes ordered segments and nodes.  
**Evidence:** Trace path and topology validation.

### DM-009 — Branching network
**Setup:** One node connects three physical segments.  
**Action:** Trace paths between each valid endpoint pair.  
**Expected:** Branching is represented without duplicating or corrupting the shared node; traversal respects direction and constraints.  
**Evidence:** Three traces and graph integrity report.

### DM-010 — Cable-to-segment association mismatch
**Setup:** A cable installation association references a segment that does not exist or is incompatible.  
**Action:** Commit the association.  
**Expected:** Association is rejected or retained as a non-authoritative import exception; no false installed-network claim is made.  
**Evidence:** Validation result and asset relationship state.

### DM-011 — Route geometry changes without topology change
**Setup:** A surveyed geometry is corrected while graph endpoints and connections remain the same.  
**Action:** Save a new geometry representation.  
**Expected:** Spatial representation history changes; graph connectivity remains unchanged.  
**Evidence:** Geometry versions and identical graph trace.

## 4. Cable structure, splice and continuity

### DM-012 — Construction-dependent cable hierarchy
**Setup:** Create two cable specifications: one with tubes and fibers, another with directly enumerated fibers.  
**Action:** Validate their constituent resources.  
**Expected:** Both valid constructions are represented without forcing a tube level where none exists.  
**Evidence:** Construction profile and resource tree.

### DM-013 — Valid splice continuity
**Setup:** Two compatible fiber endpoints are located at a supported closure and explicitly spliced.  
**Action:** Trace optical continuity.  
**Expected:** Trace crosses the splice and returns the ordered endpoint/resource sequence.  
**Evidence:** Connectivity trace and splice compatibility validation.

### DM-014 — Disconnected splice blocks continuity
**Setup:** Two fiber ends are geographically co-located but no splice relationship exists.  
**Action:** Trace continuity.  
**Expected:** Trace stops at the unconnected endpoint; co-location does not create a splice.  
**Evidence:** Trace diagnostic and absence of connection relationship.

### DM-015 — Incompatible endpoint connection
**Setup:** Attempt to connect endpoint types that the approved compatibility rules do not permit.  
**Action:** Commit the connection.  
**Expected:** Rejected with a typed compatibility finding; no partial connection is persisted.  
**Evidence:** Validation result and unchanged connectivity.

### DM-016 — Historical splice replacement
**Setup:** An existing splice is replaced during maintenance.  
**Action:** Record the new splice and effective time.  
**Expected:** Current trace follows the new connection; historical trace before the effective time follows the previous connection.  
**Evidence:** Two time-scoped traces and change provenance.

### DM-040 — FiberEnd cannot be spliced and terminated simultaneously
**Setup:** One FiberEnd has an active Splice; an operator attempts to create an active FiberTermination on the same end without closing the splice.  
**Action:** Submit the termination change, then repeat after explicitly closing/superseding the splice with provenance.  
**Expected:** The first change is rejected; the second is accepted only when the prior relationship is no longer active. Historical state remains reconstructable.  
**Evidence:** Occupancy validation, relationship lifecycle, and time-scoped trace.

### DM-041 — ODF passive port is not an active equipment port
**Setup:** A FiberEnd has a FiberTermination and ConnectorInterface; that interface is mated to an ODF PassivePanelPort. Separate examples reference an active OLT EquipmentPort and a splitter PassiveComponentPort.  
**Action:** Validate endpoint ownership, endpoint type, termination state, and connector mating compatibility for each relationship.  
**Expected:** FiberTermination records connectorized preparation of the FiberEnd; MatedConnection records the physical mating to the ODF port. ODF/patch-panel ports resolve as PassivePanelPort, active device interfaces as EquipmentPort, and splitter interfaces as PassiveComponentPort. Invalid cross-type combinations are rejected.  
**Evidence:** Typed endpoint references, distinct termination/mating relationship identities, and compatibility findings.

### DM-042 — Patch Connection does not duplicate continuity
**Setup:** A Patch Cord with identified ends is mated between two compatible panel/equipment interfaces; the two MatedConnections and the cord's internal fiber continuity are recorded.  
**Action:** Create the PatchConnection grouping record and trace end-to-end continuity.  
**Expected:** The trace traverses the two MatedConnections and the Patch Cord's internal fiber resource exactly once; PatchConnection adds no duplicate graph edge.  
**Evidence:** Trace path, relationship identities, and duplicate-edge check.

### DM-043 — Connector mating requires compatible interfaces
**Setup:** Two connector interfaces have compatible specifications in one case and incompatible connector families/polish or optical characteristics in another.  
**Action:** Attempt direct mating and mating through an identified adapter/coupler.  
**Expected:** Only combinations allowed by the applicable versioned compatibility profile are accepted; adapter use is explicit and does not bypass compatibility.  
**Evidence:** Compatibility evaluation and persisted MatedConnection/adapter references.

### DM-044 — Cross-connection is a grouping, not a second physical edge
**Setup:** A cross-connect is realized by explicit terminations, connector interfaces, mated connections, and an identified patch cord.  
**Action:** Record the Cross-Connection and compare the continuity graph before and after adding the grouping record.  
**Expected:** The grouping adds traceability/context but does not add a duplicate physical connection or alter the physical path.  
**Evidence:** Stable continuity result and distinct grouping/physical relationship identities.

### DM-045 — Passive splitter continuity follows its specified internal paths
**Setup:** A versioned passive splitter specification defines its input/output ports and supported optical transfer paths. Compatible fibers are connected to the relevant ports.  
**Action:** Trace from the input-side fiber toward the output-side fibers.  
**Expected:** The trace follows only the Internal Optical Paths defined by the applicable component specification/version; it does not invent Splice records or assume unsupported port-to-port paths.  
**Evidence:** Component identity, specification version, port sequence, and trace result.

### DM-046 — Optical measurement does not create connectivity
**Setup:** Two FiberEnds have an OTDR/OLTS or continuity test record but no valid Splice, MatedConnection between connectorized interfaces, or passive internal path joining them. One or both ends may have FiberTermination records, but no mating relationship connects them.  
**Action:** Record the measurement and run a continuity trace.  
**Expected:** The measurement remains evidence associated with its tested scope; it does not create or imply a physical connection. FiberTermination alone does not connect the ends, and the trace remains disconnected.  
**Evidence:** Measurement record, endpoint-preparation records if present, trace diagnostic, and unchanged connection graph.

### DM-047 — Ribbon mass-splicing remains pairwise
**Setup:** Two compatible ribbon groups contain multiple individually identified FiberEnds, and a field operation is performed to splice corresponding fibers.  
**Action:** Record one SpliceOperation containing the individual pairwise Splice records.  
**Expected:** Each Splice joins exactly two FiberEnds; the operation groups the work but is not itself an n-ary connectivity edge. Missing or incompatible fiber pairs are reported individually.  
**Evidence:** SpliceOperation identity, pairwise splice list, per-pair validation, and trace results.

### DM-048 — Fiber identity is independent of identification attributes

**Approval status:** Product Owner-approved P0 scenario under G1-P0-APPROVAL-001; not executed.
**Setup:** Create one Fiber with two individually identified FiberEnds and assign a versioned identification scheme containing colour, number, ribbon membership/position, sequence, and physical position attributes.  
**Action:** Correct or change one or more identification attributes under governed history, then resolve the Fiber and both FiberEnds before and after the change.  
**Expected:** The Fiber retains the same stable identity and exactly two identifiable ends; attribute changes update/version identification metadata without creating a replacement Fiber or changing either FiberEnd identity. A/B labels remain orientation labels, not geographic direction.  
**Evidence:** Stable Fiber and FiberEnd identities, before/after identification metadata, version/history record, and identity-resolution result.

## 5. Logical circuits, allocation and capacity

### DM-017 — Logical circuit requires explicit endpoints
**Setup:** Create a logical service request with incomplete endpoint information.  
**Action:** Attempt approval/activation.  
**Expected:** It remains incomplete; no physical resources are allocated.  
**Evidence:** Validation status and no allocation records.

### DM-018 — End-to-end path validation
**Setup:** A circuit path includes multiple cable segments and explicit valid splices.  
**Action:** Validate the proposed resource mapping.  
**Expected:** The system proves continuity across every segment and connection before approval.  
**Evidence:** Ordered path, endpoint compatibility results, mapping version.

### DM-019 — No-path capacity request
**Setup:** Requested endpoints are disconnected in the physical graph.  
**Action:** Calculate available capacity.  
**Expected:** Result is No Path / Not Computable, never a positive available-core count.  
**Evidence:** Calculation result, empty-path diagnostic, no allocation.

### DM-020 — Reserve policy reduces allocatable capacity
**Setup:** A resource pool has available, reserved, allocated, and defective resources under a versioned reserve policy.  
**Action:** Calculate allocatable capacity.  
**Expected:** Reserved, allocated, defective, and retired resources are excluded according to the approved policy; policy version is recorded.  
**Evidence:** Resource breakdown and reproducible calculation metadata.

### DM-021 — Conflicting exclusive allocation
**Setup:** One exclusive fiber resource is available.  
**Action:** Two concurrent requests attempt to allocate it.  
**Expected:** At most one allocation succeeds; the other receives a conflict and cannot overwrite the winner.  
**Evidence:** Concurrent test result and authoritative allocation state.

### DM-022 — Historical capacity reconstruction
**Setup:** A resource was available, then allocated, then retired at known effective times.  
**Action:** Query capacity at each historical point.  
**Expected:** Each result reflects the state valid at that time and identifies its policy/data version.  
**Evidence:** Time-scoped capacity outputs.

### DM-023 — Unknown data is not available capacity
**Setup:** A path contains a cable with missing constituent-resource data or unresolved topology.  
**Action:** Calculate capacity.  
**Expected:** Result is Unknown / Incomplete Data, not Available.  
**Evidence:** Diagnostics and exclusion reason.

## 6. Tenant, authorization and audit

### DM-024 — Cross-tenant read denied
**Setup:** Two synthetic tenants each own assets with overlapping customer-visible identifiers.  
**Action:** An authenticated user in tenant A requests tenant B's asset.  
**Expected:** Access is denied without revealing protected record details.  
**Evidence:** API/service result and security audit record.

### DM-025 — Cross-tenant write and relationship denied
**Setup:** Tenant A user attempts to link an owned circuit to a tenant B resource.  
**Action:** Submit relationship change.  
**Expected:** Operation is rejected; neither tenant's authoritative state changes.  
**Evidence:** Authorization result and unchanged relationships.

### DM-026 — Tenant scope in export and background jobs
**Setup:** Tenant-scoped export and asynchronous processing are queued.  
**Action:** Run under a service identity and attempt an out-of-scope record reference.  
**Expected:** Tenant context is validated and preserved; no cross-tenant records or files are exported.  
**Evidence:** Job context, output manifest, security test.

### DM-027 — Organization scope within Enterprise
**Setup:** One Enterprise installation contains two organizational units with distinct policy scopes.  
**Action:** A user in one unit accesses a restricted asset in the other.  
**Expected:** Access follows the approved organization policy, independently of Cloud tenant behavior.  
**Evidence:** Policy evaluation and audit event.

### DM-028 — Trusted audit actor
**Setup:** User, service account, and background job perform domain actions.  
**Action:** Record changes and inspect audit attribution.  
**Expected:** Each action identifies the authenticated initiating actor or explicitly declared service principal and correlation context; database function ownership is not mistaken for the actor.  
**Evidence:** Audit records and actor-resolution trace.

### DM-029 — Edition entitlement enforced server-side
**Setup:** An optional capability is not entitled in the installation.  
**Action:** Invoke its protected API directly, bypassing the UI.  
**Expected:** Server rejects the operation; hiding the UI alone is not considered enforcement.  
**Evidence:** API response and entitlement decision record.

## 7. Spatial and data governance

### DM-030 — Multi-CRS import
**Setup:** Two source datasets use different declared CRSs.  
**Action:** Preview and transform both into a configured target representation.  
**Expected:** Source and target CRS, transformation operation, and provenance are retained; invalid or unknown CRS is not silently guessed.  
**Evidence:** Import report and transformation metadata.

### DM-031 — Invalid geometry does not become authoritative
**Setup:** An incoming feature contains invalid geometry under the applicable validation profile.  
**Action:** Commit import.  
**Expected:** Feature is rejected or quarantined according to policy; no invalid authoritative geometry is published.  
**Evidence:** Validation finding and commit report.

### DM-032 — Geometry purpose and authority
**Setup:** One asset has surveyed, design, and as-built geometry representations.  
**Action:** Request display and authoritative geometry for an operational workflow.  
**Expected:** The configured purpose/authority policy selects the correct representation; the system does not overwrite one representation with another.  
**Evidence:** Representation metadata and selected result.

### DM-033 — Idempotent import retry
**Setup:** An import batch has a stable source identity and operation key.  
**Action:** Retry the same batch after a simulated interruption.  
**Expected:** Previously committed records are not duplicated; retry outcome is explicit and auditable.  
**Evidence:** Import job history and record counts.

### DM-034 — Partial batch failure
**Setup:** A batch contains valid, invalid, and conflicting records.  
**Action:** Execute under the approved transaction policy.  
**Expected:** The result matches the documented atomicity/partial-commit rule; rejected records are reported and no unreported partial writes occur.  
**Evidence:** Per-record outcome and reconciliation summary.

## 8. Temporal history, evidence and offline readiness

### DM-035 — Valid time differs from record time
**Setup:** A correction is entered today but is effective from an earlier date.  
**Action:** Save the correction.  
**Expected:** Valid time and transaction time are separately retained where the entity's temporal policy requires them; historical queries behave consistently.  
**Evidence:** Time-scoped queries and provenance.

### DM-036 — Evidence access and integrity
**Setup:** An approval references a file with a recorded content hash and access policy.  
**Action:** Retrieve the file as an authorized and unauthorized user, then simulate content corruption.  
**Expected:** Authorized retrieval succeeds; unauthorized retrieval is denied; integrity mismatch is detected.  
**Evidence:** Access logs, hash verification, audit event.

### DM-037 — Offline duplicate operation retry
**Setup:** A field device creates an operation with a stable client-generated identifier and loses connectivity after upload.  
**Action:** Device retries the same operation.  
**Expected:** Server recognizes the duplicate operation and does not apply it twice.  
**Evidence:** Sync acknowledgement and single domain effect.

### DM-038 — Concurrent offline topology conflict
**Setup:** Two field users edit the same topology from the same prior version while disconnected.  
**Action:** Synchronize both changes.  
**Expected:** Conflict is detected and classified; no silent last-write-wins topology overwrite occurs; resolution is attributable.  
**Evidence:** Conflict record, resolution history, final graph validation.

### DM-039 — Revoked device synchronization
**Setup:** A device is revoked after receiving an offline work package.  
**Action:** Device attempts to synchronize later.  
**Expected:** Server rejects or quarantines the submission according to approved security policy; revoked credentials cannot mutate authoritative data.  
**Evidence:** Rejection record and security audit.

## 9. Execution matrix

| Scenario range | Domain area | ADRs primarily validated | Priority |
|---|---|---|---|
| ID-001–018 | Identity, identifier namespace, merge/split, ownership and lifecycle coverage requirements | ADR-001, ADR-005, ADR-006, ADR-008 | P0 — coverage obligation approved; scenario decomposition pending |
| DM-001–005 | Existing core identity and lifecycle smoke scenarios | ADR-001, ADR-006 | P0 — approved; Not Run |
| DM-006–011 | Physical graph and spatial separation | ADR-002, ADR-007 | P0 — approved; Not Run |
| DM-012–016, DM-040–047 | Cable structure, endpoint typing, termination, patching, passive paths, tests and continuity | ADR-003 | P0 — approved; Not Run (reaffirmed) |
| DM-048 | Fiber identity and identification-attribute stability | ADR-003 | P0 — approved; Not Run |
| DM-017–023 | Logical mapping and capacity | ADR-004 | P0 — approved; Not Run |
| DM-024–029 | Cross-domain tenant, organization, audit, and entitlement smoke scenarios | ADR-005, ADR-011 | P0 — approved; Not Run |
| SEC-001–022 | Detailed tenant membership, scope, protected actions, delegation, machine identity, context propagation, privileged access, and security audit coverage obligations | ADR-005 | P0 — coverage obligation approved; individual scenario decomposition pending |
| DM-030–034 | Spatial data and imports | ADR-007, ADR-008 | P1 — proposed; approval pending |
| DM-035–036 | History and evidence | ADR-006, ADR-009 | P1 — proposed; approval pending |
| DM-037–039 | Offline synchronization | ADR-010 | P2 — proposed; approval pending |

## 10. Exit criteria before implementation

The core domain design is ready to move toward logical data modelling only when:
- Every P0 ADR has an explicit decision status and recorded consequences; unresolved P0 decisions are approved or explicitly deferred with scope and rationale. ADR-001–ADR-005 have accepted architectural decisions to their recorded scopes. Their validation scenarios remain proposed and unexecuted except for the explicitly approved ADR-003 subset. Scenario approval and implementation validation remain separate outstanding gates.
- All P0 scenarios have testable acceptance criteria and synthetic fixtures.
- No-path, broken continuity, conflicting allocation, and cross-tenant access fail safely.
- The authoritative source of allocation and connectivity is unambiguous.
- Actor attribution and history semantics are defined.
- P1 import and spatial governance decisions have owners and a delivery sequence.
- Any scenario not included in the first release is explicitly deferred with a reason.

**Current status:** ADR-001–ADR-012 have architectural decisions accepted to the scopes recorded in their respective decision records. This does not approve every scenario in this catalogue. The Product Owner's G1-P0-APPROVAL-001 record approves DM-001–029 and DM-040–048 (38 catalogue scenarios total), reaffirming the original ADR-003 approval. ID-001–018 and SEC-001–022 are approved as P0 coverage obligations only and require decomposition before executable use. P1 DM-030–036, P2 DM-037–039, and remaining ADR-specific TH/SP/IM/EV/OS/ENT/PM requirement families retain their proposed/future status unless separately approved. No scenarios have been executed. P0 implementation readiness remains unproven because validation planning, authorization, and evidence are separate outstanding gates; it is no longer blocked by pending approval of ADR-005 design decisions. No database schema, migrations, or application code are specified or authorized by this document.
