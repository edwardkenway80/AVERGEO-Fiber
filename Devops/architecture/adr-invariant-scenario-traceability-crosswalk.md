# AVERGEO Fiber — ADR Invariant-to-Scenario Traceability Crosswalk

**Status:** G0 accepted; G1 P0 scenario specification v1.0.0 accepted and G1 passed for documentation/domain-acceptance scope on 2026-12-06. All 78 scenario records remain Not Run.  
**Baseline:** G0 baseline from PR #3, reconciled and extended on PR #4; current specification is G1-P0-SPEC-001 v1.0.0.  
**Scope:** ADR-001–ADR-012; canonical domain model; DM and ADR-specific validation requirement families; DAT source chapters.  
**Method:** Static mapping of approved architectural decision groups and recorded scenario specifications. This is not test evidence and does not approve any scenario.

## 1. Purpose and interpretation

This crosswalk makes the traceability path explicit:

`ADR decision / invariant family → canonical domain concept → validation scenario(s) → fixture/evidence requirement → approval/execution status`.

The mapping distinguishes:
- **Direct:** the scenario's expected outcome explicitly exercises the decision boundary.
- **Partial:** the scenario touches the decision but does not cover all its conditions or failure modes.
- **Indirect:** the scenario supplies related cross-domain evidence, but is not a dedicated test of the decision.
- **Gap:** no sufficiently direct scenario is currently specified.
- **Future requirement:** an ADR-specific ID family exists, but its scenario details/approval are not equivalent to an executable approved test.

A scenario reference is not evidence of execution. Priority is not approval. No test status is inferred from a scenario's presence in a document.

## 2. Approval and execution boundary

| Scenario set | Current status | Permitted interpretation |
|---|---|---|
| DM-001–DM-029 and DM-040–DM-048 | Product Owner-approved P0 scope under G1-P0-APPROVAL-001 | Scenario specification approved; all Not Run |
| ID-001–ID-018 | P0 coverage obligation decomposed as IDV-001–IDV-018 in G1-P0-SPEC-001 | Scenario-level acceptance specification approved; all Not Run |
| SEC-001–SEC-022 | P0 coverage obligation decomposed as SECV-001–SECV-022 in G1-P0-SPEC-001 | Scenario-level acceptance specification approved; all Not Run |
| DM-030–DM-036 | P1 proposed | Not approved; Not Run |
| DM-037–DM-039 | P2 proposed | Not approved; Not Run |
| TH/SP/IM/EV/OS/ENT/PM requirement families | Future validation requirements in owning ADRs | Retain their existing proposed/future status; not executed |

The approved DM range contains 38 distinct scenarios. The IDV and SECV records decompose previously approved coverage obligations and do not change the DM catalogue scope. Approval is specification-only: it does not instantiate fixtures, authorize implementation, or authorize test execution.

See [G1 P0 Scenario Specification](g1-p0-scenario-specification.md), [G1 P0 Scenario Scope Approval](g1-p0-scenario-scope-approval.md), and [Synthetic Fixture & Evidence Contracts](synthetic-fixture-evidence-contracts.md).

## 3. ADR decision-group to canonical-domain and scenario mapping

### ADR-001 — Asset identity, external identifiers, ownership and lifecycle

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| D1–D4: asset identity, immutable internal identity, external namespaces, aliases and evidence-based matching | §4.2; §5 Identity and ownership | IDV-001–004; ID-001–004; DM-001–002 | Partial | Add explicit positive/negative namespace, alias collision, ambiguity and source-authority cases; fixtures for reused identifiers over time |
| D5–D7: duplicate resolution, merge/split, typed identity succession and lineage | §4.2; §5 Identity and ownership | ID-005–008, ID-018; DM-003 | Partial | Cover multi-asset dependencies, merge/split rollback or correction, lineage cycles, and relationship-type separation |
| D8–D10: ownership roles, lifecycle/state separation and governed transitions | §4.1–4.2; §6 Identity and ownership | ID-009–013; DM-004 | Partial | Add role-by-role ownership transfer, operational-state independence, invalid transition matrix and authorization cases |
| D11–D12: import/reconciliation identity protection, retirement and preservation | §4.2, §4.9–4.10; §6 Data governance / security | ID-014–018; DM-005, DM-033 (indirect) | Partial | Add explicit retirement vs deletion, legal hold, source authority, repeated imports and historical relationship reconstruction |

### ADR-002 — Physical graph, routes and network segments

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Explicit Network Node and Network Segment identities; segment endpoint integrity; configurable connection rules | §4.3; §5 Physical network | DM-006, DM-008–009 | Partial | Add node/segment type compatibility, direction, degree/role profiles, parallel edges and cycles |
| Geometry, coordinate coincidence and route alignment do not create topology | §4.3, §4.8; §6 Physical network / spatial governance | DM-007, DM-011 | Direct for geometry-vs-topology boundary | Add overlapping geometry, duplicate coordinates, 2D/3D crossings and representation-version variants |
| Cable-to-segment installation/traversal association is distinct from topology and containment | §4.3–4.4; §6 Physical network | DM-010 | Partial | Add sequence/orientation, repeated traversal, multiple cables per segment, and containment-vs-traversal cases |
| Network Path, Route Group, alternatives, branching and loops | §4.3; §5 Physical network | DM-009 (branching only) | Partial / Gap | Add ordered-path continuity, no implicit internal branch, route-group non-connectivity, alternative-state and loop cases |
| Design / Construction / accepted As-Built representation lifecycle and acceptance authority | §4.3; §4.10; §6 | No direct DM scenario | Gap | Define versioned representation, deviation, evidence, approval authority, rejection and current-baseline scenarios |
| Slack loops, cable length, shared pathways, physical capacity and CableSegmentInstallation lifecycle | §4.4; §6 Physical network | DM-010 (partial) | Partial / Gap | Add route length vs installed length, slack reserve, shared duct occupancy, bend/fill constraints, installation state and evidence |

### ADR-003 — Cable construction, Fiber identity, endpoints and physical optical continuity

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Flexible construction specification vs actual cable structure; tubes/ribbons/bundles/fibers | §4.4 | DM-012 | Direct for construction hierarchy | Add specification version change, invalid structure, direct-fiber and alternative construction profiles |
| Stable Fiber identity, two FiberEnds and identification attributes separate from identity | §4.5.1 | ID-017 (construction boundary); DM-048 | Gap for approved coverage; DM-048 is proposed only | Obtain separate approval for DM-048 or specify an approved replacement scenario |
| Typed ConnectionPoint / FiberEnd / EquipmentPort / PassivePanelPort / PassiveComponentPort | §4.5.1; §4.5.3 | DM-015, DM-041, DM-043 | Direct for typed compatibility boundaries | Add all allowed/forbidden endpoint pairings and versioned compatibility matrix |
| Pairwise Splice, grouped SpliceOperation, temporal replacement and occupancy | §4.5.2 | DM-013–016, DM-040, DM-047 | Direct for approved cases | Add duplicate splice, more-than-two-end rejection, operation partial failure and concurrent occupancy |
| Passive internal optical paths distinct from splices and active equipment | §4.5.3 | DM-045 | Direct for specified splitter paths | Add WDM/coupler variants, unsupported port path, specification revision and active-device boundary |
| Termination, connector mating, adapters, patch cords, PatchConnection and CrossConnection grouping | §4.5.2; §4.5.5 | DM-041–044 | Direct for approved cases | Add connector contamination/condition and patch-cord end identity/partial removal lifecycle |
| Measurement evidence does not create connectivity; trace traverses explicit relations only | §4.5.4–4.5.5; §4.10 | DM-014, DM-046 | Direct for approved cases | Add OTDR event interpretation vs authoritative continuity and measurement-scope mismatch |

