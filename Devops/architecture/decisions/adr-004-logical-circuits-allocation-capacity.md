# AVERGEO Fiber — ADR-004: Logical Circuits, Resource Allocation and Capacity

**Status:** Accepted at the architectural-design level; implementation validation deferred.  
**Priority:** P0  
**Branch:** `foundation/technical-baseline`  
**Decision owner:** Product owner  
**Decision record scope:** Logical circuits, services, physical-resource mapping, allocation, capacity, protection, lifecycle, change impact, monitoring, external integration, audit, and data integrity.

## 1. Context

AVERGEO Fiber must represent how logical connectivity and customer-facing services use physical network resources without confusing logical intent with physical continuity, inventory with service state, or theoretical capacity with allocatable capacity and measured utilization.

The product must support multiple network technologies and deployment profiles. It must therefore preserve a stable domain core while allowing technology-specific policies, profiles, workflows, and integrations. The model must remain compatible with the physical connectivity concepts governed by ADR-003 and the graph, route, and installation semantics governed by ADR-002.

This ADR records twelve architectural decisions explicitly approved by the product owner. The decisions define product-domain rules; they do not claim that the cited standards prescribe AVERGEO's exact entities, state names, schema, algorithms, or implementation.

## 2. Decision drivers

- Keep Logical Circuit and Service as distinct domain concepts.
- Require explicit endpoints and provable logical-to-physical continuity.
- Prevent conflicting resource allocation and capacity overstatement.
- Model protection and diversity without claiming independence from incomplete data.
- Preserve lifecycle, change, measurement, and audit history.
- Support OSS/BSS, NMS/EMS, SDN, and ERP integration without surrendering core integrity.
- Separate immutable core invariants from configurable operational policies.
- Keep implementation technology and database design outside this domain decision.

## 3. Decision summary

| No. | Decision area | Approved outcome |
|---|---|---|
| 1 | Circuit and Service separation | Independent entities connected by an explicit relationship |
| 2 | Logical Circuit endpoints | Explicit, typed, versioned start and end endpoints |
| 3 | Logical Path and Physical Mapping | Ordered logical path mapped to validated physical continuity |
| 4 | Resource Allocation | Independent, lifecycle-managed allocation records with conflict protection |
| 5 | Capacity Model | Typed, provenance-aware capacity values and policy-based calculation |
| 6 | Protection and Redundancy | Explicit protection groups, paths, diversity and SRLG evaluation |
| 7 | Circuit and Service Lifecycle | Separate state models with readiness gates and immutable history |
| 8 | Change Impact and Revalidation | Scoped dependency analysis and version-bound revalidation |
| 9 | Performance and Capacity Monitoring | Measurements separated from inventory, allocation and connectivity |
| 10 | External Network Integration | Governed contracts, ownership, reconciliation and least privilege |
| 11 | Reporting, Audit and Traceability | Reconstructable history and explainable decisions |
| 12 | Data Consistency, Governance and Integrity | Central invariants and governed data ownership across all modules |

## 4. Approved decisions

### Decision 1 — Logical Circuit and Service Separation

**Decision:** Logical Circuit and Service are independent domain entities with distinct identities and responsibilities. Their association is represented explicitly through a Circuit–Service Relationship.

Approved rules:

1. A Logical Circuit represents a logical connectivity construct; a Service represents a service delivered or managed under a service lifecycle.
2. Neither entity is embedded as a duplicate representation of the other.
3. A Service may use multiple Logical Circuits where the service design requires it.
4. The relationship records its own identity and relevant role, scope, and lifecycle context.
5. Sharing of circuits or underlying resources is not implicitly authorized by the relationship; it remains governed by allocation, capacity, protection, and service policy decisions.
6. Circuit and Service lifecycle states remain independent.

**Consequences:** The model can represent one service supported by multiple circuits and can preserve independent technical and service histories. Service association alone does not establish physical connectivity, resource entitlement, or activation.

### Decision 2 — Logical Circuit Endpoints

**Decision:** Every Logical Circuit has explicitly identified start and end endpoints. Each endpoint has an identity and a type.

Approved rules:

