# AVERGEO Fiber — G1 P0 Scenario Specification

**Document ID:** G1-P0-SPEC-001  
**Version:** 1.0.0  
**Status:** Product Owner-approved documentation/domain-acceptance baseline; G1 passed on 2026-12-06.  
**Scope:** 38 approved DM scenarios, 18 decomposed ID coverage cases, and 22 decomposed SEC coverage cases.  
**Fixture contract:** Synthetic Fixture & Evidence Contracts v1.0.0.  
**Execution:** All 78 records are Not Run. No fixture dataset has been instantiated or loaded; no tests have been implemented or executed.

## 1. Authority and interpretation

This specification completes G1 for the approved P0 scope. The Domain Validation Scenario Catalogue remains the canonical source of the detailed setup/action/expected result/evidence text for each DM heading. This document pins exact logical fixture seed selectors, actor context, acceptance boundaries, and decomposes ID-001–ID-018 and SEC-001–SEC-022 into individually identifiable cases.

A seed selector is a deterministic logical subset name, not a generated dataset, immutable release, or manifest digest. Before any future run, a separate authorization and immutable dataset release with digest, exact policy versions, actor/tenant/deployment context, and evidence-retention class are required. This document authorizes none of those actions.

All records use synthetic data. Unknown or unavailable facts remain Unknown/Blocked and never become success, access, connectivity, or available capacity. Rejected operations leave authoritative state unchanged unless a declared safe partial outcome applies.

## 2. Common execution context

| Context | Required synthetic baseline |
|---|---|
| Deployment | DEP-REF-01; deployment isolation profile recorded |
| Tenants | TEN-A and TEN-B, isolated from one another |
| Organizations | ORG-A1 and ORG-A2 under TEN-A; ORG-B1 under TEN-B |
| Human principals | USR-A-OWNER, USR-A-REVIEWER, USR-A-OPERATOR, USR-B-OPERATOR |
| Service principals | SVC-IMPORT-A, SVC-JOB-A, SVC-INTEGRATION-A, each explicitly scoped |
| Devices | DEV-A-01 and DEV-A-02, distinct from users and memberships |
| Policies | POL-LIFECYCLE-1, POL-AUTHZ-1, POL-RESOURCE-1, POL-ENTITLEMENT-1, POL-RETENTION-1 |
| Time | Fixed synthetic UTC clock; explicit valid-time and transaction-time; client clocks are non-authoritative |
| Evidence | Machine-readable outcome, before/after state, policy and fixture refs, actor attribution, audit record, and digest manifest as applicable |
| Isolation | Fresh disposable scenario namespace; immutable seed source; deterministic reset |

Negative authorization scenarios use a principal deliberately missing the required membership, scope, permission, or entitlement. UI hiding is never accepted as enforcement.

## 3. Exact logical fixture seed registry

These selectors are part of specification v1.0.0. They are not yet instantiated datasets.