### ADR-004 — Logical circuits, resource allocation and capacity

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Circuit/Service separation, explicit endpoints and ordered Logical Path / physical mapping | §4.6; §5 Logical network | DM-017–018 | Partial | Add circuit/service identity and lifecycle independence, path loops/branches, stale mapping and alternative-path cases |
| Resource Allocation, reservation, exclusivity, sharing, protection allocations and concurrency | §4.7; §6 Logical mapping and capacity | DM-019, DM-021 | Partial | Add reservation vs allocation, time overlap, shared resource policy, release/reallocation and atomic concurrent races |
| Capacity dimensions, policy, units, exclusions, temporal evaluation and unknown data | §4.7; §6 Logical mapping and capacity | DM-019–023 | Direct for basic no-path/reserve/conflict/history/unknown cases | Add incompatible units, double-counting, shared protection capacity and reproducibility |
| Protection groups, working/protection paths, SRLG diversity and observed switching | §4.6–4.7 | No direct DM scenario | Gap | Define disjoint/unknown, shared-risk, protection allocation, failure and restoration-event scenarios |
| Circuit/Service lifecycle, activation readiness and approvals | §4.6; §6 Logical network | DM-017–018 (partial) | Partial | Add full state-transition matrix, approval separation, suspension/cancellation/termination and readiness-vs-state |
| Change impact, revalidation, monitoring, external integration, reporting and data governance | §4.6–4.7; §4.9–4.10 | DM-018, DM-022 (partial) | Gap / Partial | Add affected-dependency scope, stale validation, telemetry provenance, integration idempotency, audit reconstruction and failure recovery |

### ADR-005 — Tenant, organization, authorization and security audit context

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Tenant boundary, deployment isolation profile, organization hierarchy and membership separation | §4.1; §6 Security and audit; §8 | DM-024–027 | Partial | Add cross-channel tests for API, export, file, job, search, graph traversal, spatial query and disconnected operation |
| Trusted security context, hybrid RBAC/ABAC, resource scope, inheritance and protected actions | §4.1; §6 Security and audit | DM-024–027; SECV-001–022; SEC-001–022 | Partial | Specify each SEC case with principal, tenant, membership, policy version, resource scope and expected deny/allow |
| Delegation, separation of duties, service identities and context propagation | §4.1; §4.9–4.10 | DM-026 (partial); SECV-001–022; SEC-001–022 | Gap / Partial | Add delegated-admin, machine identity, token/context substitution, asynchronous job and integration confused-deputy scenarios |
| Security audit, privileged access, emergency access and immutable security invariants | §4.10; §6 Security and audit | DM-028; SECV-001–022; SEC-001–022 | Partial | Add audit tampering, break-glass expiry/review, privileged policy changes and cross-tenant non-disclosure |

### ADR-006 — Temporal history, provenance, correction and retention

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Fact/record/event/projection separation; valid time, recorded time, bitemporal semantics and clock quality | §4.9–4.10; §6 Data governance / security | DM-016, DM-022, DM-035 | Partial | Add late-arriving events, clock uncertainty, retroactive correction, relationship temporal validity and reconstruction consistency |
| Source provenance, authority, derivation lineage and versioned decision context | §4.9–4.10 | ID-004, ID-014–015; DM-033 (partial) | Partial | Add multi-source authority conflicts, derivation chain, actor/agent/activity attribution and provenance loss prevention |
| Correction, retention, legal hold, erasure/anonymization and historical integrity | §4.10; §6 Security and audit | DM-005, DM-016, DM-035 | Partial | Add legal hold, controlled disposition, correction-vs-erasure, tamper detection and tenant-scoped disclosure |
| Temporal integrity under transactions, concurrency and failure | §4.10; §6 | DM-021/022 (indirect) | Gap | Add concurrent correction, partial transaction failure and historical reconstruction after recovery |

### ADR-007 — Spatial representation, CRS and positional quality governance

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Asset identity separate from spatial feature/geometry; multiple representations and purpose/authority | §4.8; §6 Spatial and data governance | DM-011, DM-032 | Partial | Add multiple simultaneous representations, authority precedence and acceptance/rejection lifecycle |
| Explicit CRS metadata, registry, source coordinates and assignment-vs-transformation | §4.8; §6 Spatial and data governance | DM-030 | Partial | Add missing/unknown CRS, axis order, units, epoch, vertical CRS and offline registry behavior |
| Reproducible coordinate operations, dynamic frames, dimensions and geometry semantics | §4.8 | DM-030–031 (partial) | Partial | Add operation pipeline reproducibility, 3D/vertical, epoch and invalid transformation cases |
| Geometry validity vs topology; purpose-aware validation and positional quality | §4.3, §4.8; §6 Physical network / spatial governance | DM-007, DM-011, DM-031–032 | Partial | Add accuracy/uncertainty evidence, profile thresholds, 3D crossing and geometry validity by purpose |
| Derived geometry lineage, spatial history, API/export CRS and tenant-safe spatial governance | §4.8–4.10; §8 | DM-024–026 (security only); SP-001–030 (future) | Gap / Partial | Add derived geometry provenance, API axis/CRS contracts, tenant-safe spatial export and raster/point-cloud profiles |

### ADR-008 — Import, validation and reconciliation

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Source/dataset/delivery/record identity, authority and preserved source package | §4.9; §6 Data governance | ID-002–004, ID-014–015; DM-002 | Partial | Add package immutability, source rights, repeated delivery, source record identity reuse and authority scope |
| Staged lifecycle, versioned mapping, normalization vs correction, layered validation and unknown values | §4.9; §6 Data governance | DM-002, DM-010, DM-030–032 | Partial | Add stage transition matrix, mapping-version drift, invalid/unknown distinction and quarantine |
| Evidence-based identity matching and no implicit merge/split/overwrite | §4.2, §4.9; §6 Identity and data governance | ID-004–008; DM-002–003 | Partial | Add authority conflict, false positive/negative matching and explicit match-review decisions |
| Reconciliation conflict classes, atomicity, authorized revalidation and idempotent commit | §4.9–4.10 | DM-033–034; DM-021 (indirect) | Partial | Add record/unit/batch atomicity, commit-time version change, partial failure replay and idempotency key scope |
| Tenant scope, provenance, spatial lineage, source rights and lifecycle | §4.1, §4.8–4.10 | DM-024–026, DM-030–036 (indirect) | Gap / Partial | Add import cross-tenant isolation, file quarantine, retention, source license and audit cases |

### ADR-009 — Evidence and file storage abstraction

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Evidence identity/version separate from binary content, locator and deduplication | §4.10; §6 Security and audit | DM-036 (integrity only) | Partial | Add stable evidence identity, content versioning, duplicate content and locator replacement |
| Storage abstraction, staged upload, content validation/security and integrity verification | §4.10 | DM-036 | Partial | Add interrupted upload, MIME/content mismatch, malware quarantine, hash algorithm/version and large-file resume |
| Typed evidence relationships, review/approval separation, provenance and derived representations | §4.9–4.10 | DM-005, DM-028, DM-036 (partial) | Partial | Add typed evidence relation, evidence review vs business approval, derivative lineage and chain-of-custody |
| Tenant authorization, security audit, consistency, backup/restore, portability, retention and unavailable content | §4.1, §4.10; §8 | DM-024–026, DM-036 (partial) | Gap / Partial | Add cross-tenant evidence access, metadata/blob consistency, restore, migration, legal hold and unavailable external reference |

### ADR-010 — Offline synchronization and conflict lifecycle

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| Local working state vs authoritative state; operation-based sync and distinct identities | §7–8; §4.9–4.10 | DM-037 | Partial | Add batch/session/device/record/evidence/ack identity separation and local draft/queue lifecycle |
| Offline authorization, device identity, operation eligibility, tenant/actor context and base versions | §4.1; §7–8 | DM-039; DM-026 (indirect) | Partial | Add expired/revoked credentials, tenant transfer, scope reduction, operation eligibility and stale base version |
| Ordering, lifecycle, durable acknowledgements and partial batch outcomes | §7–8 | DM-037–039 | Partial | Add out-of-order dependencies, lost acknowledgement, partial batch and atomic group cases |
| Server validation, conflict classes, no blind LWW, safe merge and governed resolution | §4.9; §6 Data governance / security | DM-038; DM-033–034 (indirect) | Partial | Add conflict taxonomy, independent-field safe merge, policy changes, human resolution and replay |
| Tombstones, evidence, versioned reference data, retry/recovery, retention and air-gap transfer | §4.10; §7–8 | DM-037–039 (partial) | Gap / Partial | Add deletion propagation, evidence dependency, reference snapshot expiry, interrupted package transfer and air-gap chain-of-custody |