1. Both endpoints must be explicitly represented; they are not inferred solely from the physical assets traversed.
2. Endpoint types may include an equipment port, a network interconnection point, a customer handoff/demarcation point, or a technology/service-specific logical endpoint.
3. Geographic coordinates alone are insufficient to define a circuit endpoint.
4. Endpoint type and compatibility must be validated against the circuit, service, and applicable technology profile.
5. A circuit may traverse multiple physical resources and network domains while retaining its explicit logical endpoints.
6. Changing an endpoint is a versioned domain change; prior endpoint definitions and their history remain retrievable.
7. An endpoint reference must resolve to a valid, typed domain object or governed endpoint abstraction; untyped free-form references are not authoritative.

**Consequences:** Endpoint identity is stable and auditable, and circuit boundaries are not confused with map locations or incidental physical connectivity.

### Decision 3 — Logical Path and Physical Mapping

**Decision:** A Logical Path is an independent, ordered representation of the logical route between a circuit's endpoints. It is mapped to specific versions of physical resources and connections.

Approved rules:

1. A Logical Path is ordered and must resolve from the defined start endpoint to the defined end endpoint.
2. It is not merely a list of cable names, fiber labels, or GIS geometries.
3. The physical mapping must prove continuity through the explicit physical relationships defined by ADR-003, including applicable Splices, MatedConnections, Passive Internal Optical Paths, terminations, and other valid typed relationships.
4. Each mapped resource and transition must be compatible with the circuit direction, technology, and service requirements.
5. A proposed path is not operational merely because it has been recorded. It must pass the required design, review, approval, and operational gates.
6. A change to relevant physical connectivity or resource versions can invalidate the mapping and require scoped revalidation.
7. Historical mappings remain linked to the exact physical versions against which they were validated.
8. The existence of two logical paths does not prove physical or geographic diversity. Shared resources, pathways, facilities, and risk exposures must be evaluated explicitly.

**Boundary with ADR-003:** ADR-003 remains authoritative for physical continuity. ADR-004 consumes and validates that continuity for logical circuits; it does not redefine or duplicate physical connection semantics.

### Decision 4 — Resource Allocation

**Decision:** Allocation is an independent, identity-bearing relationship between a Logical Circuit and a specific usable physical resource.

Approved rules:

1. Allocation is represented as its own record; allocation facts are not redundantly stored as competing authoritative fields on both the resource and circuit.
2. Allocation granularity is the resource actually usable and allocatable, such as a Fiber, EquipmentPort, PassivePanelPort, or PassiveComponentPort. A Cable or Duct is not automatically an allocatable unit.
3. Reservation holds a resource for a stated purpose and time window but does not mean that the resource is in operational use.
4. Allocation grants a circuit the right to use a resource under the applicable allocation policy.
5. Exclusive resources cannot be successfully allocated to two conflicting circuits at the same time.
6. Shared allocation is allowed only for resource types and conditions whose specifications and policies explicitly support sharing.
7. Protection resources follow a distinct protection-allocation policy; exclusive and shared protection reservations must be distinguishable.
8. Allocation lifecycle states are: Requested, Reserved, Allocated, Released, Cancelled, and Expired.
9. Every state transition records the prior and new state, actor, time, reason, and relevant references.
10. Concurrent conflicting allocations must be prevented by atomic integrity guarantees in the persistence layer; an application-level pre-check alone is insufficient.
11. Releasing or reallocating a resource closes or supersedes the relevant allocation record without erasing its history.
12. Allocation validity is evaluated against resource identity/version, circuit mapping, capacity, protection policy, and applicable authorization.

**Consequences:** Allocation becomes auditable and conflict-safe. A reservation is not misreported as active use, and historical assignments remain reconstructable.

### Decision 5 — Capacity Model

**Decision:** Capacity is represented and calculated according to the resource type, technology, unit, applicable constraints, and versioned policy. No single universal capacity formula is assumed.

Approved rules:

1. **Total Capacity** is the capacity provided by the resource according to its actual specification and applicable version.
2. **Usable Capacity** is the portion remaining usable after technical, physical, operational, and policy constraints.
3. **Reserved Capacity** represents resources held for requests that have not become active allocations.
4. **Allocated Capacity** represents resources assigned to circuits under valid allocation records.
5. **Available Capacity** is the remaining capacity eligible for allocation after relevant reservations, allocations, exclusions, and constraints are applied.
6. Every capacity value has an explicit unit and scope, such as fibers, ports, channels, wavelengths, or Gbit/s. Incompatible units must not be summed.
7. Aggregation must avoid double-counting the same underlying resource through both physical inventory and logical circuit/path views.
8. Shared capacity, including shared protection capacity, is calculated under an explicit sharing and failure policy; it is not counted as a separate full-capacity pool for every protected path.
9. Reservations and allocations may be time-bounded; capacity evaluation must respect the requested effective time or interval.
10. Available Capacity is derived from authoritative resource, reservation, allocation, and constraint data; it is not an independently editable authoritative number.
11. Every calculation retains its source resource/specification versions, policy version, calculation time, and relevant input scope.
12. Capacity rules are technology- and resource-specific. A universal formula must not be imposed across unlike resource types.
13. Unknown or incomplete input must produce an explicit Unknown / Incomplete / Not Computable result rather than an optimistic available-capacity value.