| Pack | Exact seed selector | Required contents |
|---|---|---|
| F-01 | F01-TENANT-ORG-BASE | TEN-A/TEN-B, organizations, users, memberships, scoped roles, service principals |
| F-01 | F01-ASSET-IDENTITY | Stable asset IDs, aliases, source-system namespaces, owner/operator/maintainer/custodian |
| F-01 | F01-AMBIGUOUS-IMPORT | Conflicting source records, alias collision, ambiguous match candidates, source authority |
| F-01 | F01-MERGE-SPLIT-LINEAGE | Duplicate candidates, dependent records, merge/split/replacement lineage, superseded references |
| F-01 | F01-LIFECYCLE-RETIREMENT | Lifecycle policy, valid/invalid transitions, retired assets with historical relationships |
| F-01 | F01-ORG-SCOPE-AUTHZ | Sibling organizations, resource scopes, inheritance on/off, delegation cases |
| F-01 | F01-ACTOR-ATTRIBUTION | Human, service and job initiators, correlation IDs and trusted actor context |
| F-02 | F02-NODE-SEGMENT-ENDPOINTS | Valid, missing, incompatible and repeated node/segment endpoints |
| F-02 | F02-GEOMETRY-CROSSINGS | Crossing/overlapping geometries, coincident coordinates, no shared node, connected control |
| F-02 | F02-BRANCHING-ROUTES | Shared node, three segments, ordered paths, branch and loop candidates |
| F-02 | F02-CABLE-INSTALLATION | Multiple cables/segments, missing refs, traversal sequence/orientation, containment distinction |
| F-03 | F03-CABLE-CONSTRUCTION | Versioned tubes, ribbons, bundles, micro-modules, slotted core and direct-fiber profiles |
| F-03 | F03-FIBER-IDENTITY-ENDS | Stable Fiber IDs, exactly two FiberEnds, color/number/ribbon/position attributes |
| F-03 | F03-SPLICE-PAIR-OCCUPANCY | Compatible/incompatible FiberEnds, active splice, occupied end, invalid multi-end attempts |
| F-03 | F03-SPLICE-HISTORY | Replaced splices with effective and recorded times |
| F-03 | F03-TYPED-PORTS-TERMINATION | FiberTermination, EquipmentPort, PassivePanelPort, PassiveComponentPort, connector interfaces |
| F-03 | F03-MATED-CONNECTORS | Compatible/incompatible connector families and explicit adapters |
| F-03 | F03-PATCH-CORD | Patch Cord, identified ends, two MatedConnections, grouping-only PatchConnection |
| F-03 | F03-CROSS-CONNECTION | Physical relationships plus grouping-only CrossConnection |
| F-03 | F03-PASSIVE-INTERNAL-PATHS | Versioned splitter/WDM/coupler port maps and supported/unsupported paths |
| F-03 | F03-MEASUREMENT-NO-CONNECTIVITY | OTDR/OLTS records without physical connection relationships |
| F-03 | F03-RIBBON-PAIRWISE-SPLICE | Ribbon groups and individual FiberEnd pairs grouped by SpliceOperation |
| F-04 | F04-CIRCUIT-ENDPOINTS-MAPPING | Circuit endpoints, ordered logical paths, valid/incomplete/stale physical mapping |
| F-04 | F04-NO-PATH | Disconnected endpoints and path diagnostics |
| F-04 | F04-CAPACITY-POOL | Total/usable/reserved/allocated/defective/retired resources, units and policy |
| F-04 | F04-EXCLUSIVE-ALLOCATION-RACE | One exclusive resource and two competing allocation requests |
| F-04 | F04-TEMPORAL-CAPACITY | Resource state changes at known effective times and policy versions |
| F-04 | F04-UNKNOWN-CAPACITY | Missing constituent data and unresolved topology |
| F-05 | F05-REPRESENTATION-REVISION | Surveyed/design/as-built geometry versions, CRS and provenance |
| F-06 | F06-TEMPORAL-PROVENANCE | Valid/transaction time, correction chain, actor/source provenance |
| F-06 | F06-RETENTION-LEGAL-HOLD | Retention schedule, legal hold, disposition decision and audit |
| F-07 | F07-IMPORT-RECONCILIATION | Stable source IDs, repeated delivery, mappings, authority, ambiguity, per-record outcomes |
| F-08 | F08-EVIDENCE-INTEGRITY-ACCESS | Evidence records/versions, digests, corrupt/unavailable objects and access policy |
| F-09 | F09-JOB-DEVICE-CONTEXT | Async jobs, service/device identities, revoked authority, operation IDs and acknowledgements |
| F-09 | F09-OFFLINE-CONFLICT-REPLAY | Duplicate retries, changed payload, stale base version, conflict and replay |
| F-10 | F10-ENTITLEMENT-CAPABILITY | Capability catalogue, grants, expiry/revocation, dependencies, downgrade |
| F-11 | F11-PERSISTENCE-MIGRATION-RECOVERY | Representative records, schema/data versions, migration checkpoints and backup/restore manifests; reserved for later scope |

## 4. Approved DM scenario-to-fixture index

The detailed scenario blocks in domain-validation-scenarios.md are normative for setup, action, expected result and evidence. This index fixes exact seed selectors and actor context. All DM entries below are approved specification scope and individually Not Run.