### ADR-011 — Optional modules and edition entitlement boundaries

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| One canonical domain model, capability catalogue, core invariants and module boundaries | §3; §7–8 | DM-029 (server-side entitlement only) | Partial | Add edition invariance and proof that module deactivation does not weaken core behavior |
| Edition bundles, scoped entitlement grants, entitlement vs authorization and server enforcement | §3; §7–8 | DM-029 | Partial | Add unauthorized API/job/export paths, grant scope, tenant scope and entitlement/permission interaction |
| Capability evaluation, dependencies, compatibility, issuance/revocation and offline grants | §7–8 | ENT-001–030 (future) | Future requirement | Specify deterministic positive/negative cases, expired/offline grants, signature, clock and revocation behavior |
| Grace/expiry, downgrade, data portability, module lifecycle, quotas and audit | §7–8; §4.10 | ENT-001–030 (future) | Future requirement | Add downgrade preservation, export, retention, quotas, usage metering and audit scenarios |

### ADR-012 — Persistence, spatial/graph capabilities and migration strategy

| Decision / invariant family | Canonical domain model | Scenario mapping | Coverage | Outstanding proof |
|---|---|---|---|---|
| One canonical transactional store; relational graph truth; no implicit graph engine mandate | §2–3; §4.3–4.8 | DM-006–023 (domain-level indirect) | Indirect only | PM-001–030 must specify persistence-level referential, traversal, query-plan and scale acceptance |
| PostgreSQL/PostGIS reference direction and compatibility matrix | §2–3; §4.8 | SP-001–030 (future), PM-001–030 (future) | Future requirement | Define supported versions/extensions/platform matrix and evidence source; no compatibility test yet |
| Constraints + domain validation; tenant isolation; temporal/spatial/evidence semantics | §4.1, §4.8–4.10; §6 | DM-021, DM-024–036 (indirect) | Indirect only | Add persistence boundary checks, tenant isolation under direct data access, temporal consistency and blob-reference integrity |
| Transactions, concurrency, derived projections, OLTP/analytics separation | §4.6–4.10 | DM-021–023 (domain only) | Partial / Indirect | Add transaction failure, allocation races, projection staleness/rebuild and analytical workload isolation |
| Versioned migrations, expand–migrate–validate–contract, recovery and major upgrades | §2–3; §8 | No dedicated PM scenario detail | Gap | Define migration upgrade/downgrade/forward-correction, backup/restore, interrupted migration and customer-controlled deployment scenarios |

## 4. Cross-ADR invariant-family coverage

The following shared invariant families cut across multiple ADRs. A single scenario may provide evidence for more than one ADR, but each owner must retain its own acceptance criteria.

| Cross-ADR invariant family | Owning ADRs | Existing scenario references | Coverage status |
|---|---|---|---|
| Stable identity, referential integrity and typed relationship semantics | ADR-001–004, ADR-008, ADR-012 | ID-001–018; DM-003, DM-006, DM-010, DM-015 | Partial; detailed type-by-type matrix missing |
| Geometry is not topology/optical/logical connectivity | ADR-002, ADR-003, ADR-007, ADR-012 | DM-007, DM-011, DM-014, DM-046 | Direct for selected boundaries; broader profiles missing |
| Tenant isolation and trusted actor context | ADR-005, ADR-008–011, ADR-012 | DM-024–029; DM-026; SEC/ENT/OS families | Partial; channel coverage missing |
| Temporal history and provenance | ADR-001, ADR-003–010, ADR-012 | DM-005, DM-016, DM-022, DM-028, DM-033, DM-035–036 | Partial; temporal cross-domain matrix missing |
| Import/sync idempotency and conflict governance | ADR-001, ADR-005–006, ADR-008–010, ADR-012 | ID-014; DM-002–003, DM-033–034, DM-037–039 | Partial; import and sync conflict taxonomies need full cases |
| Evidence integrity and authorization | ADR-005–006, ADR-008–010, ADR-012 | DM-028, DM-036–039 | Partial; evidence lifecycle and storage consistency gaps remain |
| Entitlement cannot weaken core security/integrity | ADR-005, ADR-011, ADR-012 | DM-024–029; ENT family | Partial; only a smoke case exists |
| Persistence and migration preserve canonical semantics | ADR-001–012, especially ADR-012 | Domain scenarios DM-001–048; PM family | Indirect only; no persistence-specific acceptance suite yet |

## 5. DAT source chapter → ADR → canonical domain mapping

This table complements the chapter-level source matrix in the DAT document. It does not promote customer-study requirements to universal product requirements.

| DAT source area | Primary owning ADRs | Canonical model ownership | Main scenario references | Deployment applicability / qualification |
|---|---|---|---|---|
| Ch. 1 — deployment, runtime, roles, isolation, monitoring, backup | ADR-005, ADR-009, ADR-011, ADR-012; ADR-006 | §§2–3, 4.1, 4.9–4.10, 7–8 | DM-024–029, DM-036; SEC/EV/ENT/PM future families | Profiles vary by Pro/Enterprise/Cloud; common domain/security invariants remain |
| Ch. 2 — physical assets, cable hierarchy, GIS, database rules | ADR-001–003, ADR-006–009, ADR-012 | §§4.2–4.5, 4.8–4.10 | ID-001–018; DM-001–016, DM-040–048; SP/IM/EV/PM future families | Shared core semantics; catalogs, quality profiles and deployment controls configurable |
| Ch. 3 — logical circuits, graph routing, failover and circuit documentation | ADR-002–004, ADR-007, ADR-012 | §§4.3, 4.5–4.8 | DM-006–023; PM future family | Graph engine optional; failover automation is not implied by analysis or route alternatives |
| Ch. 4 — offline field work, ingestion, conflict arbitration and sync audit | ADR-005–006, ADR-008–010, ADR-012 | §§4.1, 4.9–4.10, 7–8 | DM-024–026, DM-033–039; IM/OS/SEC future families | Connected and air-gap package exchange require separate deployment evidence |
| Ch. 5 — OTDR, incidents, work orders, map/NOC performance | ADR-003–004, ADR-006, ADR-009, ADR-012 | §§4.5–4.7, 4.10, 7 | DM-013–016, DM-036, PM/EV future families | Measurement ingestion and advanced incident analytics may be optional; no measurement creates connectivity |
| Ch. 6 — RBAC, firewall, WAN/cache, telemetry, backup/DR | ADR-005–006, ADR-009–012 | §§4.1, 4.9–4.10, 7–8 | DM-024–028, DM-036–039; SEC/EV/OS/PM future families | Physical controls and DR targets are deployment-specific and require threat/workload/recovery evidence |
| Ch. 7 — equipment, patching, As-Built, raster and offline GIS | ADR-001–003, ADR-006–007, ADR-009, ADR-012 | §§4.2–4.5, 4.8, 4.10 | DM-012–016, DM-040–047, DM-011, DM-030–032; SP/EV future families | Equipment catalogues, raster sources and advanced inventory may be edition/profile dependent |
| Ch. 8 — projects, capacity, forecasting and service requests | ADR-004, ADR-006, ADR-008, ADR-011–012 | §§4.6–4.9, 7–8 | DM-017–023, DM-029, ENT/PM future families | Project/forecast/request workflows require product release scoping and configurable policies |
| Ch. 9 — KPI, dashboards, heatmaps and NOC views | ADR-004, ADR-006–007, ADR-009, ADR-011–012 | §§4.6–4.10, 7–8 | DM-022, DM-028–036; SP/EV/ENT/PM future families | KPI formulas, workload targets, NOC and advanced analytics remain configurable/release-scoped |

## 6. Fixture and evidence linkage requirements

The detailed deterministic contracts for all eleven fixture packs are maintained in [Synthetic Fixture & Evidence Contracts](synthetic-fixture-evidence-contracts.md). This section preserves the canonical pack-to-domain mapping used by the row-level invariant and DAT inventories. Fixture references are candidate traceability links, not evidence that a fixture exists or a scenario is approved.