**Consequences:** Capacity reports can be explained and reproduced, and logical aggregation cannot silently inflate physical capacity.

### Decision 6 — Protection and Redundancy

**Decision:** Protection is explicitly modelled and evaluated. The presence of multiple paths is not sufficient to claim redundancy or independence.

Approved rules:

1. A Protection Group is an independent entity with identity, policy, and references to the protected circuit/service and relevant protection resources or paths.
2. A Working Path is the normal-use path.
3. A Protection Path is a path intended for recovery, either dedicated or shared according to policy.
4. Protection modes are configurable and may include 1+1, 1:1, 1:N, and shared protection where supported by the relevant technology.
5. Path Diversity is evaluated at multiple levels: fibers and cables; ducts, pathways and channels; segments and critical nodes/facilities; and geographic or operational risk exposure.
6. Shared Risk Link Groups (SRLGs) represent resources or exposures whose failure may affect multiple paths. A resource may belong to more than one SRLG.
7. Paths must not be declared disjoint when relevant shared-resource information is incomplete. The result must be Unknown, not Disjoint.
8. Shared protection is permitted only where policy, resource capability, capacity, and the required concurrent-failure scenarios allow it.
9. Protection state vocabulary is: Unprotected, Protection Planned, Protection Configured, Protection Active, Protection Degraded, and Protection Failed.
10. Allocation or configuration records do not prove that equipment has successfully switched traffic. Switching and restoration events must record trigger, time, outcome, and relevant evidence.
11. Changes to paths, resources, or SRLG membership trigger scoped reassessment while retaining prior assessment results and their input versions.
12. AVERGEO records and evaluates protection state; it does not claim to execute a vendor protection protocol unless a separately authorized and verified integration performs that action.

**Consequences:** Protection claims are evidence-based and distinguish planned protection, configured protection, and observed operational behavior.

### Decision 7 — Logical Circuit and Service Lifecycle

**Decision:** Logical Circuit and Service have separate lifecycle models. Lifecycle state and readiness are distinct concepts.

Approved rules:

1. Circuit lifecycle and Service lifecycle are independent.
2. Circuit states are: Draft, Designed, UnderReview, Approved, Provisioning, Active, Suspended, Degraded, Decommissioned, and Cancelled.
3. Service states are: Draft, Pending, Approved, Provisioning, Active, Suspended, and Terminated, subject to governed service policy.
4. Circuit activation requires valid endpoints, proven physical continuity, valid allocation, sufficient capacity, required protection where applicable, and successful required tests.
5. Technical approval, operational approval, and commercial/service approval are separate decisions where the workflow requires them.
6. Material changes create a new version; prior versions and their approvals remain available.
7. Suspension does not erase allocations or history. Resource retention, reservation, and release follow explicit policy.
8. Degraded represents reduced capability or loss of part of the protection/operational condition; it does not automatically mean total service interruption.
9. Cancellation before activation is distinct from termination of an active service. Both record reason, actor, time, and resource impact.
10. A physical change that invalidates a mapping marks affected circuits for revalidation; an old mapping version must not be silently treated as current.
11. Every lifecycle transition records previous and new states, actor, time, reason, references, and required evidence.
12. Invalid transitions are rejected. Workflow policy may be configurable, but it cannot bypass core integrity or activation prerequisites.
13. Readiness is evaluated independently from lifecycle state using traceable technical and operational checks. A state label alone is not proof of readiness.

**Consequences:** Workflow flexibility is retained without allowing manual status edits to contradict technical facts.

### Decision 8 — Change Impact and Revalidation

**Decision:** Changes are recorded explicitly and trigger scoped impact analysis and revalidation of affected dependencies.

Approved rules:

1. A Change Record has its own identity, scope, reason, actor, time, and before/after version references.
2. Dependency mapping connects circuits, services, allocations, fibers, ports, logical paths, protection groups, and other relevant resources.
3. Impact Analysis identifies direct and transitive affected objects within the dependency scope.
4. Revalidation covers applicable physical continuity, logical path validity, allocation conflicts, capacity, protection, and service requirements.
5. Validation outcomes are Valid, Invalid, Pending, and Unknown. Missing data must not be treated as Valid.
6. Impact is scoped; an unrelated change must not automatically invalidate every circuit in the network.
7. Findings are classified by consequence, at least as critical/blocking, warning/review, or informational.
8. Every result is tied to the exact versions of resources, mappings, allocations, and policies used. A relevant version change makes the result stale and subject to reassessment.
9. Impact analysis may recommend actions but does not silently reroute circuits, alter allocations, or mutate authoritative data.
10. Planned/approved changes and emergency changes are supported; emergency changes require governed retrospective review.
11. Related changes must preserve consistency. A partially applied change must not leave contradictory authoritative states across resources, allocations, and circuits.
12. Change history, impact results, revalidation evidence, approval decisions, and execution outcomes are retained.

**Consequences:** The platform can identify affected services precisely while avoiding unsafe automatic changes and unbounded invalidation.

### Decision 9 — Performance and Capacity Monitoring

**Decision:** Inventory capacity, reservations, allocations, actual utilization, performance measurements, and availability are separate concepts.

Approved rules:

1. Theoretical/declared capacity, usable capacity, allocated capacity, actual utilization, and measured performance are reported separately.
2. A Measurement Record is an independent record with identity, source, timestamp, unit, method, and measured scope; it may reference a resource, circuit, or service.
3. Configurable indicators may include Throughput, Latency, Packet Loss, Jitter, Utilization, and Availability where meaningful for the technology.
4. Capacity Utilization compares measured usage with the applicable usable capacity and identifies the measurement period and source.
5. Measurement provenance includes the source device/system, method, measurement point, direction where relevant, accuracy/quality context, and configuration version when available.
6. Monitoring supports real-time and historical observations, windows, aggregations, and governed retention.
7. Thresholds and alerts are configurable. An alert does not automatically modify allocations or physical connectivity.
8. Performance and Availability are separate dimensions and must not be conflated.
9. End-to-end measurements may be correlated with intermediate resource measurements, preserving measurement location, direction, and scope.
10. Missing, late, incomplete, or untrusted measurements are explicitly classified; absence of a measurement is not evidence of normal performance.
11. Measurements may be correlated with incidents, changes, and events, but temporal correlation alone does not establish causation.
12. Capacity forecasting is distinguished from actual measurement and retains model/input/time context.
13. Measurements and alerts do not create or release allocations, splices, mated connections, or other physical relationships. Corrective action follows authorized change workflows.

**Consequences:** Monitoring remains evidential and observational; it does not become a hidden source of inventory or connectivity truth.

### Decision 10 — External Network Integration

**Decision:** External integrations exchange governed data and commands through explicit contracts. They cannot bypass AVERGEO's authorization model or core invariants.

Approved rules:

1. Every integration has a documented contract defining exchanged data, direction, allowed operations, identity, and interface version.
2. System-of-record responsibility is assigned per data domain or attribute; no single external or internal system is assumed to own every fact.
3. OSS/BSS integration may exchange resource, service, order, and commercial context according to explicit ownership and permissions.
4. NMS/EMS integration may supply operational measurements, alarms, and equipment state with source and observation time.
5. SDN integration may support control-plane workflows where required, while distinguishing logical planning, command authorization, command delivery, and observed execution.
6. ERP integration may exchange asset, project, contract, and cost context without conflating financial records with technical allocation or connectivity.
7. TM Forum Open APIs and other applicable interface standards are preferred where they fit; their models are adapted through explicit mapping rather than copied blindly.
8. External-to-canonical data mapping is explicit and validated; external fields are not directly treated as canonical facts without translation and checks.
9. Conflict resolution follows data ownership, authority, version, and reconciliation rules. “Last write wins” is not a universal policy.
10. Event-based exchange may be used where appropriate and must account for duplicate, delayed, reordered, and retried events.
11. Retryable operations use idempotency controls and retain execution outcomes, correlation identifiers, and reconciliation capability.
12. External systems are authenticated and granted least-privilege access scoped to their approved operations and data domains.
13. Interface versions and compatibility/deprecation rules are managed explicitly.
14. External failure must not corrupt internal authoritative state or cause silent loss or duplicate application of operations; delayed exchange and reconciliation are explicit states.