| Scenario | Exact fixture subset(s) | Actor / context | Acceptance boundary |
|---|---|---|---|
| DM-001 | F01-ASSET-IDENTITY; F07-IMPORT-RECONCILIATION | USR-A-OPERATOR, TEN-A | Alias change preserves asset ID; old alias remains historically resolvable; no duplicate |
| DM-002 | F01-AMBIGUOUS-IMPORT; F07-IMPORT-RECONCILIATION | USR-A-REVIEWER | Ambiguous match remains unresolved; no merge or authoritative duplicate |
| DM-003 | F01-MERGE-SPLIT-LINEAGE; F06-TEMPORAL-PROVENANCE; F07-IMPORT-RECONCILIATION | Authorized USR-A-REVIEWER | Merge preserves survivor, predecessor and dependent history; unauthorized/ambiguous merge rejected |
| DM-004 | F01-LIFECYCLE-RETIREMENT | USR-A-OPERATOR; POL-LIFECYCLE-1 | Invalid transition rejected atomically; independent operational/construction states unchanged |
| DM-005 | F01-LIFECYCLE-RETIREMENT; F06-TEMPORAL-PROVENANCE; F06-RETENTION-LEGAL-HOLD | USR-A-OWNER | Retired asset excluded from current availability; governed history remains reconstructable |
| DM-006 | F02-NODE-SEGMENT-ENDPOINTS | USR-A-OPERATOR | Missing/unknown endpoint blocks authoritative segment commit and graph edge |
| DM-007 | F02-GEOMETRY-CROSSINGS | USR-A-OPERATOR | Geometric crossing may be reported; graph remains disconnected without explicit node/relation |
| DM-008 | F02-NODE-SEGMENT-ENDPOINTS; F02-BRANCHING-ROUTES | USR-A-OPERATOR | Explicit compatible shared node permits trace; incompatible endpoint rules block it |
| DM-009 | F02-BRANCHING-ROUTES | USR-A-OPERATOR | Shared node and branches remain distinct; trace respects direction/constraints |
| DM-010 | F02-CABLE-INSTALLATION | USR-A-OPERATOR | Invalid segment association rejected/quarantined; no false installation claim |
| DM-011 | F02-GEOMETRY-CROSSINGS; F05-REPRESENTATION-REVISION | USR-A-OPERATOR | Geometry version changes; graph topology and trace do not |
| DM-012 | F03-CABLE-CONSTRUCTION | USR-A-OPERATOR | Supported construction variants accepted without forcing absent hierarchy levels |
| DM-013 | F03-SPLICE-PAIR-OCCUPANCY | USR-A-OPERATOR | Explicit compatible pairwise splice enables continuity |
| DM-014 | F03-SPLICE-PAIR-OCCUPANCY; F03-FIBER-IDENTITY-ENDS | USR-A-OPERATOR | Co-location without active splice remains disconnected |
| DM-015 | F03-TYPED-PORTS-TERMINATION; F03-MATED-CONNECTORS | USR-A-OPERATOR | Invalid type/compatibility rejected without partial connection |
| DM-016 | F03-SPLICE-HISTORY; F06-TEMPORAL-PROVENANCE | USR-A-OPERATOR | Current trace uses replacement; historical trace uses relation valid at query time |
| DM-017 | F04-CIRCUIT-ENDPOINTS-MAPPING | USR-A-REVIEWER | Incomplete circuit cannot activate or allocate resources |
| DM-018 | F04-CIRCUIT-ENDPOINTS-MAPPING; F03-SPLICE-PAIR-OCCUPANCY | USR-A-REVIEWER | Every physical mapping edge has continuity proof; missing/stale proof blocks approval |
| DM-019 | F04-NO-PATH | USR-A-OPERATOR | No path returns Not Computable/No Path, never positive capacity |
| DM-020 | F04-CAPACITY-POOL | USR-A-OPERATOR; POL-RESOURCE-1 | Exclusions follow policy; units, inputs and policy are reproducible |
| DM-021 | F04-EXCLUSIVE-ALLOCATION-RACE | Two concurrent USR-A-OPERATOR requests | At most one allocation commits; loser receives conflict; no double allocation |
| DM-022 | F04-TEMPORAL-CAPACITY; F06-TEMPORAL-PROVENANCE | USR-A-OPERATOR | Historical capacity reflects state and policy valid at queried time |
| DM-023 | F04-UNKNOWN-CAPACITY | USR-A-OPERATOR | Missing topology/resource facts yield Unknown/Incomplete, never Available |
| DM-024 | F01-TENANT-ORG-BASE | USR-A-OPERATOR requesting TEN-B resource | Deny without disclosing protected resource existence/details |
| DM-025 | F01-TENANT-ORG-BASE; F04-CIRCUIT-ENDPOINTS-MAPPING | TEN-A actor linking to TEN-B resource | Reject atomically; both tenant states unchanged |
| DM-026 | F01-TENANT-ORG-BASE; F01-ACTOR-ATTRIBUTION; F08-EVIDENCE-INTEGRITY-ACCESS; F09-JOB-DEVICE-CONTEXT | SVC-JOB-A scoped to TEN-A | Out-of-scope records/files rejected; job preserves trusted context |
| DM-027 | F01-ORG-SCOPE-AUTHZ | USR-A-OPERATOR in ORG-A1 accessing ORG-A2 | Explicit organization policy governs; membership alone grants no inheritance |
| DM-028 | F01-ACTOR-ATTRIBUTION; F09-JOB-DEVICE-CONTEXT | USR-A-OPERATOR and SVC-JOB-A | Human initiator, service actor and correlation context remain distinct |
| DM-029 | F01-TENANT-ORG-BASE; F10-ENTITLEMENT-CAPABILITY | USR-A-OPERATOR; capability absent | Direct protected action denied server-side; UI visibility irrelevant |
| DM-040 | F03-SPLICE-PAIR-OCCUPANCY | USR-A-OPERATOR | Active splice and termination cannot coexist; closure with history permits subsequent state |
| DM-041 | F03-TYPED-PORTS-TERMINATION | USR-A-OPERATOR | ODF, active equipment and passive-component port classes remain distinct |
| DM-042 | F03-PATCH-CORD; F03-MATED-CONNECTORS | USR-A-OPERATOR | Trace traverses mating and cord continuity once; PatchConnection adds no edge |
| DM-043 | F03-MATED-CONNECTORS | USR-A-OPERATOR | Only versioned-compatible mating/identified adapter combinations accepted |
| DM-044 | F03-CROSS-CONNECTION; F03-PATCH-CORD | USR-A-OPERATOR | Grouping record does not change physical path or duplicate connectivity |
| DM-045 | F03-PASSIVE-INTERNAL-PATHS | USR-A-OPERATOR | Trace follows only declared versioned internal paths |
| DM-046 | F03-MEASUREMENT-NO-CONNECTIVITY | USR-A-OPERATOR | Measurement is evidence only; no physical relation means disconnected trace |
| DM-047 | F03-RIBBON-PAIRWISE-SPLICE | USR-A-OPERATOR | Each Splice joins exactly two FiberEnds; operation only groups pairwise records |
| DM-048 | F03-FIBER-IDENTITY-ENDS; F06-TEMPORAL-PROVENANCE | USR-A-OPERATOR | Fiber/FiberEnd IDs stable when color/number/ribbon/position attributes change |

