# AVERGEO Fiber — ADR-003 Validation Execution Plan

**Status:** Product-owner approved execution plan  
**Scope:** ADR-003 only — cable construction, fiber identity, physical endpoints, splicing, termination, connector mating, patching, passive optical paths, continuity history, and optical measurements.  
**Planning baseline:** Product-owner-approved scenarios DM-012–016 and DM-040–047. The product owner has approved this execution plan as the planning basis for that scope. DM-048 is a proposed extension and is excluded from the approved execution scope pending separate approval.  
**Implementation status:** Planning only. No code, database, migrations, runtime tests, or customer data are included or implied.

## 1. Purpose and boundaries

This plan defines how the approved ADR-003 domain scenarios will later be executed and evidenced. It does not select a programming language, database, test framework, or deployment architecture.

The work is deliberately split into:
1. **Preparation now:** define synthetic fixtures, execution order, observable assertions, evidence, and pass/fail rules.
2. **Execution later:** implement the smallest suitable domain-test harness after the product owner authorizes implementation and the relevant persistence/application design is approved.

Out of scope for this plan:
- Creating or changing a database schema.
- Writing application or test code.
- Running tests against production, customer, contractor, or jurisdiction-specific data.
- Treating a passing conceptual review as proof of runtime correctness.
- Closing ADR-003 before the required evidence is produced and reviewed.

## 2. Test principles

- Use synthetic identifiers and deterministic fixtures only.
- Test domain semantics independently of UI, API, database, and deployment technology.
- Each test must state its initial state, command/action, expected state, rejected side effects, and evidence.
- Negative tests must prove that rejected operations do not leave partial authoritative relationships.
- Historical tests must query at explicit effective-time points and distinguish current from historical connectivity.
- Compatibility decisions must identify the exact versioned profile/specification used.
- A test result must be reproducible from its fixture set, scenario version, profile versions, and execution record.
- Do not turn unspecified manufacturer/project acceptance limits into universal constants.

## 3. Synthetic fixture catalogue

Prepare one reusable, isolated fixture set with stable synthetic IDs:

| Fixture group | Required synthetic content | Purpose |
|---|---|---|
| Cable A | Tube-based cable, tubes, fibers, individually identified FiberEnds | DM-012 |
| Cable B | Cable with directly enumerated fibers and no tube level | DM-012 |
| Compatible fibers | Two or more compatible fibers with identifiable A/B ends | DM-013, DM-016 |
| Fiber identity metadata | One Fiber with stable Fiber/FiberEnd identities and versioned colour, number, ribbon position, sequence, and physical-position attributes | DM-048 — proposed extension, not approved for execution |
| Co-located fibers | FiberEnds sharing a synthetic location but with no connection relationship | DM-014 |
| Incompatible endpoints | Deliberately incompatible endpoint/specification pair | DM-015 |
| Closure and operation | Closure context and one SpliceOperation containing multiple pairwise Splices | DM-013, DM-047 |
| Termination and ODF | FiberTermination, ConnectorInterface, PassivePanelPort, and compatible MatedConnection | DM-040, DM-041 |
| Active equipment | EquipmentPort on a synthetic active device | DM-041 |
| Passive component | Splitter with versioned specification, typed ports, and defined Internal Optical Paths | DM-041, DM-045 |
| Patch cord | Identified cable/resource with two ends, two MatedConnections, and internal fiber continuity | DM-042, DM-044 |
| Connector profiles | Compatible and incompatible connector/interface combinations; one identified adapter | DM-043 |
| Historical relationships | Prior splice, closure/supersession event, replacement splice, effective times and actors | DM-016, DM-040 |
| Measurement records | OTDR/OLTS/continuity records whose existence is independent of connectivity | DM-046 |

All identifiers, locations, names, and measurements in these fixtures must be synthetic. Any numeric values used in a test must be explicitly fixture-specific or taken from a named versioned specification; they must not be represented as universal limits.

## 4. Scenario execution sequence

### Phase A — Construction and endpoint foundations

| Order | Scenario | Execution focus | Required proof |
|---|---|---|---|
| A1 | DM-012 | Instantiate tube-based and direct-fiber cable structures | Both structures valid; no mandatory tube in Cable B |
| A2 | DM-015 | Attempt an incompatible endpoint connection | Typed rejection; no authoritative relationship or partial write |
| A3 | DM-041 | Validate FiberTermination, ConnectorInterface, ODF PassivePanelPort, EquipmentPort, and PassiveComponentPort distinctions | Correct endpoint types and separate termination/mating records |
| A4 (proposed; approval pending) | DM-048 | Change Fiber identification attributes and resolve the Fiber and its two ends before/after | Fiber and FiberEnd identities remain stable; only versioned identification metadata changes |

### Phase B — Splicing and continuity

| Order | Scenario | Execution focus | Required proof |
|---|---|---|---|
| B1 | DM-013 | Trace through an explicitly recorded compatible Splice | Ordered trace crosses the Splice |
| B2 | DM-014 | Trace between co-located but unconnected FiberEnds | Trace stops; geometry/location creates no connection |
| B3 | DM-047 | Record ribbon mass-splicing as one operation with pairwise Splices | Each Splice has exactly two FiberEnds; invalid pairs are isolated |
| B4 | DM-016 | Replace a prior Splice at a defined effective time | Current and historical traces return different, correct paths |

### Phase C — Termination, mating, and patching