**Consequences:** Integrations remain replaceable and controlled. An external controller may execute a permitted action, but its reported outcome must be distinguished from the intended command.

### Decision 11 — Reporting, Audit and Traceability

**Decision:** AVERGEO must be able to reconstruct relevant historical states and explain technical decisions, reports, and derived results.

Approved rules:

1. Audit Trail records operations affecting circuits, services, reservations, allocations, capacity, protection, changes, and other governed domain facts.
2. Actor Attribution identifies the initiating actor type and identity: human user, internal service, background process, or external integration.
3. Temporal Traceability distinguishes event/effective time from record/ingestion time where both are relevant.
4. Decision Provenance retains reasons for approval, allocation, release, protection, and revalidation decisions, with policy and evidence references.
5. Version Traceability binds every validation result and report to the relevant circuit, resource, allocation, and policy versions.
6. End-to-End Traceability follows services to circuits and circuits through logical paths to physical resources and the ADR-003 connection relationships.
7. Historical Reconstruction supports time-scoped reconstruction of circuit, service, allocation, capacity, and protection state rather than relying only on current values.
8. Audit Integrity protects audit records from unauthorized alteration or deletion and supports detection of tampering.
9. Reporting is separated by purpose, including operational, capacity, performance, audit, and compliance reporting; each report identifies its source and scope.
10. Data-quality disclosure identifies missing, stale, uncertain, or derived information and does not present it as directly measured fact.
11. Reproducible Calculations retain the rules, model/policy versions, units, input scope, and time context used for capacity, performance, and forecast indicators.
12. Access-Controlled Reporting applies authorization to report outputs, details, and evidence, including tenant and organizational boundaries.
13. Export and interoperability preserve identifiers, provenance, units, and context in documented formats.
14. Retention and archiving policies are configurable to applicable legal, contractual, and operational requirements without deleting history required to explain decisions.

**Consequences:** Reports become explainable and historically grounded. Audit retention and access remain governed rather than being treated as unlimited or universally public.

### Decision 12 — Data Consistency, Governance and Integrity

**Decision:** Data integrity and consistency rules are central, binding constraints across all AVERGEO modules and external integrations.

Approved rules:

1. **Canonical Data Model:** One governed domain model is authoritative for each canonical concept; conflicting duplicate models must not become competing sources of truth.
2. **Data Ownership:** Every data domain/attribute has an identified owner, responsible party, authoritative source, and authorized update path.
3. **Integrity Constraints:** Referential, semantic, and domain constraints are enforced; syntactically valid data is not automatically valid domain data.
4. **Transactional Consistency:** Related operations preserve atomicity and consistency. Partial operations must not leave contradictory authoritative states.
5. **Concurrency Control:** Concurrent changes are controlled, particularly for reservations, allocations, capacity, topology, and path changes.
6. **State Consistency:** Lifecycle state and readiness are derived or transitioned only under their approved rules; state labels cannot contradict required conditions.
7. **Temporal Consistency:** Version and effective-time semantics are respected; current facts are not silently applied retroactively to historical records.
8. **Cross-Module Referential Integrity:** Relationships among assets, physical connections, circuits, services, allocations, protection, and measurements remain resolvable and type-correct.
9. **Data Governance Policies:** Quality, classification, ownership, retention, and review policies are versioned and governed.
10. **Controlled Corrections:** Corrections preserve prior values, reason, actor, time, and lineage instead of silently erasing historical facts.
11. **External Data Reconciliation:** Imported data is reconciled against internal authoritative records; discrepancies are classified before acceptance.
12. **Derived Data Integrity:** Original, imported, measured, and derived data are distinguishable. Derived results identify their inputs and calculation rules.
13. **Failure Isolation and Recovery:** Integration or module failures are isolated; recovery and reconciliation must not corrupt valid data or apply an operation twice.
14. **Validation Governance:** Validation rules, versions, outcomes, and evidence are governed. Missing data or failed validation is not proof of correctness.
15. **Invariant Protection:** Core invariants cannot be bypassed by an administrator or external integration. They are distinct from configurable business and operational policies.

**Consequences:** The product has one integrity boundary across modules and deployment modes. Configuration can specialize policy but cannot weaken identity, referential, physical-continuity, allocation, authorization, or history invariants.