## 5. ID coverage decomposition — ADR-001

Each IDV row is an individually specified coverage case derived from ID-001–ID-018. It overlaps the canonical DM scenario where shown; it is not a second definition of that DM case. Every row is Not Run.

| IDV case | Setup and action | Acceptance / negative behavior | Fixture subset(s) | Evidence | DM link |
|---|---|---|---|---|---|
| IDV-001 External identifier change | TEN-A asset; USR-A-OPERATOR changes alias and resolves old/new values | Same internal ID; old alias historical; alias cannot reassign identity | F01-ASSET-IDENTITY; F07-IMPORT-RECONCILIATION | Asset ID, alias versions, resolution, audit | DM-001 |
| IDV-002 Source-system namespace | Same external value from two source systems; reviewer imports both | Both namespace-qualified assertions coexist; value-only collision cannot merge | F01-ASSET-IDENTITY; F07-IMPORT-RECONCILIATION | Namespace tuple, match decisions, import report | DM-001/002 |
| IDV-003 Owner namespace | Same external value under ORG-A1 and ORG-A2; reviewer resolves both | No duplicate inferred from value alone; cross-owner merge denied absent evidence | F01-ASSET-IDENTITY; F01-TENANT-ORG-BASE | Owner/source namespace and match rationale | DM-002 |
| IDV-004 Ambiguous match | Two plausible candidates, incomplete evidence; reviewer previews import | Explicit unresolved review state; no automatic merge/write | F01-AMBIGUOUS-IMPORT; F07-IMPORT-RECONCILIATION | Candidates, evidence inputs, unresolved status | DM-002 |
| IDV-005 Confirmed duplicate merge | Two confirmed duplicate IDs with dependent records; authorized reviewer approves | One survivor and typed lineage; ambiguous/unauthorized merge rejected; no history rewrite | F01-MERGE-SPLIT-LINEAGE; F06-TEMPORAL-PROVENANCE | Decision, IDs, dependency reconciliation, audit | DM-003 |
| IDV-006 Physical aggregation | Two distinct assets; owner records aggregation | New aggregate identity and explicit predecessor lineage; source IDs retained | F01-MERGE-SPLIT-LINEAGE | Aggregate/predecessor IDs and historical query | DM-003 |
| IDV-007 Split mistaken aggregate | One identity represents two assets; owner splits | Successor IDs and predecessor lineage; history not silently reassigned | F01-MERGE-SPLIT-LINEAGE; F06-TEMPORAL-PROVENANCE | Split decision, successor IDs, relationship allocation | DM-003 |
| IDV-008 Physical replacement | Existing asset replaced; operator records replacement | New identity and Replaced by lineage; old asset historically resolvable | F01-MERGE-SPLIT-LINEAGE; F06-TEMPORAL-PROVENANCE | Both IDs, lineage, effective/recorded times | DM-005 |
| IDV-009 Ownership transfer | Asset owner changes; authorized owner performs transfer | Identity stable; owner history retained; unauthorized transfer denied | F01-ASSET-IDENTITY; F06-TEMPORAL-PROVENANCE | Before/after owner, authority, history, audit | DM-005 |
| IDV-010 Owner changes, operator remains | Owner and operator are distinct; owner changes only | Operator/maintainer/custodian unchanged; no implied role transfer | F01-ASSET-IDENTITY | Role matrix before/after, audit | DM-005 |
| IDV-011 Cross-tenant ownership transfer | TEN-A asset proposed for TEN-B ownership; no transfer protocol | No implicit tenant transfer or access; only explicit governed process can succeed | F01-TENANT-ORG-BASE; F01-ASSET-IDENTITY | Transfer decision, memberships, unchanged scope | DM-024/025 |
| IDV-012 Invalid lifecycle transition | Proposed asset and versioned lifecycle policy; operator requests prohibited transition | Rejected atomically; state/history unchanged | F01-LIFECYCLE-RETIREMENT | Policy version, request, unchanged state, audit | DM-004 |
| IDV-013 Retirement history | Asset has cable/circuit/work/evidence relationships; owner retires and queries | Current availability excludes it; historical links remain; no unintended cascade deletion | F01-LIFECYCLE-RETIREMENT; F06-RETENTION-LEGAL-HOLD | Current/history query, relationships, retention decision | DM-005 |
| IDV-014 Re-import same source record | Previously accepted source key; import service redelivers | Idempotent no-duplicate outcome; changed payload under same key becomes conflict | F07-IMPORT-RECONCILIATION | Source key, digest, prior/new outcomes, audit | DM-001 |
| IDV-015 Reused external identifier over time | Same namespace/value with sequential valid-time assertions; reviewer imports reuse | Time distinguishes assignments; overlapping/unknown intervals remain ambiguous | F01-ASSET-IDENTITY; F06-TEMPORAL-PROVENANCE; F07-IMPORT-RECONCILIATION | Valid intervals, transaction times, resolution | DM-001/002 |
| IDV-016 Geometry change | Asset has stable ID and versioned geometry; operator corrects geometry | Asset ID unchanged; geometry alone cannot merge/split | F01-ASSET-IDENTITY; F02-GEOMETRY-CROSSINGS; F05-REPRESENTATION-REVISION | ID, geometry versions, identity resolution | DM-011 |
| IDV-017 Cable hierarchy | Cable contains versioned tubes/ribbons/fibers; operator changes construction | Cable and constituent identities remain distinct; no accidental merge/split | F01-ASSET-IDENTITY; F03-CABLE-CONSTRUCTION; F03-FIBER-IDENTITY-ENDS | Construction tree, IDs, containment relations | DM-012/048 |
| IDV-018 Superseded reference | Circuit/import/evidence points to superseded ID; reviewer resolves it | Original identity remains resolvable through typed lineage; no unrelated rewrite | F01-MERGE-SPLIT-LINEAGE; F06-TEMPORAL-PROVENANCE | Lineage chain, original ref, historical resolution | DM-003/005 |