| Fixture pack | Contract scope | Primary ADR ownership |
|---|---|---|
| F-01 | Asset identity, external identifier namespaces, organization hierarchy, tenant isolation, aliases, ambiguity, merge/split lineage | ADR-001, ADR-005, ADR-006, ADR-008 |
| F-02 | Physical topology, routes, segment/cable installation, containment, representation maturity and As-Built acceptance | ADR-002, ADR-007, ADR-001 |
| F-03 | Cable construction, Fiber identity, typed endpoints, splices, mating, patching, passive paths and tracing | ADR-003, ADR-006, ADR-009 |
| F-04 | Logical circuits, physical mapping, reservations/allocations, capacity, protection, concurrency and revalidation | ADR-004, ADR-003, ADR-005, ADR-006 |
| F-05 | CRS, axis order/units, coordinate operations, dimensions, geometry quality and representation lineage | ADR-007, ADR-006, ADR-008, ADR-012 |
| F-06 | Valid/transaction time, provenance, correction, reconstruction, retention and legal hold | ADR-006, ADR-001, ADR-005, ADR-009 |
| F-07 | Staged imports, source authority, mapping/versioning, identity matching, validation, idempotency and reconciliation | ADR-008, ADR-001, ADR-005, ADR-006, ADR-009 |
| F-08 | Evidence identity, content integrity, authorization, storage availability, portability and retention | ADR-009, ADR-005, ADR-006, ADR-010 |
| F-09 | Offline operation lifecycle, device identity, retries, dependencies, authorization revalidation, conflicts and air-gap transfer | ADR-010, ADR-005, ADR-006, ADR-008, ADR-009 |
| F-10 | Capability catalogue, entitlement grants, expiry/revocation, offline verification, dependencies and downgrade preservation | ADR-011, ADR-005, ADR-006, ADR-009, ADR-012 |
| F-11 | Relational/spatial/graph persistence, tenant partitions, migrations, interruption/recovery, backup/restore and workload profiles | ADR-012, ADR-005–ADR-010 |

Every fixture pack requires a versioned manifest, deterministic synthetic identifiers and seed order, explicit tenant/actor/time context where applicable, expected positive and negative outcomes, a reproducible reset contract, and evidence metadata identifying the fixture/scenario/build/configuration/run. The dedicated contract document defines pack-specific seed contents, cases, authoritative outcomes, evidence artifacts, and cross-pack isolation.

No fixtures have been instantiated or run. The 38 approved DM scenarios and 40 decomposed IDV/SECV coverage scenarios are specification-only and remain Not Run. Exact logical seed selectors, actor context, acceptance boundaries and evidence assertions are pinned in G1-P0-SPEC-001.

## 7. Coverage gaps and next actions

1. Maintain G1-P0-SPEC-001 v1.0.0 as the canonical scenario-level acceptance and seed-selector index for the approved P0 scope.
2. Keep the explicitly deferred ADR-002/004/007/008/009/010/011/012 coverage gaps visible in the G1 specification and re-open them when those feature scopes enter MVP/customer commitments.
3. Before any future run, obtain separate authorization, instantiate immutable synthetic fixture datasets, record manifest digests and pin policy/build/environment versions.
4. Keep all scenario states Not Run until an authorized run produces attributable machine-readable evidence.

## 8. Explicit non-authorization

This crosswalk does not authorize implementation, logical/physical schema design, SQL changes, migrations, database installation, fixture loading, test implementation or execution, benchmarks, security tests, deployment, customer data ingestion, or release. Scenario specification approval is limited to the sets stated in §2.


## 6. Row-level approved invariant traceability

### 6.1 Method and limits

This appendix assigns stable traceability row IDs without changing source decision semantics. Each row preserves the source invariant wording (and, for ADR-005, its recorded architectural consequence), points to the canonical model area, and identifies the closest existing scenario family and fixture pack.

**Interpretation:** a scenario-family link is a traceability relationship, not proof that every invariant is fully exercised. Approval and execution are governed by §2 and G1-P0-SPEC-001 v1.0.0. DM-001–DM-029 and DM-040–DM-048 are approved specification scope; IDV-001–018 and SECV-001–022 decompose the accepted coverage obligations. All remain **Not Run**. Fixture contracts and logical seed selectors are specifications only; no dataset exists.

ADR-002 is maintained as an approved decision brief in the roadmap, not a standalone ADR. Its five unnumbered core invariants receive editorial traceability IDs below; their source wording is preserved. ADR-003 has no separate numbered cross-decision-invariant section: its seven approved decisions and accepted refinements remain mapped in §3, with the approved scenario boundary unchanged. No synthetic ADR-003 invariant list is invented.

### 6.2 ADR-002 — Core topology invariants (editorial traceability IDs)

| Traceability ID | Source invariant (verbatim) | Canonical model | Candidate scenario family | Fixture | Status |
|---|---|---|---|---|---|
| ADR-002-CI-01 | Every `Network Segment` connects exactly two explicitly identified `Network Node` endpoints (from-node and to-node). The segment is an edge in the canonical graph; its endpoint references must resolve within the applicable network and representation/version context. | §§4.3–4.4; §6 | DM-006–011 (proposed) | F-02 | Candidate trace only; not approved/executed |
| ADR-002-CI-02 | Connectivity is explicit. Geometric crossing, coordinate coincidence, shared route alignment, shared duct/pathway, or shared cable membership does not by itself create a topological connection. | §§4.3–4.4; §6 | DM-006–011 (proposed) | F-02 | Candidate trace only; not approved/executed |
| ADR-002-CI-03 | A segment has its own stable identity. Distinct parallel segments between the same pair of nodes are permitted where they represent distinct physical or engineered edges; they must not be collapsed solely because their endpoints or geometry coincide. | §§4.3–4.4; §6 | DM-006–011 (proposed) | F-02 | Candidate trace only; not approved/executed |
| ADR-002-CI-04 | Node degree is not globally fixed at two. The core graph must be capable of representing endpoints, branches, parallel edges, and cycles without imposing a tree-only or ring-only topology. | §§4.3–4.4; §6 | DM-006–011 (proposed) | F-02 | Candidate trace only; not approved/executed |
| ADR-002-CI-05 | Core referential and graph-integrity constraints cannot be bypassed by configuration. Invalid or unresolved endpoint references must be rejected or explicitly quarantined under governed import/reconciliation workflows. | §§4.3–4.4; §6 | DM-006–011 (proposed) | F-02 | Candidate trace only; not approved/executed |

### 6.3 ADR-001 and ADR-004–ADR-012 — Formal cross-decision invariants

The following **223** rows enumerate all formal numbered cross-decision invariants/consistency rules present in ADR-001 and ADR-004–ADR-012. ADR-005's source table includes both its invariant name and architectural consequence.