## 5. Cross-decision consistency rules

The following six rules consolidate dependencies across the twelve decisions. They are clarifications of the approved decisions, not additional independent domain entities or a replacement for the detailed rules above.

1. **Authority per data domain:** Each domain or attribute has a defined authoritative source and update authority. AVERGEO is not presumed to own every externally observed fact, and an external system is not allowed to overwrite facts outside its authority.
2. **Physical continuity gate:** A circuit cannot pass its applicable activation gate without a valid physical mapping proven against ADR-003. Logical path intent is not physical continuity.
3. **Allocation and capacity gate:** An allocation is accepted only after resource compatibility, exclusivity/sharing, capacity, authorization, and relevant protection rules have been evaluated.
4. **State versus readiness:** Lifecycle state is not a substitute for readiness. Active status must be supported by the required technical and operational conditions and evidence.
5. **Change and history:** A material change invalidates only the affected validation results, according to dependency analysis; previous versions and results remain historically available.
6. **Core authority:** No user, administrator, workflow, or external integration may bypass core data-integrity, physical-connectivity, allocation, authorization, and historical-provenance invariants.

## 6. Boundaries and dependencies

- **ADR-002** governs physical network graph, topology, routes, network paths, cable traversal/installation, and physical containment semantics.
- **ADR-003** governs cable construction, Fiber and FiberEnd identity, typed connection points, Splice, MatedConnection, Passive Internal Optical Paths, terminations, patching, cross-connections, and physical continuity.
- **ADR-004** consumes those physical facts to model logical circuits, service relationships, logical paths, allocation, capacity, protection, lifecycle, monitoring, integration, audit, and integrity.
- **ADR-005** is expected to define tenant, organization, authorization, and audit context in greater detail. This ADR's security and actor-attribution requirements do not replace that decision.
- Later ADRs may refine temporal history, spatial representation, import/reconciliation, evidence storage, offline synchronization, edition entitlements, and persistence strategy. They must preserve the invariants approved here.
- This ADR does not select a database, ORM, API framework, message broker, graph engine, SDN controller, monitoring platform, or deployment technology.
- This ADR does not claim that AVERGEO itself configures vendor equipment or executes protection switching. Such actions require separately authorized integrations and observable execution evidence.

## 7. Standards and reference alignment

The references below support relevant concepts or interoperability directions. They do **not** prescribe AVERGEO's exact domain schema, entity names, state vocabulary, allocation algorithm, capacity formula, workflow, or implementation. Applicability must be checked against the network technology and the specific edition/version used.

| Reference | Relevant scope in this ADR | Boundary / limitation |
|---|---|---|
| ITU-T G.805 | Generic functional architecture and connection/path concepts | Does not define AVERGEO's Logical Circuit schema or lifecycle |
| ITU-T G.872 | Optical transport network architecture | Technology-specific; not a universal model for every access or private network |
| ITU-T G.808.1 | Linear protection switching concepts | Applies to its specified transport-network context; does not prescribe every protection mode in AVERGEO |
| ITU-T G.873.1 | OTN linear protection | OTN-specific; not a universal protection model |
| ITU-T G.8031 | Ethernet linear protection switching | Ethernet-specific; does not establish universal circuit states |
| IETF RFC 4202 | GMPLS routing extensions, including shared risk link groups | Defines protocol-related information concepts, not AVERGEO's complete SRLG governance model |
| TM Forum SID | Information framework for service/resource concepts and relationships | Reference information model, not a mandatory AVERGEO schema |
| TM Forum eTOM | Business process framework context | Does not prescribe AVERGEO lifecycle state names |
| TM Forum TMF655 | Change management API context | API contract scope; does not prescribe AVERGEO impact-analysis algorithms |
| ITU-T G.7718 / Y.1709 | Management/control-plane architecture context | Scope-specific; not a universal change workflow |
| ITU-T G.7710 | Management aspects for transport network elements | Transport-management scope; does not define all AVERGEO monitoring semantics |
| TM Forum TMF628 | Performance management API context | Interoperability reference, not a universal KPI catalogue |
| ITU-T G.8201 | Error performance parameters for OTN | OTN-specific performance context |
| TM Forum TMF639 | Resource inventory management API | API-level interoperability; mapping to AVERGEO requires an explicit contract |
| TM Forum TMF640 | Service activation and configuration API | Does not imply AVERGEO directly controls every vendor device |
| ETSI ZSM | Zero-touch network and service management architecture | Architectural framework; not an AVERGEO implementation prescription |
| ISO/IEC 20000-1 | Service management system requirements | Management-system standard; does not prescribe the circuit entity model |
| ISO 15489-1 | Records management principles | Supports authenticity, reliability, integrity, and usability of records; does not define the audit schema |
| ISO/IEC 27001 and ISO/IEC 27002 | Information security management and control guidance | Security governance/control references; implementation must be risk- and scope-based |
| ISO 8000-1 | Data quality overview and principles | Does not prescribe AVERGEO's validation algorithms |
| ISO 8000-150 | Data quality management roles and responsibilities | Supports governance responsibilities; does not define all domain ownership rules |
| ISO/IEC 11179-1 | Metadata registries and metadata concepts | Supports metadata governance and shared meaning; not a domain schema mandate |
| W3C PROV-O | Provenance representation for entities, activities, and agents | Interoperable provenance vocabulary; not a complete audit or records-retention policy |