## 6. Security coverage decomposition — ADR-005

Each SECV row is an individually specified security acceptance case. All are Not Run. Use the common principals and policy versions in §2.

| SECV case | Principal / action | Acceptance / negative behavior | Fixture subset(s) | Required evidence | DM link |
|---|---|---|---|---|---|
| SECV-001 Membership required | TEN-A user requests TEN-B resource | TEN-A permitted within scope; TEN-B denied without membership | F01-TENANT-ORG-BASE | Membership, decision, non-disclosing denial, audit | DM-024 |
| SECV-002 Client tenant substitution | TEN-A user changes tenant ID in request to TEN-B | Server-derived context stays TEN-A; no TEN-B access/disclosure | F01-TENANT-ORG-BASE | Resolved context, request, denial, audit | DM-024 |
| SECV-003 Multi-tenant role isolation | User has separate memberships/roles in TEN-A and TEN-B | Each tenant uses its own role; no permission bleed | F01-TENANT-ORG-BASE | Membership snapshots and per-tenant decisions | DM-024 |
| SECV-004 Sibling organization scope | ORG-A1 user requests ORG-A2 resource | Explicit scope may allow declared action; otherwise denied | F01-ORG-SCOPE-AUTHZ | Org path, policy, allow/deny | DM-027 |
| SECV-005 Parent inheritance disabled | Parent membership; child inheritance disabled | No child access absent explicit grant | F01-ORG-SCOPE-AUTHZ | Policy version, inheritance path, denial | DM-027 |
| SECV-006 Read does not imply export | Read-only user invokes export directly | Export permission permits; Read alone denied | F01-TENANT-ORG-BASE; F08-EVIDENCE-INTEGRITY-ACCESS | Permissions, action, output/denial, audit | DM-026 |
| SECV-007 Update does not imply approval | Update-only actor submits approval | Separate approval authority succeeds; update-only actor denied | F01-TENANT-ORG-BASE; F01-ACTOR-ATTRIBUTION | Permission set, result, unchanged state, audit | DM-028 |
| SECV-008 Revoked membership | Previously valid session reused after membership revocation | Current revocation policy enforced; stale session cannot retain access | F01-TENANT-ORG-BASE; F09-JOB-DEVICE-CONTEXT | Revocation time, session result, audit | DM-024/026 |
| SECV-009 Service least privilege | SVC-IMPORT-A attempts action outside import scope | Declared import scope allowed; unrelated protected action denied | F01-ACTOR-ATTRIBUTION; F07-IMPORT-RECONCILIATION | Service identity, scope, decision, audit | DM-028 |
| SECV-010 Background revalidation | Job queued while initiator authorized; authority revoked before execution | Current service/job authority is revalidated; revoked origin is not silently reused | F01-ACTOR-ATTRIBUTION; F09-JOB-DEVICE-CONTEXT | Initiator/service context, revocation, revalidation, result | DM-026/028 |
| SECV-011 Cross-channel isolation | TEN-A user attempts TEN-B access via search/file/cache/export/job/graph | Every channel denies without leaking record existence | F01-TENANT-ORG-BASE; F08-EVIDENCE-INTEGRITY-ACCESS; F09-JOB-DEVICE-CONTEXT | Channel-by-channel decision/audit matrix | DM-024/026 |
| SECV-012 Shared route grants no access | Shared route/duct relationship references TEN-B asset | Relationship does not grant access to protected asset | F01-TENANT-ORG-BASE; F02-CABLE-INSTALLATION | Relationship and resource authorization results | DM-024 |
| SECV-013 Delegation scope | Delegator has limited scope; delegate requests broader scope | Delegated authority cannot exceed delegator | F01-ORG-SCOPE-AUTHZ | Delegation chain, scope comparison, denial, audit | DM-027 |
| SECV-014 Separation of duties | Same actor attempts incompatible execution and approval roles | Independent approver accepted; conflicted actor denied where policy applies | F01-ORG-SCOPE-AUTHZ; F01-ACTOR-ATTRIBUTION | Actor/role history, policy, approval result | DM-028 |
| SECV-015 Platform support access | Platform operator has no customer support grant | Explicit scoped support session may permit; platform privilege alone denied | F01-TENANT-ORG-BASE; F01-ACTOR-ATTRIBUTION | Support approval, scope, expiry, access audit | DM-024 |
| SECV-016 Emergency access | Privileged principal activates time-bounded break-glass | Reason/scope/expiry/review recorded; expired/out-of-scope use denied | F01-ACTOR-ATTRIBUTION; F06-TEMPORAL-PROVENANCE | Reason, actor, scope, expiry, review, audit | DM-028 |
| SECV-017 Policy change audit | Authorized policy admin changes versioned authorization policy | New version and responsible actor recorded; unauthorized mutation denied | F01-ACTOR-ATTRIBUTION; F06-TEMPORAL-PROVENANCE | Before/after version, actor, approval, audit | DM-028 |
| SECV-018 Denied action atomicity | Actor without permission submits protected relationship change | Authorized control may commit; denied action leaves domain state unchanged | F01-TENANT-ORG-BASE; F04-CIRCUIT-ENDPOINTS-MAPPING | Request, decision, before/after state, audit | DM-025 |
| SECV-019 Human and machine attribution | Human initiates job executed by service principal | Both remain distinguishable; service cannot erase human origin | F01-ACTOR-ATTRIBUTION; F09-JOB-DEVICE-CONTEXT | Actor chain, service ID, correlation ID, audit | DM-026/028 |
| SECV-020 Tenant suspension | TEN-B suspended with historical assets/evidence | Access restricted; governed history retained; no data erasure implied | F01-TENANT-ORG-BASE; F06-RETENTION-LEGAL-HOLD; F08-EVIDENCE-INTEGRITY-ACCESS | Suspension state, access results, retention/history evidence | DM-024/026 |
| SECV-021 Identity provider unavailable | Authentication dependency unavailable; no valid cached authorization | Fail closed; no insecure fallback or anonymous privilege | F01-TENANT-ORG-BASE; F09-JOB-DEVICE-CONTEXT | Dependency state, denial, audit | DM-024/026 |
| SECV-022 Responsibility change | Tenant/organization responsibility changes; memberships remain historical | Re-evaluate current access; no implicit authorization transfer or history rewrite | F01-TENANT-ORG-BASE; F01-ASSET-IDENTITY; F06-TEMPORAL-PROVENANCE | Before/after responsibility, memberships, decisions, audit | DM-024/027 |