| Traceability ID | Source invariant (verbatim) | Canonical model | Candidate scenario family | Fixture | Status |
|---|---|---|---|---|---|
| ADR-001-XI-01 | One product identity must not represent two distinct real-world assets at the same applicable time. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-02 | Multiple authoritative identities for one real-world asset require an explicit unresolved or historical identity-resolution explanation. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-03 | Internal product identity is immutable and never reused. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-04 | External identifiers are scoped, attributable and independent of product identity. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-05 | Ambiguous matching never triggers an automatic authoritative merge. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-06 | Merge/split preserves predecessor identity and lineage. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-07 | Physical aggregation and replacement do not reuse predecessor identities. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-08 | Ownership, operation, maintenance and custody are distinct. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-09 | Ownership transfer does not itself transfer tenant membership or access rights. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-10 | Lifecycle, operational, construction, approval and data-quality states remain distinct. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-11 | Retirement and supersession do not destructively erase required history. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-12 | Identity lineage does not imply physical connectivity or logical service continuity. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-13 | Authoritative identity-resolution operations are attributable and auditable. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-001-XI-14 | Unknown or conflicting identity information remains explicitly unresolved. | §§4.2, 5–6 | IDV-001–018; ID-001–018; DM-001–005 | F-01 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-004-XI-01 | **Authority per data domain:** Each domain or attribute has a defined authoritative source and update authority. AVERGEO is not presumed to own every externally observed fact, and an external system is not allowed to overwrite facts outside its authority. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-004-XI-02 | **Physical continuity gate:** A circuit cannot pass its applicable activation gate without a valid physical mapping proven against ADR-003. Logical path intent is not physical continuity. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-004-XI-03 | **Allocation and capacity gate:** An allocation is accepted only after resource compatibility, exclusivity/sharing, capacity, authorization, and relevant protection rules have been evaluated. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-004-XI-04 | **State versus readiness:** Lifecycle state is not a substitute for readiness. Active status must be supported by the required technical and operational conditions and evidence. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-004-XI-05 | **Change and history:** A material change invalidates only the affected validation results, according to dependency analysis; previous versions and results remain historically available. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-004-XI-06 | **Core authority:** No user, administrator, workflow, or external integration may bypass core data-integrity, physical-connectivity, allocation, authorization, and historical-provenance invariants. | §§4.6–4.7, 6 | DM-017–023 | F-04 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-005-XI-01 | Tenant is not Organization<br>Architectural consequence: Organizational restructuring cannot redefine tenant isolation. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-02 | Authentication is not authorization<br>Architectural consequence: A verified identity does not imply tenant membership or resource access. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-03 | Membership is not unrestricted access<br>Architectural consequence: Access requires an applicable role, scope, and policy decision. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-04 | Client context is not trusted context<br>Architectural consequence: Tenant and organizational context must be validated server-side. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-05 | Role is not universal privilege<br>Architectural consequence: Resource scope and relevant attributes constrain permissions. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-06 | Organizational hierarchy is not automatic inheritance<br>Architectural consequence: Access inheritance requires explicit policy. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-07 | Machine identity is not human identity<br>Architectural consequence: Automated operations preserve machine and originating actor attribution. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-08 | UI visibility is not enforcement<br>Architectural consequence: Every protected operation requires server-side authorization. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-09 | Tenant isolation covers all data channels<br>Architectural consequence: Files, exports, search, caches, jobs, and integrations preserve scope. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-10 | Security audit is not business audit<br>Architectural consequence: Security attribution and domain history remain separate but linkable. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-11 | Administrator is not integrity override<br>Architectural consequence: Core domain invariants cannot be bypassed through privileges. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-12 | Missing context is not permission<br>Architectural consequence: Unknown or unresolved authorization inputs result in denial or restricted handling. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-13 | Tenant is not asset ownership<br>Architectural consequence: Tenant security scope does not replace the legal or operational ownership model in ADR-001. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-14 | Deployment profile is not physical architecture<br>Architectural consequence: Profiles define common security outcomes; deployment-specific mechanisms must demonstrate equivalent invariants. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-15 | Default inheritance is none<br>Architectural consequence: Parent organization, group, or resource relationships do not grant access without explicit policy. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-16 | Approval is not execution<br>Architectural consequence: Approval and execution authorities remain distinct where the workflow requires it. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-17 | Delegation cannot amplify authority<br>Architectural consequence: A delegate cannot exceed the delegator's effective scope or bypass separation of duties. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-18 | Machine execution remains attributable<br>Architectural consequence: Initiating human, delegated authority, and executing service identity remain distinguishable. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-19 | Asynchronous work is re-authorized<br>Architectural consequence: Queued work must validate relevant identity, membership, policy, and scope at execution time. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-20 | Privileged access is purpose-bound<br>Architectural consequence: Support and emergency access are scoped, attributable, time-limited where possible, and reviewed. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-21 | Policy history is preserved<br>Architectural consequence: Historical decisions retain the policy/version context under which they were made. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-22 | Security audit is protected evidence<br>Architectural consequence: Unauthorized audit alteration or deletion must be prevented or detectable. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-005-XI-23 | Integrity is not configurable away<br>Architectural consequence: No role, policy, deployment profile, or administrator can bypass core domain invariants. | §§4.1, 6, 8 | SECV-001–022; SEC-001–022; DM-024–029 | F-05 | Decomposed in G1-P0-SPEC-001 v1.0.0; approved specification only; Not Run |
| ADR-006-XI-01 | A current-state value must not be the only retained representation where governed history is required. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-02 | Valid/effective time and recorded/transaction time must not be conflated. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-03 | Event, observation, receipt, and processing times must remain distinct where their meanings differ. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-04 | Unknown or approximate time must not be presented as exact. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-05 | Historical assertions must not be silently overwritten. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-06 | Every material correction must be attributable and linked to the prior assertion. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-07 | A correction must not erase the evidence that the earlier assertion existed, except where lawful disposition requires removal. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-08 | Source origin and authority status are separate. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-09 | Successful ingestion does not make source data authoritative. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-10 | Provenance must not be fabricated when source metadata is absent. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-11 | Domain history, security audit, operational logs, and evidence records remain distinct. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-12 | Material derived results must disclose their derivation class and retain sufficient lineage. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-13 | Historical relationships must be evaluated at the requested time; current relationships cannot be substituted. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-14 | Historical reconstruction must disclose uncertainty, gaps, and unresolved conflicts. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-15 | Policy/configuration versions that materially affect historical interpretation must remain resolvable. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-16 | Retention is governed by record class and applicable policy, not a universal product default. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-17 | Legal hold suspends ordinary disposition only within its authorized scope. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-18 | Correction, anonymization, restriction, and erasure are distinct operations. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-19 | Integrity controls do not by themselves prove the truth or authority of source content. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-20 | Historical access and disclosure remain subject to ADR-005. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-21 | A logically atomic accepted change must preserve its required history and provenance. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-22 | A projection or cache is not authoritative merely because it represents the latest state. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-23 | Historical facts do not imply current operational state, physical connectivity, ownership, allocation, or service activation. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-006-XI-24 | ADR-006 defines temporal behavior and governance; it does not authorize schema, code, migration, or runtime implementation. | §§4.9–4.10 | TH-001–024; DM-005, 016, 022, 035–036 | F-06 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-01 | A domain Asset identity is not a geometry identity. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-02 | A geometry representation does not create a new Asset unless a separate governed asset-identity decision requires it. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-03 | A subject may have multiple concurrent geometry representations with distinct purposes or authority. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-04 | No geometry representation is authoritative merely because it is the newest, most detailed, or easiest to display. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-05 | Every governed coordinate set has an explicit CRS association or an explicit unresolved-CRS state. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-06 | A numeric SRID alone is not a sufficient interoperable CRS definition. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-07 | CRS assignment and coordinate transformation are different operations. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-08 | Original source coordinates and source evidence are preserved according to retention policy. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-09 | Every performed coordinate transformation has traceable source/target CRS and operation provenance. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-10 | A transformation is not considered suitable solely because a software library can execute it. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-11 | Required grid resources, coordinate epochs, area-of-use limits, and accuracy constraints must be considered before transformation. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-12 | Axis order, units, and dimensionality are interpreted from the declared CRS and encoding contract. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-13 | Z is not assumed to be a known vertical height without an identified reference. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-14 | Unknown CRS, epoch, vertical datum, or positional quality is represented as unknown when material; it is never guessed. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-15 | Geometry validity does not establish positional accuracy or fitness for use. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-16 | Positional accuracy is not inferred from coordinate decimal places or display resolution. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-17 | Quality thresholds are profile/specification-driven, not universal product constants. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-18 | Geometry intersection, proximity, overlap, containment, or snapping does not establish network connectivity. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-19 | Physical graph, optical continuity, logical connectivity, and spatial relations remain separately governed. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-20 | Derived/display geometries retain lineage and cannot silently become authoritative. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-21 | Geometry and CRS changes are historically traceable under ADR-006. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-22 | Spatial data and operations remain subject to tenant isolation and authorization under ADR-005. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-23 | Spatial validation and transformation must be reproducible to the extent that inputs, definitions, resources, and software records are retained; limitations must be disclosed. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-007-XI-24 | No implementation technology, fixed global CRS, database SRID policy, or universal accuracy threshold is selected by this ADR. | §4.8; §§4.3, 6 | SP-001–030; DM-007, 011, 030–034 | F-07 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-01 | Receipt or parsing never makes data authoritative. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-02 | Source origin and source authority are distinct. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-03 | Source identity and Product Asset identity are distinct. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-04 | Source record keys are interpreted within an explicit namespace. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-05 | A content hash identifies content integrity/version, not automatically a real-world asset. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-06 | Geometry or proximity alone never proves identity. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-07 | Ambiguous identity is not silently resolved or merged. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-08 | Import never silently performs Asset merge, split, succession, or aggregation. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-09 | Every material mapping/transformation is attributable to a versioned rule. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-10 | Missing, null, unknown, invalid, and not-applicable values are not conflated. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-11 | Missing values do not clear authoritative values without explicit update semantics. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-12 | Validation applicability and profile version are identifiable. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-13 | A warning, exception, or quarantine is not represented as an unqualified pass. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-14 | Invalid or unresolved records cannot enter authoritative state outside an explicitly governed exception path. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-15 | Import does not infer topology, splicing, termination, optical continuity, allocation, or service activation from geometry or co-location. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-16 | CRS and coordinate operations are explicit; unknown CRS is never guessed. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-17 | Source data and derived/transformed representations remain distinguishable. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-18 | Incoming data cannot overwrite authoritative values solely due to receipt time or apparent precision. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-19 | Reconciliation decisions are explicit, scoped, attributable, and reviewable. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-20 | Commit authorization is independent from preview or validation permission. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-21 | Commit rechecks material concurrency and policy assumptions. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-22 | Atomicity and partial-commit rules are declared before execution and disclosed afterward. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-23 | A retry of the same logical operation does not duplicate accepted domain effects. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-24 | Every accepted material effect preserves required temporal history and provenance. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-25 | Tenant boundaries and trusted actor context apply to all stages, reports, and background work. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-008-XI-26 | Import profiles and validation outcomes do not authorize implementation technology or waive domain invariants. | §4.9; §§4.2, 6 | IM-001–030; DM-002–003, 030–034 | F-08 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-01 | Evidence Record identity is distinct from binary bytes, filenames, paths, URLs, and storage locators. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-02 | Evidence Version identity is stable and distinct from content digest identity. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-03 | Storage locators are replaceable adapter details and never canonical domain identity. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-04 | Evidence metadata and business relationships remain governed independently from binary storage. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-05 | A file upload or transfer completion does not imply technical validation, business acceptance, or approval. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-06 | Finalized Evidence Version content is immutable; replacement creates a new version or record. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-07 | Approval applies to the exact Evidence Version reviewed. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-08 | Content integrity does not prove authenticity, authority, truth, or legal admissibility. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-09 | Content digests include an explicit algorithm identifier and do not replace evidence identity. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-10 | Deduplication must not leak cross-tenant content existence or weaken retention semantics. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-11 | Declared MIME type and filename extension alone never establish actual content type. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-12 | Required security inspection that is unavailable is not silently treated as passed. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-13 | Quarantined or unverified content is not exposed as approved evidence. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-14 | Original content and derived representations remain distinguishable and traceable. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-15 | Evidence relationships are explicit, typed, scoped, and authorized. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-16 | Attachment to a domain record does not prove the truth of the file's contents or create domain relationships. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-17 | Evidence provenance and capture-time uncertainty are preserved; missing facts are not fabricated. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-18 | Every evidence operation is subject to tenant/resource authorization and trusted server-side context. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-19 | Underlying storage access is restricted; adapters do not bypass product authorization. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-20 | Sensitive evidence access and privileged lifecycle actions are security-audited. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-21 | Incomplete transfer content remains non-authoritative and expires under governed cleanup policy. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-22 | Metadata and binary consistency failures are detectable, recoverable, and not hidden by a success status. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-23 | Backup and restore must preserve resolvable metadata/content relationships and integrity evidence. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-24 | Storage migration does not change Evidence Record or Evidence Version identity and does not delete source content before verified cutover. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-25 | Retention, legal hold, restriction, and disposition follow ADR-006 and applicable policy, not a universal product default. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-009-XI-26 | External references are not represented as preserved local evidence; unavailable content is disclosed accurately. | §4.10; §§4.1, 6 | EV-001–030; DM-036 | F-09 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-01 | Local working state is not server-authoritative without server acknowledgement and required commit outcome. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-02 | Authoritative synchronization uses explicit operation contracts, not blind database snapshots. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-03 | Operation identity is stable across retries and distinct from session, batch, record, evidence, and acknowledgement identities. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-04 | Reusing an Operation ID with materially changed content is a conflict. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-05 | Device, user, tenant membership, and service identities remain distinct. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-06 | Cached offline authorization never grants permanent or expanded server authority. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-07 | Every protected operation is reauthorized under current server-side context at synchronization. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-08 | Revoked users/devices or removed memberships cannot commit queued protected changes. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-09 | Offline eligibility is declared per operation type and risk. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-10 | Changes to existing records carry base-version/concurrency context or justified alternative. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-11 | Client clocks do not determine authoritative transaction order or recorded time. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-12 | Dependencies and operation ordering are explicit. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-13 | Receipt, validation, acceptance, commit, rejection, conflict, and deferral are distinct outcomes. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-14 | Acknowledgements are durable and retries do not duplicate effects. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-15 | Batch status never hides individual operation outcomes. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-16 | Partial commit occurs only where explicitly permitted; atomic groups remain atomic. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-17 | Client validation never substitutes for server validation/reconciliation. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-18 | No general last-write-wins or blind overwrite applies to authoritative facts. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-19 | Automatic merge is limited to explicitly governed safe semantics. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-20 | Ambiguous conflicts remain visible and unresolved. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-21 | Conflict resolution is authorized, attributable, reproducible, and preserves original history. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-22 | Tombstones prevent stale clients resurrecting removed data and follow ADR-006. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-23 | Evidence transfer follows ADR-009 integrity, version, access, and retention semantics. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-24 | Stale offline reference data is identified; current server state governs commit. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-25 | Retry, interruption, replay, and restart preserve operation identity and known outcomes. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-010-XI-26 | Expiry does not silently discard unresolved work or required history. | §§4.1, 4.9–4.10, 7–8 | OS-001–030; DM-037–039 | F-10 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-01 | One canonical domain model and core invariant set apply across all editions and deployment profiles. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-02 | Deployment profile, edition, module, entitlement, tenant, organization, user, membership, permission, and infrastructure capability remain distinct. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-03 | Commercial packaging cannot redefine domain identity, ownership, topology, connectivity, lifecycle, or historical meaning. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-04 | Core integrity, security, history, export, and migration safeguards cannot be made optional. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-05 | Every module has an explicit bounded responsibility and versioned contract. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-06 | Logical module boundaries do not mandate separate processes or microservices. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-07 | Deployment-provided capability does not imply commercial entitlement. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-08 | Edition bundles are versioned catalogue mappings, not domain or security roles. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-09 | Entitlement grants are explicit, scoped, attributable, and time-aware. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-10 | Entitlement never substitutes for authentication, tenant isolation, or authorization. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-11 | Every protected execution path enforces entitlement server-side. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-12 | Unknown or unverifiable entitlement does not authorize new protected effects. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-13 | Mandatory module dependencies are explicit, compatible, and acyclic. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-14 | Product, module, catalogue, grant, API, and data versions are distinct and compatibility-governed. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-15 | Grant lifecycle changes preserve prior grant history and actor/reason provenance. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-16 | Air-gapped verification is local and integrity-protected; it does not bypass policy. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-17 | Grace periods and offline staleness limits are explicit policy, never assumed defaults. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-18 | Expiry/revocation blocks governed new effects without destructive data loss. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-19 | Module disablement does not erase data, evidence, history, or referential integrity. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-20 | Downgrade/decommissioning is preflighted, governed, attributable, and recoverable where feasible. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-21 | Customer data export/portability is not contingent on ongoing optional-module entitlement. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-22 | Entitlement administration remains tenant-safe and subject to privileged-access controls. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-23 | Quotas and metering are explicit, deterministic, auditable, and transaction-safe. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-011-XI-24 | Feature flags are rollout controls, not entitlement or authorization mechanisms. | §§3, 7–8 | ENT-001–030; DM-029 | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-01 | Canonical committed domain state has one clearly identified authoritative persistence boundary. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-02 | PostgreSQL is the reference relational platform; support claims require a maintained, tested compatibility matrix. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-03 | PostGIS is the reference spatial extension; optional extension families are evaluated independently. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-04 | Database and extension versions are selected from current support and compatibility evidence, not stale source-study references. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-05 | Canonical graph truth is stored as explicit typed domain relationships. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-06 | Geometry, proximity, and spatial intersection never create network or optical connectivity. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-07 | Core traversal uses canonical graph semantics and cannot treat a derived projection as authority. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-08 | A separate graph database is not mandatory and requires workload evidence and a separate governance decision. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-09 | Spatial persistence preserves CRS, purpose, authority, quality, provenance, dimensionality, and lineage. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-10 | Large binary/geospatial payloads follow ADR-009 unless database storage is justified by evidence. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-11 | Every persisted and derived data path preserves ADR-005 tenant isolation. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-12 | Module-owned data is accessed through explicit contracts and does not expose private persistence structures. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-13 | Database constraints and domain validation jointly protect invariants; critical concurrency is not left to UI/prechecks. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-14 | Temporal storage follows ADR-006 selectively; product-wide event sourcing is not required. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-15 | Security audit, domain history, integration/sync records, and diagnostics remain distinct record classes. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-16 | Logical domain commands preserve atomicity or use explicit staged/reconciliation workflows. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-17 | Concurrent allocation, identity, topology, and connection changes use tested atomic integrity mechanisms. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-18 | Derived indexes/projections/caches carry provenance/freshness and are rebuildable or recoverable. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-19 | Analytical workloads do not silently mutate authoritative domain facts. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-20 | Every migration is versioned, attributable, ordered, preconditioned, and postcondition-validated. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-21 | Expand–migrate–validate–contract is the default compatible schema-evolution strategy. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-22 | Production recovery does not assume a data-lossy generic down migration. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-23 | Long transformations are bounded, resumable, idempotent, and observable. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-24 | Database major upgrades are distinct from application schema migrations. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-25 | Destructive migrations require a verified backup and tested recovery path. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-26 | Migration jobs preserve tenant scope across shared and isolated deployments. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-27 | Offline clients and queued operations are handled under explicit compatibility and server-revalidation rules. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-28 | Optional module deactivation does not discard data or bypass preservation migrations. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-29 | Installation, extension, backup, restore, and migration packages support customer-controlled and air-gapped environments. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |
| ADR-012-XI-30 | New persistence technologies require workload, consistency, isolation, recovery, portability, and operational evidence. | §§2–4, 8 | PM-001–030; DM-006–023 (domain-level indirect) | F-11 | Candidate family only; per-invariant scenario not separately approved; Not Run |