**Standards discipline:** Before implementation, exact editions, publication status, applicable clauses, and licensing/access requirements must be checked against official standards-body publications. A reference in this ADR is architectural rationale, not a claim of certification or conformance.

## 8. Consequences and trade-offs

### Positive consequences

- Logical and physical network truths remain separate but traceably connected.
- Allocation and capacity become explainable, conflict-safe, and time-aware.
- Protection claims distinguish planned, configured, active, degraded, failed, and unknown conditions.
- Service and circuit lifecycle decisions remain independently governable.
- Changes and integrations cannot silently bypass domain integrity.
- Reports and historical reconstructions can identify the versions and evidence behind their results.
- The domain core remains reusable across Pro, Cloud, and Enterprise deployment profiles.

### Costs and constraints

- The model requires explicit identities, version references, provenance, and typed relationships.
- Capacity and protection calculations require technology-specific policies and trustworthy input data.
- Concurrency, atomicity, and history requirements will constrain persistence design.
- External integration requires explicit contracts, mapping, ownership, and reconciliation rather than direct table-to-table synchronization.
- Historical reconstruction and audit integrity require deliberate retention, access, and archival policies.

## 9. Validation status and deferred work

**Architectural approval:** Complete for all twelve decisions and the six cross-decision consistency rules.

**Implementation validation:** Deferred. No runtime test, database test, migration, benchmark, integration test, or application behavior is claimed by this ADR.

Before implementation acceptance, a later execution plan must define synthetic fixtures and evidence for at least:

- Explicit endpoint and endpoint-compatibility validation.
- Logical-to-physical continuity, including disconnected and invalid mappings.
- Reservation versus allocation semantics and concurrent conflicting allocation.
- Capacity units, constraints, shared protection capacity, unknown inputs, and historical reconstruction.
- Protection diversity and SRLG uncertainty.
- Circuit/service lifecycle gates and invalid transitions.
- Scoped change impact and stale validation results.
- Measurement provenance and proof that measurements do not create connectivity or allocations.
- External contract authorization, idempotency, conflict handling, and reconciliation.
- Audit actor attribution, tamper detection, report authorization, and historical reconstruction.
- Cross-module integrity and invariant enforcement.

Until such evidence is executed and reviewed, ADR-004 remains **Open for implementation validation** even though its architectural decisions are approved. No implementation, schema, migration, or release commitment is created by this approval.

## 10. Approval record

- Product owner approved Decision 1: Circuit and Service separation.
- Product owner approved Decision 2: Logical Circuit endpoints.
- Product owner approved Decision 3: Logical Path and Physical Mapping.
- Product owner approved Decision 4: Resource Allocation.
- Product owner approved Decision 5: Capacity Model.
- Product owner approved Decision 6: Protection and Redundancy.
- Product owner approved Decision 7: Logical Circuit and Service Lifecycle.
- Product owner approved Decision 8: Change Impact and Revalidation.
- Product owner approved Decision 9: Performance and Capacity Monitoring.
- Product owner approved Decision 10: External Network Integration.
- Product owner approved Decision 11: Reporting, Audit and Traceability.
- Product owner approved Decision 12: Data Consistency, Governance and Integrity.
- Product owner approved the cross-decision consistency review and the six consolidating rules.

**Final status:** Architectural decisions accepted; implementation validation and ADR closure deferred.