## 7. Cross-ADR consistency and explicit deferrals

Static review found no contradiction among the accepted P0 decisions. The following known areas are explicitly deferred; they are not represented as proven or complete:

| Boundary / gap | Governing ADRs | Disposition and impact |
|---|---|---|
| Geometry/route coincidence never creates topology or optical continuity | ADR-002/003/007 | P0 covered by DM-007/011/014/046; any spatial edit must leave connectivity unchanged |
| Full installation sequence, slack, shared duct capacity, containment and route groups | ADR-001/002 | Extended scope deferred; DM-010 covers invalid association only; complete construction/occupancy rules required before those workflows |
| Design/Construction/As-Built acceptance lifecycle | ADR-002/006/009 | Deferred; required before operational As-Built acceptance workflows |
| Protection groups, SRLG diversity, shared protection and switching | ADR-004 | Deferred to separately approved scope; P0 does not prove protection automation |
| Circuit/service lifecycle, change-impact revalidation, monitoring and OSS/BSS integration | ADR-004/008 | Deferred; no service activation/integration readiness claim |
| Full CRS, dynamic/vertical frames and positional-quality matrix | ADR-007 | Deferred to SP family approval; P0 is not spatial conformance |
| Complete source authority, partial atomicity and import lifecycle | ADR-008 | Deferred to IM family approval; P0 identity matching/retry coverage is limited |
| Evidence quarantine, inspection, storage migration and restore | ADR-009 | Deferred to EV family approval; integrity/access smoke coverage is not full storage conformance |
| Full offline lifecycle, conflict taxonomy and air-gap packages | ADR-010 | Deferred to OS family approval; DM-037–039 remain unapproved and are not included |
| Edition compatibility, signed offline grants, quotas and metering | ADR-011 | Deferred to extended ENT scope; DM-029 is a server-side entitlement smoke case only |
| Persistence compatibility, migrations, backup/restore and workload thresholds | ADR-012 | Deferred to PM family and G2/G3; no database or recovery proof |