### 6.4 Closure interpretation

- Formal numbered rows: ADR-001 (14), ADR-004 (6), ADR-005 (23), ADR-006 (24), ADR-007 (24), ADR-008 (26), ADR-009 (26), ADR-010 (26), ADR-011 (24), ADR-012 (30) = **223 rows**, plus five editorial ADR-002 core-invariant rows.
- ADR-002/ADR-003 detailed decision records remain in the roadmap. Their source structure is not silently rewritten by this crosswalk.
- Scenario-family links are candidate traceability references only. They do not mean every invariant has a dedicated complete scenario, and they do not convert any proposed requirement into an approved test.
- The row-level invariant and DAT inventories are prepared, and pack-level fixture/evidence contracts F-01–F-11 are documented. G0 remains pending Product Owner acceptance and review of scenario adequacy and fixture/evidence mappings. G1 approval remains a separate action.

## 10. Row-level DAT source requirement traceability

This table maps every structured source row in §2 (30 rows) to its primary owning ADRs, canonical concepts, candidate scenario references, fixture packs, and minimum evidence class. Source labels and capability descriptions are copied from the matrix. Candidate scenarios remain subject to the approval boundary in this crosswalk and are not evidence of execution.

| DAT row ID | DAT source / subsection | Source capability / requirement | Primary owning ADRs | Canonical model | Candidate scenario references | Fixture packs | Minimum evidence to specify |
|---|---|---|---|---|---|---|---|
| DAT-001 | Ch. 1 — §1.1–1.2 | Hypervisor/VM hosting, Docker packaging, internal network, production and backup separation | ADR-005, ADR-009, ADR-012 | §§2–3, 4.1, 4.10, 7–8 | DM-024–029, DM-036; SEC/EV/PM families | F-01, F-05, F-08, F-11 | Deployment manifest, infrastructure boundary, backup separation and storage/restore evidence |
| DAT-002 | Ch. 1 — §1.3 | Browser → Nginx → GeoDjango/API → PostgreSQL/PostGIS → GeoJSON → MapLibre request flow | ADR-005, ADR-007, ADR-009, ADR-012 | §§2–3, 4.1, 4.8, 4.10 | DM-030–032; SP/EV/PM families | F-01, F-05, F-08, F-11 | API contract, CRS declaration, tenant context and reproducible request/response evidence |
| DAT-003 | Ch. 1 — §1.4 | Different management and NOC interfaces; role-driven views; dashboards and As-Built approval | ADR-002, ADR-005, ADR-006, ADR-011 | §§4.1, 4.3–4.4, 4.9–4.10, 7–8 | DM-006–011, DM-024–029; SEC/PM families | F-01, F-02, F-06, F-10, F-11 | Role/scope policy, representation approval trail and tenant-isolated workspace evidence |
| DAT-004 | Ch. 1 — §1.5–1.6 | Isolation, reproducible deployment, monitoring, infrastructure telemetry | ADR-005, ADR-006, ADR-009, ADR-010, ADR-012 | §§2–3, 4.1, 4.9–4.10, 7–8 | DM-024–029, DM-036–039; SEC/EV/OS/PM families | F-01, F-06, F-08, F-09, F-11 | Isolation profile, image/config provenance, health/telemetry and verified recovery evidence |
| DAT-005 | Ch. 2 — §2.1–2.4 | Physical assets separated from logical fibers/connections; cable→tube→fiber hierarchy; chambers, closures, cassettes, splices; spatial references | ADR-001, ADR-002, ADR-003, ADR-006, ADR-007 | §§4.2–4.5, 4.8–4.10 | ID-001–018; DM-001–016, DM-040–048; SP/IM families | F-01–F-03, F-05–F-07 | Asset identity/lineage, typed topology and optical graph, spatial references and history |
| DAT-006 | Ch. 2 — §2.5–2.6 | Database business rules, splice integrity, spatial indexes and query optimization | ADR-002, ADR-003, ADR-007, ADR-008, ADR-012 | §§2–4, 4.3–4.5, 4.8–4.9 | DM-006–016; SP/IM/PM families | F-02, F-03, F-05, F-07, F-11 | Domain rule results, typed splice/endpoint checks, spatial indexes and workload/query evidence |
| DAT-007 | Ch. 3 — §3.1 | Logical circuits and inter-site services | ADR-004, ADR-005, ADR-006 | §§4.1, 4.6–4.7, 4.9–4.10 | DM-017–018; SEC/TH families | F-01, F-04, F-06 | Circuit/service identity, endpoints, actor scope and lifecycle/readiness decision evidence |
| DAT-008 | Ch. 3 — §3.2–3.3 | pgRouting graph, offline path calculation, end-to-end circuit documentation | ADR-002, ADR-004, ADR-012 | §§2–4, 4.3, 4.6–4.7 | DM-006–023; PM family | F-02, F-04, F-11 | Graph semantics, ordered traversal and reproducible path/circuit mapping evidence |
| DAT-009 | Ch. 3 — §3.4 | Failure simulation and alternate route/failover calculation | ADR-002, ADR-004, ADR-007, ADR-012 | §§2–4, 4.3, 4.6–4.8 | DM-006–023; SP/PM families | F-02, F-04, F-05, F-11 | Candidate vs active route state, constraints/capacity and physical diversity evidence |
| DAT-010 | Ch. 4 — §4.1 | PWA, offline assets, IndexedDB and local field data | ADR-005, ADR-010, ADR-011, ADR-012 | §§2–3, 4.1, 4.9–4.10, 7–8 | DM-024–029, DM-037–039; SEC/OS/ENT families | F-01, F-09–F-11 | Device identity, local authorization state, operation queue, server reauthorization and entitlement evidence |
| DAT-011 | Ch. 4 — §4.2 | Secure ingestion, transfer protocol and quarantine station | ADR-005, ADR-006, ADR-008, ADR-009 | §§4.1, 4.9–4.10 | DM-024–026, DM-033–036; SEC/IM/EV families | F-01, F-06–F-08 | Immutable package identity, quarantine/inspection, source provenance and scoped approval evidence |
| DAT-012 | Ch. 4 — §4.3 | Collision detection and conflict arbitration | ADR-001, ADR-005, ADR-006, ADR-008, ADR-010 | §§4.1–4.2, 4.9–4.10 | ID-004–008, DM-002–003, DM-033–039; SEC/IM/OS families | F-01, F-06, F-07, F-09 | Conflict classification, source authority, actor context, reconciliation disposition and idempotency evidence |
| DAT-013 | Ch. 4 — §4.4–4.6 | Synchronization audit, physical transfer traceability and security guarantees | ADR-005, ADR-006, ADR-009, ADR-010 | §§4.1, 4.9–4.10, 7–8 | DM-024–028, DM-033–039; SEC/EV/OS families | F-01, F-06, F-08, F-09 | Actor/device/package chain of custody, security audit, sync acknowledgements and retention evidence |
| DAT-014 | Ch. 5 — §5.1 | OTDR .SOR ingestion, parsing, storage and association with network assets | ADR-003, ADR-006, ADR-009, ADR-012 | §§2–4, 4.5, 4.9–4.10 | DM-013–016, DM-036; EV/PM families | F-03, F-06, F-08, F-11 | Original SOR file/version, parser/tool version, instrument/calibration metadata and asset association evidence |
| DAT-015 | Ch. 5 — §5.2 | Incidents, work orders, geospatial impact and affected circuits | ADR-004, ADR-005, ADR-006, ADR-008, ADR-009 | §§4.1, 4.6–4.7, 4.9–4.10 | DM-017–023, DM-024–028, DM-033–036; SEC/IM/EV families | F-01, F-04–F-08 | Incident timeline, affected topology/circuits, actor authorization and reproducible impact evidence |
| DAT-016 | Ch. 5 — §5.3 | MapLibre vector tiles, NOC/video wall and high-performance rendering | ADR-007, ADR-009, ADR-011, ADR-012 | §§2–3, 4.8, 4.10, 7–8 | DM-030–032, DM-036; SP/EV/ENT/PM families | F-05, F-08, F-10, F-11 | Tile/CRS/version metadata, tenant-safe rendering, performance benchmark and display-profile evidence |
| DAT-017 | Ch. 6 — §6.1 | RBAC, RLS, MFA, password/session policies, audit and break-glass | ADR-005, ADR-006, ADR-011 | §§4.1, 4.9–4.10, 7–8 | DM-024–029; SEC/ENT families | F-01, F-06, F-10 | Principal/membership/scope, policy version, MFA/session controls, privileged-access and audit evidence |
| DAT-018 | Ch. 6 — §6.2 | Physical firewall, security validation and incident response plan | ADR-005, ADR-012 | §§2–3, 4.1, 8 | DM-024–029; SEC/PM families | F-01, F-11 | Threat model, firewall responsibility boundary, deployment configuration and security test evidence |
| DAT-019 | Ch. 6 — §6.3 | Secure WAN streaming, local cache fallback and encryption at rest | ADR-005, ADR-009, ADR-010, ADR-012 | §§2–3, 4.1, 4.10, 7–8 | DM-024–029, DM-036–039; SEC/EV/OS families | F-01, F-08, F-09, F-11 | Transport/cache/encryption policy, key custody, offline revocation and tenant-scoped access evidence |
| DAT-020 | Ch. 6 — §6.4 | Grafana-based monitoring and application telemetry | ADR-005, ADR-006, ADR-012 | §§2–3, 4.1, 4.9–4.10, 8 | DM-024–029, DM-035–036; SEC/TH/PM families | F-01, F-06, F-11 | Metrics schema, tenant-safe telemetry samples, freshness/retention and alert provenance |
| DAT-021 | Ch. 6 — §6.5–6.6 | Backup, retention, integrity checks, restore, RPO/RTO and PRA scope | ADR-006, ADR-009, ADR-012 | §§2–3, 4.9–4.10, 8 | DM-035–036; TH/EV/PM families | F-06, F-08, F-11 | Backup manifest, integrity checks, restore drill, retention/hold and measured RPO/RTO evidence |
| DAT-022 | Ch. 7 — §7.1–7.4 | Passive/active equipment inventory, internal optical equipment, patching plans, As-Built export | ADR-001, ADR-002, ADR-003, ADR-004, ADR-006, ADR-009 | §§4.2–4.7, 4.9–4.10 | ID-001–018; DM-006–023, DM-040–047; EV/TH families | F-01–F-04, F-06, F-08 | Asset/equipment identities, typed ports and optical paths, patching and accepted As-Built version/evidence |
| DAT-023 | Ch. 7 — §7.3 | High-resolution raster basemaps, local tile generation/indexing and Air-Gapped ingestion | ADR-007, ADR-008, ADR-009, ADR-012 | §§2–4, 4.8–4.10 | DM-030–036; SP/IM/EV/PM families | F-05, F-07, F-08, F-11 | Raster source/license, CRS/operation lineage, tile/index metadata and offline package integrity |
| DAT-024 | Ch. 8 — §8.1–8.2 | Network extension projects, schedules/Gantt, budgets and progress | ADR-004, ADR-006, ADR-008, ADR-011, ADR-012 | §§2–4, 4.6–4.9, 7–8 | DM-017–023, DM-029; TH/IM/ENT/PM families | F-04, F-06, F-07, F-10, F-11 | Project state, schedule/budget provenance, approval authority, versioned workflow and integration evidence |
| DAT-025 | Ch. 8 — §8.3 | Cable capacity, saturation alerts and demand forecasting | ADR-004, ADR-006, ADR-007, ADR-012 | §§2–4, 4.6–4.8, 4.9–4.10 | DM-019–023; TH/SP/PM families | F-04–F-06, F-11 | Capacity inputs/units, allocation state, measured-vs-forecast distinction, freshness and confidence evidence |
| DAT-026 | Ch. 8 — §8.4 | Connection/service request lifecycle and approval queue | ADR-004, ADR-005, ADR-006, ADR-008, ADR-011 | §§4.1, 4.6–4.7, 4.9–4.10, 7–8 | DM-017–018, DM-024–029; SEC/IM/ENT families | F-01, F-04, F-06, F-07, F-10 | Request lifecycle, tenant scope, approval separation, API contract and entitlement/authorization result |
| DAT-027 | Ch. 8 — §8.5 | Requirement coverage summary | ADR-001–ADR-012 (governance traceability) | §§2–8; owning ADR sections | Readiness-plan gates; all applicable scenario families | F-01–F-11 | Source-to-release mapping, owner/decision/version, approved scenario status and attributable acceptance evidence |
| DAT-028 | Ch. 9 — §9.1–9.2 | Executive dashboards, KPI definitions, periodic calculations and NOC views | ADR-004, ADR-005, ADR-006, ADR-007, ADR-009, ADR-011, ADR-012 | §§2–4, 4.1, 4.6–4.10, 7–8 | DM-022, DM-024–036; TH/SP/EV/ENT/PM families | F-01, F-04–F-06, F-08, F-10, F-11 | Versioned KPI definitions, input provenance, aggregation scope, tenant-safe calculations and reproducible outputs |
| DAT-029 | Ch. 9 — §9.3 | Incident heatmaps, risk factors, cache and hotspots | ADR-004, ADR-006, ADR-007, ADR-009, ADR-012 | §§2–4, 4.6–4.10 | DM-022, DM-030–036; TH/SP/EV/PM families | F-04–F-06, F-08, F-11 | Spatial method/resolution, risk-factor inputs, data sufficiency, bias, cache invalidation and lineage |
| DAT-030 | Ch. 9 — §9.4–9.5 | NOC dashboard and video-wall composition | ADR-005, ADR-006, ADR-009, ADR-011, ADR-012 | §§2–3, 4.1, 4.9–4.10, 7–8 | DM-024–029, DM-036; SEC/EV/ENT/PM families | F-01, F-06, F-08, F-10, F-11 | Tenant/customer scope, display layout config, data refresh, access control and performance evidence |

**Scope note:** this inventory covers all 30 normalized requirement rows in the DAT traceability matrix. The original customer-study Markdown remains immutable and is not edited. This mapping is a product-level interpretation; it does not promote customer-specific infrastructure, topology, named roles, performance targets, vendor choices, or deployment assumptions into universal product requirements.