| Order | Scenario | Execution focus | Required proof |
|---|---|---|---|
| C1 | DM-040 | Attempt simultaneous active Splice and FiberTermination on one FiberEnd, then close/supersede the prior relationship and retry | First rejected; second accepted only after valid closure; history preserved |
| C2 | DM-043 | Test direct mating, incompatible mating, and mating through an identified adapter | Only profile-permitted combinations accepted |
| C3 | DM-042 | Record two MatedConnections and PatchConnection for an identified Patch Cord | Trace traverses each physical relationship and the cord's internal fiber once; grouping adds no duplicate edge |
| C4 | DM-044 | Add Cross-Connection grouping to an already represented physical realization | Physical graph and trace remain unchanged by grouping alone |

### Phase D — Passive optical paths and measurement evidence

| Order | Scenario | Execution focus | Required proof |
|---|---|---|---|
| D1 | DM-045 | Trace through a splitter using its versioned Internal Optical Paths | Only specified paths are traversed; no synthetic Splice is invented |
| D2 | DM-046 | Attach OTDR/OLTS/continuity measurement while physical continuity is absent | Measurement is retained as evidence; graph and disconnected trace remain unchanged |

## 5. Required assertions by scenario

For every scenario, record the following where applicable:

- **Identity:** referenced Cable, Fiber, FiberEnd, ConnectionPoint, port, component, and relationship identities are stable and unambiguous; changing Fiber colour, number, ribbon position, sequence, or physical-position metadata does not create a new Fiber identity.
- **Typing:** endpoint kinds are explicit and valid; ODF/patch-panel ports are not silently treated as active equipment ports.
- **Cardinality:** each Splice connects exactly two compatible FiberEnds; a SpliceOperation groups pairwise Splices rather than becoming an n-ary connection.
- **Exclusivity:** a FiberEnd cannot simultaneously have an active Splice and active FiberTermination.
- **Compatibility:** connector, adapter, splice, fiber, and component rules are evaluated against an identified profile/specification version.
- **Continuity:** traces traverse only explicit physical relationships and valid passive Internal Optical Paths.
- **No inference:** co-location, geometry, shared cable membership, grouping records, or measurement results do not create continuity.
- **No duplication:** PatchConnection and Cross-Connection grouping records do not add a second physical edge to the trace graph.
- **History:** closure, supersession, replacement, actor, reason, and effective-time provenance remain reconstructable.
- **Atomic rejection:** rejected operations leave authoritative connectivity unchanged.
- **Evidence:** every result can be tied to scenario ID, fixture version, profile/specification version, execution time, and outcome.

## 6. Evidence package for each executed scenario

Each eventual execution record must include:

1. Scenario ID and scenario catalogue version.
2. Fixture-set identifier and synthetic data manifest.
3. Relevant domain/profile/specification versions.
4. Initial-state summary.
5. Action/command and input.
6. Expected result and actual result.
7. Assertions passed/failed, including checks for unintended side effects.
8. Relevant relationship identities and trace output.
9. Historical timestamps and actor/provenance where applicable.
10. Execution environment and test-run identifier.
11. Reviewer decision and any defect/reference.

Evidence may be a structured test report plus focused trace/relationship snapshots. Screenshots alone are insufficient to prove domain invariants or absence of duplicate relationships.

## 7. Pass, fail, and blocked criteria

- **PASS:** all expected outcomes and invariants hold, with reproducible evidence.
- **FAIL:** an expected invariant is violated, a prohibited relationship is accepted, or a rejected operation changes authoritative state.
- **BLOCKED:** a required domain rule, compatibility profile, specification, or fixture definition is not yet sufficiently determined to execute the scenario without inventing behavior.
- **NOT RUN:** no execution has been performed. Planning or document review must never be labelled PASS.

A failure must identify the violated invariant and affected scenario. A blocked case must identify the missing decision or source specification. Fixes must preserve historical records and must not weaken core invariants merely to make a test pass.

## 8. Completion gates

### Gate 1 — Planning readiness (this stage)
- Approved scenarios are mapped to the execution sequence.
- Synthetic fixture groups and required assertions are defined.
- Evidence and outcome rules are explicit.
- No implementation or runtime execution is claimed.

### Gate 2 — Implementation authorization
Requires separate product-owner authorization to select the test harness and implement executable tests. This gate does not authorize database creation unless explicitly included in that later approval.

### Gate 3 — Scenario execution
- Execute the approved scenarios DM-012–016 and DM-040–047. Add DM-048 only after separate explicit product-owner approval.
- Preserve run reports and reproducible fixtures.
- Resolve or explicitly disposition every FAIL and BLOCKED item.
- Re-run affected scenarios after corrections.

### Gate 4 — ADR-003 closure review
ADR-003 may be proposed for closure only after:
- All required scenarios have acceptable execution evidence.
- No unresolved critical failure remains.
- Any deferred/blocked behavior is explicitly documented with rationale and owner.
- The product owner reviews the evidence and approves closure.

## 9. Current status

**Planning baseline:** approved by the product owner. Approval covers the preparation, sequencing, fixtures, assertions, and evidence approach only.  
**Scenario approval:** conceptual approval recorded for DM-012–016 and DM-040–047 only. DM-048 remains a proposed extension.  
**Execution:** NOT RUN.  
**Implementation:** not authorized by this plan.  
**Database/schema:** none created or specified here.  
**ADR-003:** remains Open pending execution evidence and product-owner closure approval.