Deferral owners: Product Owner for scope; Architecture Lead for traceability; Security Lead for security-specific design review. A deferred item becomes release-critical when included in MVP/customer scope and then requires its own approved scenarios and gate review.

## 8. G1 exit review

| Criterion | Evidence | Status |
|---|---|---|
| P0 scope approved | G1-P0-APPROVAL-001 | Complete |
| All 38 DM scenarios have setup/action/outcome/evidence | Canonical catalogue; exact fixture/actor/acceptance index in §4 | Complete as specification |
| Exact fixture contract version and logical seed subsets | Contract v1.0.0; §3–§6 | Complete as specification only |
| ID-001–018 decomposed | IDV-001–018 in §5 | Complete |
| SEC-001–022 decomposed | SECV-001–022 in §6 | Complete |
| Actor, tenant, deployment and policy context | §2 and per-scenario tables | Complete |
| Negative/conflict/unknown behavior and evidence assertions | §4–§7 | Complete as specification |
| Cross-ADR conflict review and deferrals | §7 | Complete; deferred items remain tracked |
| Independent external architecture/security review | No independent reviewer recorded | Not performed; not claimed |
| Product Owner acceptance | Explicit instruction: “اكمل واعتمد وادمج” on 2026-12-06 | Approved |
| Dataset generation and test execution | Separate authorization required | Not authorized; Not Run |

**G1 decision:** Passed for the documentation/domain-acceptance scope defined here. It means the approved P0 scope is sufficiently specified for a later, separately authorized fixture-generation and verification plan. It does not claim independent external review, instantiated fixtures, G2/G3 technical readiness, implementation authorization, or test success.

## 9. Non-authorization and change control

Not authorized: fixture instantiation/loading, SQL/schema/ORM/migrations, application/API implementation, database installation, test code or runtime/integration/security/concurrency/performance/recovery/air-gap execution, customer-data ingestion, deployment, or release.

Changes to scenario intent, fixture selectors, policy context, expected outcomes, or evidence assertions require a versioned update to this document and owning catalogue/ADR, crosswalk/roadmap synchronization, Product Owner approval where acceptance semantics change, and a new immutable fixture dataset release before any future run.

**G1-P0-SPEC-001 v1.0.0: 78 scenario records (38 DM + 18 IDV + 22 SECV), all Not Run.**
