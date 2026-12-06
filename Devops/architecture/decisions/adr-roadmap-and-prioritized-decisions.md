# AVERGEO Fiber — Prioritized Architecture Decision Records

**Status:** Architecture decision register and roadmap; each ADR's decision-acceptance, validation, and closure states are recorded independently below.  
**Baseline branch:** `main`.  
**Scope:** Accepted architectural decisions, open validation obligations, dependencies, and deferred product/implementation work across ADR-001–ADR-012.  
**Important:** Individual ADR status entries are authoritative. Acceptance at architectural-design level does not mean implementation validation has passed, the ADR is closed, or implementation is authorized.

## 1. Decision process

Each ADR must contain: context, decision drivers, considered options, decision, consequences, security/data implications, validation evidence, and status.

Status vocabulary:
- **Proposed:** a candidate direction is documented but not approved.
- **Partially accepted:** only the decisions explicitly enumerated as accepted are approved; all remaining decisions stay open.
- **Accepted:** the scoped architectural decisions have been explicitly reviewed and approved. Acceptance does not by itself mean implementation validation is complete or that the ADR is closed.
- **Rejected:** considered and not selected.
- **Superseded:** replaced by a later ADR.
- **Deferred:** intentionally postponed with a recorded reason.

**Decision acceptance and ADR closure are separate dimensions.** An ADR may have accepted architectural decisions while remaining open for implementation evidence and closure review. Track validation separately as **Planned**, **Not Run**, **Passed**, **Failed**, or **Blocked**; never infer a passing result from approval of a design or test plan.

Do not treat an ADR title, recommendation, or scenario as an implementation commitment.

## 2. Priority order

| Priority | ADR | Decision area | Why it is sequenced here | Depends on |
|---|---|---|---|---|
| P0 | ADR-001 | Asset identity and lifecycle | Foundation for every asset, history, and relationship | None |
| P0 | ADR-002 | Physical network graph and route semantics | Defines valid physical paths and topology | ADR-001 |
| P0 | ADR-003 | Cable construction, fiber endpoints, splice and termination | Defines end-to-end physical continuity | ADR-001, ADR-002 |
| P0 | ADR-004 | Logical circuit mapping, allocation and capacity | Prevents conflicting allocation and invalid capacity claims | ADR-002, ADR-003 |
| P0 | ADR-005 | Tenant, organization, authorization and audit context | Security boundary must precede data access implementation | ADR-001 |
| P1 | ADR-006 | Temporal history and provenance | Enables reconstruction, correction and trusted lineage | ADR-001, ADR-005 |
| P1 | ADR-007 | Spatial representation, CRS and positional-quality governance | Establishes explicit spatial semantics, transformation provenance and fitness-for-use controls | ADR-001, ADR-005, ADR-006 |
| P1 | ADR-008 | Import, validation and reconciliation | Governs all external data entering the core | ADR-001, ADR-005, ADR-006, ADR-007 |
| P1 | ADR-009 | Evidence and file storage abstraction | Required for portable local, air-gapped and cloud operation | ADR-005, ADR-006, ADR-008 |
| P2 | ADR-010 | Offline synchronization and conflict lifecycle | Protects field operations across disconnected and connected workflows | ADR-005, ADR-006, ADR-008, ADR-009 |
| P2 | ADR-011 | Optional module and edition entitlement boundaries | Avoids coupling optional workflows to core domain | Core ADRs |
| P2 | ADR-012 | Persistence, spatial/graph capabilities and migration strategy | Selects implementation technologies only after domain semantics | ADR-001–009 |

## 3. ADR decision briefs

### ADR-001 — Asset identity, external identifiers, ownership and lifecycle

**Status:** Accepted at architectural-design level; Product Owner approval of D1–D12 and all fourteen cross-decision invariants recorded on 2026-11-29. Implementation/domain validation remains deferred.  
**Detailed decision record:** [ADR-001 — Asset Identity, External Identifiers, Ownership and Lifecycle](adr-001-asset-identity-ownership-lifecycle.md)

**Previously approved decisions (explicit user approval)**
1. External identifier uniqueness is scoped to the owning organization plus the source system. The same value may therefore exist under a different owning organization or a different source system.
2. Asset merge and split operations are permitted while preserving predecessor identities, historical traceability and lineage without rewriting historical facts.

**Accepted decision set:** D1–D12 and the fourteen cross-decision invariants are approved. The standalone ADR records the accepted identity, external-identifier, merge/split, ownership/responsibility, lifecycle, import-boundary, and retirement/history rules. Validation requirements remain proposed and unexecuted.

**Cross-ADR boundaries:** ADR-002 owns topology and physical network relationships; ADR-003 owns cable construction and optical continuity; ADR-004 owns logical circuit/service identity and allocation; ADR-005 owns tenant and authorization; ADR-006 owns temporal-history implementation and retention; ADR-007 owns geometry/CRS; ADR-008 owns import/reconciliation.

**Validation boundary:** ID-001–ID-018 are decomposed as IDV-001–IDV-018 in G1-P0-SPEC-001 v1.0.0; approved specification only, Not Run. Architectural approval does not authorize implementation or runtime testing.
### ADR-002 — Physical graph, routes and network segments

**Status:** Accepted at architectural-design level to the explicitly approved decision scope. Domain-validation scenarios DM-006–DM-011 remain proposed; implementation validation and ADR closure are deferred pending separately authorized evidence review.  
**Context:** GIS geometry and physical connectivity are different models. A network must support path traversal, branching, route changes, and explicit endpoints.

**Approved decisions (explicit user approval)**
1. **Network Node is an explicit domain entity** with a stable identity, a defined node type, and governed connection rules. It is not merely a coordinate or a temporary/untyped connection reference. Geometry describes its spatial position but does not itself establish connectivity.
2. **Network Segment–Cable uses an explicit many-to-many installation/traversal association.** One segment may be traversed by multiple cables, and one cable may extend across multiple consecutive segments. This is a domain relationship, not an assertion that all industry standards prescribe one universal cardinality.

**Approved decision — canonical node model and topology roles (explicit user approval, standards-aligned refinement)**

- Keep `Network Node` as the canonical, explicit graph entity with stable identity and governed connectivity to `Network Segment` edges. This follows the node-link-node network model used by INSPIRE Utility Networks.
- Do not impose `Junction`, `Endpoint`, and `Transition` as a universal, mandatory node-type taxonomy. International utility-network specifications provide common node/link concepts and domain-specific feature classifications, but do not establish this exact three-type taxonomy as a universal rule.
- Treat **Endpoint** and **Junction** primarily as topological roles that can be derived from the node's connected-edge relationships and relevant network context (for example, a termination versus a connection among multiple links). If persisted for workflow or performance reasons, they must be validated against the graph and must not become an independent, conflicting source of truth.
- Treat **Transition** as a configurable functional classification or explicit domain relationship/component where required by the network technology (for example, a change between infrastructure systems or network layers). Do not assume every transition is a topological junction or that every junction is a technology transition.
- Physical facilities and equipment such as cabinets, manholes, poles, towers, ODFs, splitters, splices, and equipment ports must retain their appropriate domain identities and relationships. A facility may host or contain one or more network nodes; it must not be collapsed into a node merely because it has point geometry.
- Keep technology-specific node functions, node subtypes, terminal/port structures, and connection compatibility rules extensible through governed profiles/configuration. Configuration must not override core graph integrity or create implicit connectivity from geometric coincidence alone.

**Standards alignment and scope note**

INSPIRE Utility Networks uses a node-arc-node structure and defines `UtilityNode` as a point spatial object used for connectivity, with nodes at the ends of utility links; it also distinguishes node containers such as manholes, towers, poles, and cabinets. ITU-T L.250 describes optical access network architectures and functional elements such as access points, distribution points, branching units, and building entry points. OGC MUDDI Part 1:1.0, approved in 2024, provides a current conceptual model for integrating and exchanging subsurface datasets, including utility infrastructure. MUDDI is an interoperability-oriented conceptual model; it does not prescribe AVERGEO's detailed fiber topology, optical continuity rules, internal entity schema, or one mandatory implementation. The OGC Underground Infrastructure Concept Study (2017) is retained only as historical context for the earlier fragmentation of the domain, not as evidence that no international model exists today. These references support interoperable concepts while leaving AVERGEO's canonical model explicit and extensible.

References:
- INSPIRE Utility Networks Technical Guidelines: https://inspire-mif.github.io/technical-guidelines/data/us/dataspecification_us.html
- INSPIRE UtilityNode feature catalogue: https://inspire-mif.github.io/uml-models/approved/fc/
- ITU-T L.250 (2024): https://www.itu.int/epublications/publication/itu-t-l-250-2024-01-topologies-for-optical-access-network
- OGC MUDDI Part 1: Conceptual Model 1.0 (OGC 23-024, approved 2024): https://docs.ogc.org/is/23-024/23-024.html
- OGC Underground Infrastructure Concept Study (2017; historical context only): https://docs.ogc.org/per/17-048.html

**Decision drivers**
- Explicit graph connectivity independent of geometry.
- Support for route alignment versus installed network segments.
- Traceable segment endpoint and cable installation relationships.
- Validation of disconnected, dangling, duplicate, and invalid edges.
- Ability to represent planned and as-built networks without conflating them.

**Options to evaluate**
1. Canonical node-edge graph with route and geometry as associated representations.
2. Route-first model with graph connectivity derived from route sequence.
3. Geometry-first model with connectivity inferred from spatial intersection.

**Initial evaluation direction:** Option 1 is the leading candidate. Option 3 must not be used as the authority for network connectivity.

**Approved modelling decision — segment/cable relationship and separation of concerns**

- Represent cable traversal/installation across network segments through an explicit many-to-many association (for example, a `CableSegmentInstallation` relationship). A segment may carry multiple cables; a cable may traverse multiple consecutive segments. The association must preserve ordering/sequence where needed to reconstruct the cable route, and may carry installation status, method, and effective-time/history attributes as governed by later ADRs.
- A `Network Segment` remains a topological edge between explicit `Network Node` entities. It is not itself a duct, subduct, tray, or other physical container.
- Keep these concepts and relationships separate:
  1. **Topology:** node-to-segment connectivity.
  2. **Route representation:** the geographic/engineering alignment or alternative path representation associated with network infrastructure; route geometry does not create connectivity by spatial intersection.
  3. **Cable traversal/installation:** the segments followed by a particular cable, represented explicitly and in sequence where relevant.
  4. **Physical containment:** a cable's placement inside a duct, microduct, subduct, tray, or other pathway/container. A pathway may contain multiple cables; nested containment may be supported where required.
- A shared segment, route, or containment pathway does not imply that cables are spliced, electrically/optically connected, or logically related. Such connectivity must be represented by the appropriate explicit connection/splice/termination model under ADR-003.
- Validate physical compatibility and capacity (for example, duct fill/occupancy, cable dimensions, and installation constraints) through configurable rules and profiles. Many-to-many cardinality does not mean unlimited physical capacity.
- The exact attributes and cardinality constraints of containment relationships remain subject to the physical infrastructure types and later detailed modelling; do not collapse containment into the cable-to-segment traversal association.

**Standards and interoperability rationale**

This decision follows a standards-aware separation of network topology, cable installation, and physical pathway containment. ITU-T L.100 (2024) addresses optical fibre cables for duct and tunnel applications; ITU-T L.250 (2024) addresses optical access network topologies. INSPIRE Utility Networks and OGC MUDDI provide conceptual interoperability context for utility and subsurface networks, while Esri Utility Network documentation illustrates implementation patterns such as ducts containing multiple cables/fibres. These references support the modelling concepts and interoperability direction; they do not prescribe one universal many-to-many schema for every deployment. AVERGEO's explicit many-to-many traversal association is the approved product-domain choice.

**Approved decision — branching, paths, route groups, and alternatives (explicit user approval)**

- A branch is represented topologically through an explicit `Network Node` connected to multiple `Network Segment` edges. A geometric crossing alone never creates a branch or connection.
- A `Network Path` is an ordered traversal of connected network segments between defined endpoint nodes. It represents one continuous path and must not contain an implicit internal branch.
- A `Route Group` groups related paths and/or route alternatives, including parallel paths and loop/ring arrangements where applicable. It does not itself assert physical connectivity, cable installation, or service activation.
- An alternative path is explicitly identified by its purpose and state (for example, candidate, planned, available, selected, rejected, or retired as governed by workflow policy). Its existence does not make it active, installed, or part of the operational network.
- Keep the terminology distinct: **Topology** defines node/segment connectivity; **Network Path** defines an ordered graph traversal; **Route representation** describes geographic/engineering alignment; **Route Group** organizes related paths or alternatives. None of these concepts substitutes for cable traversal/installation or physical containment.

**Approved decision — Design, Construction, and accepted As-Built representations (explicit user approval)**

- Model Design, Construction, and accepted As-Built as distinct, versioned representations/states of network information, with explicit lineage and transition references; they are not competing copies and must not be conflated.
- **Design** records the proposed/planned network and its approved design baseline.
- **Construction** records work in progress and observed installation, including deviations from the design. A deviation must be recorded explicitly and must not silently overwrite the design baseline.
- **As-Built** records the physically installed state only after the required verification and acceptance process. Acceptance must be supported by evidence appropriate to the governed workflow; merely completing a design or construction task does not create an accepted As-Built.
- Preserve the relationship between versions and the history of changes. A later accepted As-Built may supersede an earlier accepted representation for current operational use, but must not erase it.
- Operational inventory, tracing, and maintenance must use the latest applicable accepted As-Built representation as their physical baseline, while retaining access to design and construction history. Where no accepted As-Built exists, the system must not present a design or construction representation as verified operational reality.

**Separation rule:** The two approved decisions describe independent dimensions. Path/branch/route-group semantics describe *how the network is connected and traversed*; Design/Construction/As-Built describe *which version or maturity state of that network representation is being described*. Each representation may contain paths, branches, loops, and alternatives. An alternative in Design does not imply installation; an As-Built path does not become active merely because it is recorded as physically installed. Service activation and logical connectivity remain governed by their appropriate domain models, including ADR-003 and ADR-004.

**Approved decision — core topology invariants and configurable connection rules (explicit user approval)**

**Core invariants**
- Every `Network Segment` connects exactly two explicitly identified `Network Node` endpoints (from-node and to-node). The segment is an edge in the canonical graph; its endpoint references must resolve within the applicable network and representation/version context.
- Connectivity is explicit. Geometric crossing, coordinate coincidence, shared route alignment, shared duct/pathway, or shared cable membership does not by itself create a topological connection.
- A segment has its own stable identity. Distinct parallel segments between the same pair of nodes are permitted where they represent distinct physical or engineered edges; they must not be collapsed solely because their endpoints or geometry coincide.
- Node degree is not globally fixed at two. The core graph must be capable of representing endpoints, branches, parallel edges, and cycles without imposing a tree-only or ring-only topology.
- Core referential and graph-integrity constraints cannot be bypassed by configuration. Invalid or unresolved endpoint references must be rejected or explicitly quarantined under governed import/reconciliation workflows.

**Configurable connection policy**
- Versioned network/technology configuration profiles define permitted node/segment type combinations, node connection roles and degree constraints where applicable, directionality, branching and cycle policies, cross-layer/system transitions, and validation severity (error, warning, or governed exception).
- Profiles may specialize or restrict valid network patterns, but may not infer connectivity from geometry or weaken the core identity and referential-integrity invariants.
- The profile/version used to validate a network representation must be identifiable and retained for reproducibility. Changes to a profile must not silently rewrite the validation meaning of previously accepted representations.
- Topology rules must be selected according to the relevant network technology and use case; the product must not globally require every network to be a tree, a ring, directed, or undirected.

**Separation from physical and logical connectivity**
- Segment-to-node topology remains distinct from cable traversal/installation, physical containment, fiber continuity, splicing, equipment-port termination, and logical circuit connectivity. Those relationships must be represented by their appropriate domain models, principally ADR-003 and ADR-004.
- A configuration profile may declare compatibility and validation constraints across these models, but must not collapse their separate identities or relationships into a single generic connection.

**Standards alignment and scope note**
- This decision adopts the interoperable node-link graph concepts used by INSPIRE Utility Networks and the technology-dependent optical network topologies described by ITU-T L.250. These references support explicit connectivity and multiple topology patterns; they do not prescribe AVERGEO's exact schema, a universal node taxonomy, or one mandatory connection-rule catalogue.
- Esri Utility Network is considered an implementation reference for rule-based connectivity validation, not an international standard. AVERGEO's core invariants and versioned configuration-profile approach are product architecture decisions designed to remain standards-aware and extensible.

References:
- INSPIRE Utility Networks Technical Guidelines: https://inspire-mif.github.io/technical-guidelines/data/us/dataspecification_us.html
- ITU-T L.250 (2024): https://www.itu.int/epublications/publication/itu-t-l-250-2024-01-topologies-for-optical-access-network
- Esri Utility Network connectivity rules: https://pro.arcgis.com/en/pro-app/latest/help/data/utility-network/connectivity.htm

**Approved decision — slack loops, cable length, and shared pathways (explicit user approval)**

- Keep **Route Geometry**, **Cable Traversal**, **Cable Length**, and **Physical Containment** as separate domain concepts. The geographic/engineering route length must not be treated as the installed cable length; cable length may include installation and maintenance allowance.
- Represent a **Slack Loop / Service Loop** as a managed cable-length allowance stored at an identified physical location and associated with the relevant cable installation. It records the stored reserve and its organization/installation context; it is not a new topological segment, route, or implicit connection.
- Permit **Shared Duct** and other shared pathway use: a physical duct/pathway may contain multiple independently identified cables, with each cable's containment relationship tracked separately. Shared containment does not imply cable-to-cable connectivity, splicing, or logical association.
- Preserve the distinction between cable traversal through network segments and physical containment within ducts, microducts, subducts, trays, or other pathways. Neither relationship is inferred solely from route geometry.
- Govern bend radius, duct occupancy/fill, cable dimensions, pulling/installation limits, and other physical compatibility constraints through versioned, configurable rules informed by the cable/product specifications, manufacturer instructions, and applicable installation requirements. Do not hard-code one universal numeric threshold where the valid value depends on the cable, pathway, or installation context.
- Retain relevant installation evidence and measurements, including slack-loop location/amount and pathway occupancy where required by the applicable workflow/profile. Evidence and acceptance authority remain subject to the As-Built workflow decision.

**Standards and industry-practice rationale**

ITU-T L.250 (2024) describes optical access network architectures and distinguishes ducts/microducts from optical fibre cables, including arrangements where multiple cables are installed in a duct. ITU-T L.100 (2024) addresses optical fibre cables for duct and tunnel applications and relevant installation considerations. FOA installation guidance describes service loops/slack storage and practical underground installation considerations. These sources support the domain distinctions and engineering constraints above; they do not mandate an AVERGEO entity schema named `SlackLoop`, nor do they prescribe universal numeric values for every cable/pathway combination. The explicit AVERGEO representation and configurable-rule approach are product architecture decisions informed by those references and industry practice.

References:
- ITU-T L.250 (2024): https://www.itu.int/epublications/publication/itu-t-l-250-2024-01-topologies-for-optical-access-network
- ITU-T L.100 (2024): https://www.itu.int/epublications/publication/itu-t-l-100-2024-01-optical-fibre-cables-for-duct-and-tunnel-application
- FOA Fiber Optic Installation Standard (2025): https://www.foa.org/ (industry installation guidance; not an ITU-T Recommendation)
- FOA Underground Installation guidance: https://www.foa.org/

**Approved decision — canonical CableSegmentInstallation attributes and lifecycle (explicit user approval)**

- Model `CableSegmentInstallation` as an explicit, independently identified domain association between one cable and one network segment, scoped to a specific network representation/version. It is not a generic connectivity relation and does not replace physical containment.
- The canonical core association records:
  1. Stable association identity.
  2. Explicit cable reference.
  3. Explicit network-segment reference.
  4. Network representation/version reference (Design, Construction, or As-Built context).
  5. Ordered traversal sequence within the cable's path in that representation.
  6. Traversal orientation relative to the segment's from-node/to-node direction.
  7. Installation/traversal state appropriate to the representation (for example, planned, installed, removed, or abandoned), with permitted transitions governed by workflow.
- Sequence must be unambiguous within the relevant cable and representation. A cable path must be reconstructable as a continuous ordered traversal; disconnected or contradictory sequence entries must fail validation or be explicitly quarantined for review. A cable may have separate traversal associations in different representations or versions without overwriting earlier history.
- Do not put every field-activity detail on this association. Record installation, inspection, measurement, and correction activities as separately identified, attributable, time-stamped records/events linked to the relevant association and representation.
- Optional/configurable extension data may include installed length within the segment and its measurement method/precision, installation method (pulling, blowing, aerial, etc.), installation dates, contractor/team/equipment, drum/reel and cable sheath length markers, measured pulling tension, bend-radius observations, environmental/condition notes, and workflow-specific inspection data. Use typed, validated fields or governed extension schemas rather than unrestricted unvalidated key/value data for safety- or calculation-critical attributes.
- Evidence references (photos, survey records, test reports, instrument readings) must be linked through the governed evidence model and retain provenance; binary evidence is not embedded in the association.
- Physical containment remains a separate relationship with its own identity and applicable pathway/container references. A cable's traversal of a segment does not prove which duct it occupies, and containment does not prove traversal or connectivity.
- Do not hard-code manufacturer-dependent limits or universal numeric installation thresholds in the canonical association. Validate them against versioned cable, pathway, manufacturer, and installation-rule profiles, preserving the profile/version and measured values used for each relevant inspection or acceptance.

**Approved decision — As-Built verification, review, and acceptance authority (explicit user approval)**

- An As-Built representation becomes an **accepted operational physical baseline only after an explicit, recorded acceptance decision**. Submission, technical review completion, import success, or construction completion alone must never mark it as accepted.
- The **Asset Owner / Network Operator** is the accountable acceptance authority. It may act through a formally appointed and authorized representative or role defined by that organization. AVERGEO provides configurable delegation and authorization controls; it does not prescribe one universal job title or transfer acceptance authority to the software vendor.
- Separate responsibilities in the workflow:
  1. **Contractor / Installer / Delivery Team:** records the installed state, prepares and submits the As-Built package and supporting evidence; cannot accept its own submission.
  2. **Technical Reviewer / QA-QC:** checks completeness, topology, asset identity, spatial quality, installation records, required tests, and deviations; returns, rejects, or recommends the package for acceptance according to delegated permissions.
  3. **Asset Owner / Operator Acceptance Authority:** makes the final accept/reject/return decision within its authorized scope. The reviewer and final approver must be distinct from the submitter; higher-risk workflows may require additional independent review or dual approval.
- Acceptance must be scoped to an identifiable submission, representation/version, geographic or asset coverage, and applicable acceptance criteria/profile version. Partial acceptance is permitted only when its exact accepted scope is explicit and independently usable; unaccepted portions must not be presented as accepted operational reality.
- The acceptance record must preserve at least: decision and scope; representation/version; criteria and configuration-profile versions; required evidence references and verification results; unresolved deviations/exceptions and their explicit disposition; decision-maker identity and authority at decision time; timestamps; rationale/comments; and links to superseded or corrected submissions.
- The workflow must support submission, technical review, return for correction, rejection, and acceptance. Re-submission creates a traceable revision; it must not erase prior decisions or evidence. Accepted representations are immutable as historical records: corrections produce a new version and, when accepted, supersede the earlier operational baseline without deleting it.
- Required evidence is selected by network technology, asset class, contract/specification, and approved workflow profile. It may include verified asset identifiers and locations, installed cable/segment/containment records, construction deviations, photographs/survey evidence, splice and termination records, and applicable optical tests (for example, continuity, polarity, insertion-loss/OLTS, or OTDR results where required). Instrument identity/calibration and test method/results are retained where relevant. No single test or universal test threshold is imposed for every network type.
- Critical nonconformities must be corrected or explicitly dispositioned by an authorized authority before acceptance. A warning or exception cannot silently bypass a core topology, identity, safety, or referential-integrity invariant.
- Acceptance of the physical As-Built record does not itself activate a service, approve a logical circuit, or constitute contractual/commercial payment acceptance. Those are separate decisions governed by the relevant operational, logical, and contract workflows (including ADR-004 where applicable).
- Once accepted, the latest applicable accepted As-Built version is the physical baseline for operational inventory, tracing, and maintenance within its accepted scope. Where no accepted version exists for a scope, the system must clearly indicate that no verified operational baseline is available.

**Standards and governance rationale**

This is an AVERGEO product-governance decision informed by information-management and fibre-installation practice. ISO 19650's information-management workflow distinguishes information production, review/authorization, and acceptance by the appointing party; it does not dictate AVERGEO's exact roles or workflow implementation. FOA installation guidance informs the need for installation records, service-loop documentation, and appropriate test evidence. Applicable optical test methods and acceptance limits must be selected from the governing project specification and relevant standards for the deployed technology; they must not be generalized into one universal rule.

References:
- ISO 19650-2:2018, *Information management using BIM — Part 2: Delivery phase of the assets*: information-management process reference, not a telecom-specific acceptance standard. ISO/DIS 19650-2 is under development; recheck the edition before any future compliance mapping: https://www.iso.org/standard/68080.html
- The Fiber Optic Association (FOA), *Standard for Installing Fiber Optic Cable Plants*, Version 1.0 (October 2025): industry installation guidance, not an ITU-T or IEC standard: https://www.foa.org/tech/ref/1pstandards/FOA%20Installation%20Standard%202025%20V1.pdf
- ITU-T L.250 (2024): https://www.itu.int/epublications/publication/itu-t-l-250-2024-01-topologies-for-optical-access-network
- ITU-T L.100 (2024): https://www.itu.int/epublications/publication/itu-t-l-100-2024-01-optical-fibre-cables-for-duct-and-tunnel-application

**Required evidence:** branching route, parallel and loop paths, shared pathway with multiple cables, slack-loop location and cable-length allowance, geometry crossing without connection, disconnected endpoint, construction deviation, rejected As-Built evidence, and accepted As-Built reroute scenarios.

### ADR-003 — Cable construction, fiber endpoints and connectivity

**Status:** Accepted at architectural-design level: the seven architectural decisions and subsequent domain-model refinements are approved. The explicit scenario approval is limited to DM-012–DM-016 and DM-040–DM-047; DM-048 and all other scenarios remain proposed. Implementation validation and ADR closure are deferred pending separately authorized evidence review.

**Context:** Cable construction varies by technology and manufacturer. Optical continuity is established by explicit, compatible physical endpoint relationships and internal passive-component paths—not by cable membership, shared containment, geometric proximity, or a generic undifferentiated connection. The model must support traceable physical connectivity while preserving the distinction between physical infrastructure and logical service relationships.

**Decision drivers**
- Construction-dependent cable hierarchy without assuming that every cable contains tubes.
- Stable identity and enforceable referential integrity for fibers and connection endpoints.
- Explicit, technically meaningful semantics for splicing, termination, patching, and passive optical components.
- Historical reconstruction of connectivity and changes.
- Compatibility with multiple cable, connector, equipment, and passive-component catalogues.
- Separation of physical connectivity from logical circuit assignment and service activation.

**Options considered**
1. Typed endpoint model with explicit connection records and governed compatibility.
2. Separate connection tables for every endpoint pair/type.
3. Polymorphic endpoint references without enforceable referential integrity.

**Decision:** Adopt a typed endpoint model with explicit, separately governed physical connection relationships. Unconstrained polymorphic references are not acceptable. The following seven decisions are approved.

**Approved decision 1 — Construction-dependent cable structure**
- A **Cable** is an independently identified physical asset.
- Its internal construction is represented according to the actual cable design/specification and may include construction-dependent elements such as tubes, ribbons, bundles, micro-modules, slotted cores, or directly enumerated fibers.
- The model must not require a Tube level where the physical cable has no such structure, nor impose one universal vendor-specific hierarchy or terminology.
- A versioned cable construction specification/catalogue describes the expected construction. The actual instantiated structure of an individual cable must remain representable and traceable against that specification; a catalogue template must not be mistaken for proof of the as-installed structure.

**Approved decision 2 — Fiber identity and ends**
- Each optical **Fiber** is an independently identifiable transmission resource within its owning cable and applicable construction context.
- Each fiber has two explicitly identifiable physical ends, conventionally designated A-end and B-end for orientation and traceability. These labels do not imply a universal geographic direction.
- Fiber number, colour, ribbon membership, sequence, and physical position are identification/classification attributes governed by applicable identification schemes; they are not substitutes for stable fiber identity.
- A ribbon or bundle is a construction/organization element containing multiple fibers; it is not itself one fiber and does not collapse its constituent fibers into one continuity resource.
- Additional sub-resources such as cores are introduced only where the relevant cable technology/specification gives them a distinct technical meaning.

**Approved decision 3 — Canonical typed connection point**
- Adopt a canonical **ConnectionPoint** abstraction for physical connection endpoints, with explicitly typed and referentially enforceable endpoint kinds, including at minimum **FiberEnd**, **EquipmentPort**, **PassivePanelPort**, and **PassiveComponentPort**; further endpoint kinds may be added through governed domain extensions.
- A connection must reference real, identifiable endpoint records and satisfy endpoint-type and technical compatibility rules.
- Do not use unconstrained polymorphic references that can point to unrelated tables without enforceable integrity. If an implementation uses a shared endpoint abstraction, its subtype ownership and referential integrity must be guaranteed by an explicit, testable mechanism.
- Connector/interface characteristics and compatibility are governed by versioned catalogues or profiles; endpoint identity is distinct from connector type, polish, form factor, or other technical attributes.

**Approved decision 4 — Splicing semantics**
- A physical **Splice** joins exactly two compatible FiberEnd endpoints. A generic n-ary splice connecting an unlimited number of fiber ends is not part of the canonical model.
- A separately identified **SpliceOperation** groups one or more individual splice relationships performed as one field operation. This supports multi-fiber and ribbon mass-splicing without representing multiple pairwise optical joins as one ambiguous multi-endpoint splice.
- Splice records and their associated operation context must be capable of recording splice method/type, location or enclosure context, performer, time, applicable measurements, evidence, and governed state/history. Detailed attributes are deferred to the canonical domain-model stage.
- Compatibility and acceptance criteria depend on the applicable fiber, splice method, equipment, and technical specification; no universal numeric loss or mechanical threshold is hard-coded by this ADR.

**Approved decision 5 — Splitters and other passive optical components**
- Splitters, couplers, WDM devices, and other passive optical components are distinct domain components with their own identity, typed ports, and applicable technical specification.
- They are not modelled as Splice records.
- Their internal optical transfer/continuity behavior is represented explicitly according to the component's type and versioned specification. This allows supported 1:N, N:1, or N:N optical relationships without inventing a multi-endpoint splice.
- Equipment ports and passive-component ports remain explicit endpoints. Active equipment behavior is not assumed to be a fixed passive internal optical path; its connectivity and service behavior are governed by the relevant equipment and logical-network models.

**Approved decision 6 — Termination, patching, and cross-connection**
- **FiberTermination** records the preparation/termination of a FiberEnd with a defined connector or termination interface; it does not by itself assert mating to another interface.
- **MatedConnection** records the explicit physical mating of two compatible ConnectorInterfaces, directly or through an identified adapter/coupler. It is distinct from both Splice and FiberTermination.
- Connector compatibility is validated against the applicable connector/interface specifications and profiles.
- A **Patch Connection** is an explicit physical connection established through a patch cord and its connector interfaces. The patch cord remains an identifiable cable/resource with its own ends; the model must not reduce the patch cord to an untraceable label between ports.
- **Cross-Connection** represents an explicit, compatible physical cross-connect between identified endpoints or interfaces. It is never inferred from co-location, shared rack/panel, or geometric proximity.
- Physical termination and patching do not by themselves establish a logical circuit assignment, service activation, or operational authorization; those remain separate domain decisions, including ADR-004.

**Approved decision 7 — Connectivity history, tracing, and optical tests**
- Physical connection relationships have stable identities and governed lifecycle/history. A re-splice, reconnection, reversal, or replacement is recorded as a new or superseding relationship/event with effective-time and transaction-time provenance as required; historical facts are not destructively overwritten.
- Where an endpoint is physically disconnected or a previous connection is removed, the applicable relationship is closed/superseded with attributable actor, time, reason/source, and evidence where required.
- Fiber continuity tracing follows explicit fiber identity and ends, splice relationships, MatedConnections between connectorized interfaces, the Patch Cord's internal fiber continuity, and versioned internal paths through passive components. FiberTermination records endpoint preparation only; PatchConnection and Cross-Connection are grouping records and add no physical continuity edge. Tracing must not infer continuity from cable membership, geometry, shared ducts, shared network segments, or co-location.
- Optical inspection and measurement records—including continuity, polarity, insertion-loss/OLTS, OTDR, connector inspection, and other applicable tests—are separate evidence/measurement records associated with the tested resource, path, connection, or representation version. A test result does not create, repair, or imply a physical connection.
- Test method, instrument identity/calibration where relevant, result, time, scope, and applicable specification/profile version must be traceable. Required tests and acceptance limits are selected by the governing technology, project, and workflow requirements rather than imposed as one universal rule.

**Consequences and constraints**
- The model can represent different cable constructions without forcing a single internal hierarchy.
- Physical continuity becomes explicit and traceable, while splices, terminations, connector mating, patching, and passive-component transfer remain semantically distinct.
- Ribbon mass-splicing is represented as a field operation containing multiple pairwise splice relationships.
- Referential integrity and compatibility must be enforceable; configuration may specialize technical rules but cannot bypass core identity and relationship integrity.
- The exact entity attributes, relationship cardinalities beyond the approved semantics, endpoint occupancy constraints, lifecycle transitions, and detailed catalogue/profile structures are intentionally deferred to the canonical domain-model refinement.
- This ADR does not define logical circuit allocation, service activation, or a physical database schema.

**Standards alignment and scope**
The following references inform the engineering concepts and interoperability direction. They do not prescribe AVERGEO's internal entity schema, universal endpoint taxonomy, or exact relationship implementation; those remain explicit product architecture decisions:
- ITU-T L.100 (01/2024), *Optical fibre cables for duct and tunnel application*: cable core make-up and construction forms, including tubes, ribbons, bundles, and other structures: https://www.itu.int/rec/T-REC-L.100
- IEC 60794-1-1:2023, *Optical fibre cables — Part 1-1: Generic specification — General*: generic geometrical, transmission, material, mechanical, ageing, climatic, and electrical requirements for optical fibre cables: https://webstore.iec.ch/en/publication/68873
- ITU-T L.400/L.12 (02/2022), *Optical fibre splices*: procedures and characteristics for single-mode/multimode fibre splicing, including ribbon mass splicing: https://www.itu.int/rec/T-REC-L.400-202202-I/en
- ITU-T G.671 (11/2025), *Transmission characteristics of optical components and subsystems*: transmission characteristics of optical components including connectors, splices, and branching components; it does not define AVERGEO's endpoint or connection schema: https://www.itu.int/rec/T-REC-G.671-202511-I/en
- ITU-T G.657 (08/2024), *Characteristics of a bending-loss insensitive single-mode optical fibre and cable*: fibre-specific bending performance: https://www.itu.int/rec/T-REC-G.657-202408-I
- IEC 61280-4-2:2024, *Fibre-optic communication subsystem test procedures — Part 4-2: Installed cabling plant — Single-mode attenuation and optical return loss measurements*: measurement of installed single-mode fibre cabling, including connectors, adapters, splices, and passive devices: https://webstore.iec.ch/en/publication/77134
- ITU-T L.402/L.36 (01/2015), *Single-mode fibre optic connectors*: connector types, applications, configurations, and optical/mechanical/environmental characteristics: https://www.itu.int/rec/T-REC-L.402-201501-I/en
- IEC 61300-1:2022+AMD1:2024+AMD2:2025 (consolidated Edition 5.2), *Fibre optic interconnecting devices and passive components — Basic test and measurement procedures — Part 1: General and guidance*: general guidance for tests and measurements on interconnecting devices, passive components, and splices: https://webstore.iec.ch/en/publication/110736

**Approved domain-model refinements (product-owner approval)**
- A FiberEnd cannot simultaneously participate in an active Splice and an active FiberTermination. Re-splicing/re-termination closes or supersedes the prior relationship and preserves temporal history. Connector mating occurs through the resulting ConnectorInterface and is a separate relationship.
- Active EquipmentPort, PassivePanelPort (including ODF/patch-panel ports), and PassiveComponentPort are distinct typed endpoint kinds with separately governed compatibility and occupancy policies.
- MatedConnection explicitly relates compatible ConnectorInterfaces, directly or through an identified adapter/coupler; it is distinct from Splice and FiberTermination.
- PatchConnection is a grouping/work record for the two MatedConnections made through an identified Patch Cord. It is not a third physical edge and must not duplicate continuity tracing.
- Cross-Connection groups/describes its physical realization; the underlying physical relationships remain authoritative and are not duplicated by the grouping record.

**Scenario catalogue approval (product-owner approval)**
- The product owner has approved the ADR-003 domain-validation scenario coverage, including DM-012–016 and DM-040–047, as the conceptual acceptance basis for the approved domain decisions and refinements.
- This approval confirms the scenario scope and expected domain outcomes only. It does not claim execution, passing results, implementation, or closure of ADR-003.

**Validation execution plan approval (product-owner approval)**
- The product owner has approved `Devops/architecture/adr-003-validation-execution-plan.md` as the planning basis for later execution of DM-012–016 and DM-040–047.
- Approval covers synthetic fixtures, execution sequence, assertions, evidence requirements, outcome criteria, and completion gates. It does not authorize implementation or database work, does not claim test execution, and does not close ADR-003.

**Required domain-validation evidence**
- Cable with tube-based construction and cable with direct fiber enumeration, both represented without forcing the same hierarchy.
- A Fiber retains its stable identity and exactly two stable FiberEnd identities when colour, number, ribbon membership/position, sequence, or physical-position identification attributes change under governed history.
- Valid continuous fiber path across compatible splice relationships.
- Co-located but unconnected fiber ends correctly produce a discontinuity.
- Incompatible endpoint/connector/splice combinations are rejected or explicitly quarantined for governed review.
- Multi-fiber closure and ribbon mass-splicing represented as an operation grouping individual pairwise splices.
- FiberTermination endpoint preparation followed by explicit MatedConnection to an equipment/ODF port; patch-cord continuity traversed through its two MatedConnections and internal fiber resource, without treating PatchConnection as an additional edge.
- Splitter or other passive component trace follows its specified internal optical paths without inventing splice records.
- Ribbon mass-splicing is represented by one SpliceOperation grouping individually validated pairwise Splice records.
- OTDR/OLTS/continuity measurements remain evidence and do not create connectivity when no valid physical relationship exists.
- FiberTermination and connector mating to an ODF/patch-panel port are distinct relationships with distinct identities and validation.
- Historical trace before and after splice replacement/reversal returns the correct connectivity for the selected effective time.
- Optical test records remain separate from connectivity and do not create a connection when no valid physical relationship exists.
- A FiberEnd cannot be simultaneously spliced and terminated; ODF/patch-panel, active equipment, and passive-component ports retain distinct endpoint types.
- Patch-cord continuity is traced through its two explicit mated ends and internal fiber resource once; PatchConnection/Cross-Connection grouping records do not create duplicate physical edges.
- Connector mating through direct connection or adapter is accepted only when the versioned interface compatibility rules permit it.

**Design review outcome (product-owner approval):** The canonical domain model, seven architectural decisions, subsequent refinements, and the explicitly approved scenarios DM-012–016 and DM-040–047 have been reviewed for design-level semantic consistency. DM-048 is a later proposed extension and is not included in that approval. The continuity model explicitly excludes FiberTermination as a connection edge and excludes PatchConnection/Cross-Connection grouping records from the physical trace graph. The design baseline is approved; implementation-level scenario execution remains deferred until implementation exists and is separately authorized. ADR-003 remains Open for that later validation gate. No code, database schema, migration, or runtime test is claimed.

### ADR-004 — Logical circuits, resource allocation and capacity

**Status:** Accepted at the architectural-design level; implementation validation deferred. See [the full ADR-004 record](adr-004-logical-circuits-allocation-capacity.md).  
**Approved scope:** Twelve decisions covering Circuit/Service separation, endpoints and logical paths, physical mapping, resource allocation, capacity, protection, lifecycle, change impact, monitoring, external integration, reporting/audit, and data integrity.

The detailed ADR-004 record is authoritative for the approved decisions and their consequences. Its validation and implementation gates remain deferred; approval does not claim that code, schema, runtime behavior, or tests exist.

**Required future evidence:** no-path and broken-continuity rejection; conflicting allocation prevention; reproducible time-scoped capacity; protection/diversity assessment; change-impact revalidation; integration reconciliation; and audit reconstruction.

### ADR-005 — Tenant, organization, authorization and audit context

**Status:** Accepted at architectural-design level — D1–D14 approved on 2026-11-29; implementation validation deferred. See [the full ADR-005 decision record](adr-005-tenant-organization-authorization-audit-context.md).  
**Approved direction:** One unified tenant-aware identity and authorization model with deployment-specific isolation profiles. Tenant is an independent security and governance boundary and does not replace legal or operational asset ownership under ADR-001. Deployment isolation profiles define common security outcomes without mandating one physical isolation architecture. The ADR does not select a database isolation mechanism, identity provider, authentication server, or authorization engine.

**Approved scope:** Fourteen decisions covering tenant boundaries; deployment isolation profiles; organizational hierarchy; identity, principal and membership separation; trusted authentication context; hybrid RBAC/ABAC; explicit resource scopes and inheritance; protected actions; delegation and separation of duties; machine identities; security-context propagation; security audit; privileged administration; and authorization governance.

**Validation boundary:** SEC-001–SEC-022 are decomposed as SECV-001–SECV-022 in G1-P0-SPEC-001 v1.0.0; approved specification only, Not Run. Implementation, schema design, migrations, and runtime validation remain separate and are not authorized.

### ADR-006 — Temporal history, provenance, correction and retention

**Status:** Accepted at architectural-design level; D1–D20 and 24 cross-decision invariants approved by the Product Owner on 2026-11-29. Implementation validation remains deferred.  
**Detailed decision record:** [ADR-006 — Temporal History, Provenance, Correction and Retention](adr-006-temporal-history-provenance-correction.md)

**Approved architectural direction**
- Governed temporal records with explicit provenance, correction links, and policy-governed retention.
- Distinguish valid/effective time, platform-controlled transaction/recorded time, event time, observation time, receipt time, and processing time where applicable.
- Apply bitemporal semantics to information classes requiring reconstruction of both effective history and platform knowledge; do not impose bitemporal storage on every field or object.
- Preserve source origin separately from authority; distinguish domain history, security audit, operational logs, and evidence records.
- Preserve prior assertions through attributable corrections and supersession, subject to lawful retention, legal hold, privacy, and erasure requirements.
- Support qualified historical reconstruction and derivation lineage without mandating universal event sourcing or a particular storage technology.

**Approval and validation boundary:** D1–D20 and all 24 cross-decision invariants are accepted at design level. TH-001–TH-024 remain proposed validation requirements and have not been executed. No implementation, schema, migration, or runtime-test authorization is granted.

### ADR-007 — Spatial representation, CRS and positional quality governance

**Status:** Accepted at architectural-design level — D1–D20 and 24 cross-decision invariants approved by the Product Owner on 2026-11-29. Implementation validation remains deferred.  
**Detailed decision record:** [ADR-007 — Spatial Representation, CRS and Positional Quality Governance](adr-007-spatial-representation-crs-governance.md)

**Approved architectural direction**
- Separate domain Asset identity, Spatial Feature, and Geometry Representation; allow multiple concurrent, versioned representations for distinct purposes and authorities.
- Govern geometry purpose, authority, acceptance, applicability, provenance, and temporal history independently; newest or most detailed geometry is not automatically authoritative.
- Make CRS definitions explicit and resolvable through a governed, versioned registry abstraction, including offline/local registry snapshots and scoped local engineering CRSs.
- Preserve source coordinates and distinguish CRS assignment/correction from coordinate transformation. Record coordinate-operation identity, parameters, area of use, epoch, required grids/resources, software/version, accuracy, and execution provenance.
- Preserve axis order, units, dimensionality, vertical reference, and coordinate epoch where applicable; do not guess missing CRS, epoch, or vertical-datum information.
- Evaluate geometry validity separately from spatial relationships, network topology, optical continuity, and logical connectivity. Spatial intersection, proximity, snapping, or shared coordinates never create network connectivity.
- Describe positional quality and uncertainty with evidence; apply acceptance thresholds through declared product/customer/workflow specifications rather than a universal product-wide tolerance.
- Preserve derived/display geometry lineage and apply ADR-006 temporal history and ADR-005 authorization/tenant boundaries.
- Treat raster, point-cloud, 3D, CAD/BIM, and linear-reference resources through appropriate spatial abstractions and dedicated module/technology decisions where required; do not force them into a simple 2D vector model.

**Approved scope:** D1–D20 and all 24 cross-decision invariants. The ADR defines conceptual spatial governance, not database schema, a fixed global CRS, a mandatory EPSG-only policy, a GIS library, transformation engine, or persistence technology.

**Validation boundary:** SP-001–SP-030 are future validation requirements and have not been executed. No implementation, schema, migration, runtime, integration, performance, or conformance-test authorization is granted. ADR-007 remains open for implementation evidence and closure review.

### ADR-008 — Import, validation and reconciliation

**Status:** Accepted at architectural-design level — D1–D24 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29. Implementation validation remains deferred; ADR closure is pending evidence review.  
**Detailed decision record:** [ADR-008 — Import, Validation and Reconciliation](adr-008-import-validation-reconciliation.md)

**Accepted architectural baseline**
1. All external and field-originated data that may affect authoritative domain records passes through a governed ingestion contract; successful receipt or parsing never makes data authoritative.
2. Source System, Source Dataset, Source Delivery, Source Record, Import Operation, and canonical Product Record/Asset remain distinct identities with explicit namespaces.
3. Source origin is distinct from scoped source authority. Authority is versioned and may vary by tenant, organization, domain, attribute, representation purpose, geography, and effective period.
4. Source packages and delivery metadata are preserved or integrity-verifiably referenced; mappings, transformations, validation profiles, and policy versions remain identifiable.
5. The canonical lifecycle separates receipt, inspection, staging, mapping, validation, matching, reconciliation, readiness, commit, partial commit, rejection/quarantine, cancellation, and expiry.
6. Identity matching is evidence-based and uncertainty-preserving. Geometry/proximity alone never proves identity; imports cannot implicitly merge, split, or supersede Assets.
7. Validation is layered across package, schema, references, domain, spatial, temporal/provenance, security, batch, and reconciliation rules, using versioned profiles and explainable findings.
8. Missing, null, unknown, invalid, and not-applicable values remain distinct. Invalid or unresolved records are isolated from authoritative state.
9. Reconciliation compares incoming assertions with authoritative state and classifies conflicts explicitly. No implicit authoritative overwrite or general last-write-wins behavior is permitted.
10. Commit is a separately authorized, server-side action that rechecks concurrency and policy assumptions. Atomicity boundaries are declared before execution; partial success is never an implicit fallback.
11. Stable idempotency identities prevent duplicate effects on retry and detect changed payloads under reused keys.
12. Accepted effects preserve ADR-006 temporal history and provenance, ADR-007 spatial source/operation lineage, and ADR-005 tenant/security context.
13. Source rights, classification, retention, quarantine, cancellation, and disposition remain governed; the ADR does not select implementation technology.

**Cross-ADR boundaries:** ADR-001 owns canonical identity and identity succession; ADR-005 owns trusted security context and authorization; ADR-006 owns temporal history, provenance, correction, and retention; ADR-007 owns spatial/CRS semantics. ADR-008 applies these contracts to ingestion and reconciliation without redefining them.

**Validation boundary:** IM-001–IM-030 are future validation requirements, not executed tests. No application code, API, schema, migration, ETL technology, runtime test, integration test, or conformance-test authorization is granted. ADR-008 remains open pending separately authorized implementation validation and evidence review.

### ADR-009 — Evidence and file storage abstraction

**Status:** Accepted at architectural-design level — D1–D24 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29. Implementation validation remains deferred; ADR closure is pending evidence review.  
**Detailed decision record:** [ADR-009 — Evidence and File Storage Abstraction](adr-009-evidence-file-storage-abstraction.md)

**Accepted architectural baseline**
1. Evidence Record identity, Evidence Version identity, binary bytes, content digest, filename, external URL, and storage locator are distinct concepts. Evidence identifiers are stable and opaque.
2. Governed evidence metadata and business relationships remain authoritative in the product domain; binary persistence is delegated through a deployment-neutral storage contract.
3. Storage adapters may support local managed filesystems, customer-managed storage, object storage, optional cloud adapters, and controlled offline media. No cloud vendor is mandatory.
4. Storage paths, object keys, and temporary access URLs are adapter details, never durable domain identity. Access links are scoped and temporary.
5. Finalized Evidence Versions are immutable. Replacement creates a new version/record, and approval remains attached to the exact version reviewed.
6. Content deduplication is an optimization only; it cannot collapse evidence identities, retention obligations, authorization boundaries, or leak cross-tenant content existence.
7. Cryptographic integrity checks use explicit algorithm identifiers and lifecycle verification. Integrity is not proof of authenticity, truth, or legal admissibility.
8. Upload, inspection, quarantine, technical validation, business review, approval, archival, and disposition are distinct lifecycle states and decisions.
9. Content type and structure are validated defensively; declared MIME type and filename extension are not trusted. Required inspection unavailable is not treated as passed.
10. Evidence relationships are typed and governed. Attachment alone does not prove a fact or create an Asset, topology, optical, circuit, or operational relationship.
11. Original content and derivatives remain distinguishable with derivation provenance. Large-file/resumable transfer and metadata/content consistency are explicit.
12. Tenant-safe authorization and security audit apply to every operation and adapter. Backup, restore, migration, retention, legal hold, and external references preserve the ADR-006 obligations.

**Cross-ADR boundaries:** ADR-005 owns tenant/security context and security audit; ADR-006 owns temporal provenance, retention, legal hold, and disposition; ADR-008 owns ingestion and reconciliation; ADR-009 owns evidence identity, versioning, binary content abstraction, integrity, and storage lifecycle.

**Validation boundary:** EV-001–EV-030 are future validation requirements, not executed tests. No storage adapter, API, schema, migration, vendor selection, security configuration, backup/restore test, migration test, or runtime validation is authorized. ADR-009 remains open pending separately authorized implementation validation and evidence review.

### ADR-010 — Offline synchronization and conflict lifecycle

**Status:** Accepted at architectural-design level — D1–D26 and 26 cross-decision invariants approved by Product Owner direction on 2026-11-29. Implementation validation remains deferred; ADR closure is pending evidence review.  
**Detailed decision record:** [ADR-010 — Offline Synchronization and Conflict Lifecycle](adr-010-offline-synchronization-conflict-lifecycle.md)

**Accepted architectural baseline**
1. Offline clients maintain local working state distinct from authoritative server state; sync transmits explicit typed operations, not blind database snapshots.
2. Each logical operation has a stable opaque idempotency identity distinct from session, batch, domain record, evidence, and acknowledgement identities.
3. Device/client identity is governed and distinct from user, tenant membership, and service identity.
4. Offline capabilities are scoped, bounded, and revalidated server-side at synchronization; revoked users/devices or changed permissions cannot commit queued protected operations.
5. Operation eligibility is declared by type and risk; observations, drafts, proposals, approvals, and online-only actions are distinguished.
6. Changes to existing records carry base-version/concurrency context; client clocks never establish authoritative transaction order.
7. Dependencies and ordering are explicit; unresolved required dependencies block affected operations.
8. Lifecycle distinguishes draft, queued, transmitting, received, validating, accepted, committed, rejected, conflicted, deferred, cancelled, and superseded.
9. Durable acknowledgements distinguish receipt, validation, acceptance, commit, rejection, conflict, deferral, and retryable transport failure.
10. Batch outcomes are explicit per operation; atomic groups remain atomic and partial commit is never implicit.
11. Authoritative effects require current server validation, ADR-008 reconciliation, and domain invariant checks.
12. Conflicts are classified by concurrency, field, relationship, identity, topology/continuity, allocation, authority, authorization, temporal, spatial, evidence, dependency, tombstone, and schema/policy causes.
13. No general last-write-wins or blind overwrite; automatic merge is limited to explicitly governed safe semantics.
14. Conflict resolution is authorized, attributable, reproducible, and preserves original operations and history.
15. Deletion propagation uses governed tombstones to prevent stale-client resurrection, subject to ADR-006.
16. Evidence metadata/content transfer follows ADR-009 identity, version, integrity, resumability, access, and retention rules.
17. Offline working sets/reference data are versioned and freshness-aware; current server policy and references govern commit.
18. Retry, interruption, replay, and restart preserve operation identity and known outcomes.
19. Queue, conflict, acknowledgement, snapshot, and tombstone retention/expiry are governed; unresolved work is not silently discarded.
20. User-visible status distinguishes local progress, server receipt, acceptance, and authoritative commit.
21. Air-gap package exchange uses the same operation, verification, replay, authorization, and reconciliation rules.

**Cross-ADR boundaries:** ADR-005 owns trusted security context and authorization; ADR-006 owns temporal history, provenance, retention, and erasure; ADR-008 owns ingestion, validation, reconciliation, and commit; ADR-009 owns evidence identity, content, integrity, and storage lifecycle. ADR-010 coordinates offline exchange without redefining those responsibilities.

**Validation boundary:** OS-001–OS-030 are future validation requirements, not executed tests. No client implementation, sync engine, API, schema, migration, transport, device-management system, CRDT, automatic-merge implementation, or runtime/security/concurrency testing is authorized. ADR-010 remains open pending separately authorized implementation validation and evidence review.
### ADR-011 — Optional modules and edition entitlement boundaries

**Status:** Accepted at architectural-design level — D1–D24 and 24 cross-decision invariants approved on 2026-11-29. Implementation validation deferred; ENT-001–ENT-030 are future validation requirements, not executed tests.  
**Detailed decision record:** [ADR-011 — Optional Modules and Edition Entitlement Boundaries](adr-011-optional-modules-edition-entitlement-boundaries.md)

**Approved decision baseline**
1. One product and one canonical domain model across editions and deployments; commercial packaging cannot redefine domain facts or integrity rules.
2. Deployment profile, edition, module, entitlement, tenant, organization, user/membership, permission, and deployment-provided capability are distinct dimensions.
3. A versioned capability catalogue defines stable capability IDs, module ownership, core/optional classification, dependencies, conflicts, version compatibility, deployment constraints, and lifecycle.
4. Core identity, security, history, integrity, evidence references, export, and migration safeguards are not optional.
5. Modules are bounded contexts with explicit versioned contracts; modular monolith boundaries do not imply microservices.
6. Edition bundles are versioned catalogue mappings. Pro and Enterprise remain commercial packages, not domain or security types; the final commercial matrix remains a separate release artifact.
7. Entitlements are explicit, attributable, tenant/deployment-scoped grants with effective time, expiry/perpetual status, compatibility, constraints, and lifecycle.
8. Entitlement is independent of ADR-005 authentication, tenant isolation, and authorization. Protected actions require both gates and available deployment capability.
9. Server-side enforcement covers APIs, jobs, imports, exports, integrations, reports, and offline synchronization; UI hiding is never a security or licensing boundary.
10. Capability evaluation is deterministic and reports distinct unavailable/denied states. Unknown or unverifiable grants cannot authorize new protected effects.
11. Mandatory dependencies are explicit, versioned, compatible, and acyclic; product/module/catalogue/API/data versions remain distinct.
12. Grant issuance, renewal, transfer, suspension, revocation, expiry, and reinstatement are governed and attributable.
13. Offline and air-gapped deployments can verify signed local grant artifacts under explicit trusted-time, staleness, renewal, and revocation policy.
14. Expiry and grace behavior are explicit policies, not universal defaults. New optional effects may be blocked without destroying customer data.
15. Module disablement, downgrade, and decommission preserve data, history, evidence, references, export, and legal-retention obligations.
16. Customer data portability is independent of continued optional-module entitlement.
17. Entitlement administration is tenant-safe and subject to privileged-access controls.
18. Quotas/metering are explicit, deterministic, auditable, and transaction-safe; feature flags remain rollout controls only.
19. Effective capability state and lifecycle changes are inspectable and audited without disclosing secrets or other tenants' data.

**Cross-ADR boundaries:** ADR-005 remains the authority for identity, tenant isolation, authorization, privileged administration, and security audit. ADR-006 governs temporal history/retention; ADR-009 governs evidence; ADR-010 governs offline exchange; ADR-012 governs persistence and migrations. Entitlement never replaces those controls.

**Validation boundary:** ENT-001–ENT-030 are future validation requirements, not executed tests. No entitlement service, licensing API, schema, migration, module packaging, signing/key system, or runtime/security/offline/air-gap test is authorized. ADR-011 remains accepted at architectural-design level and open for separately authorized implementation validation and evidence review.

### ADR-012 — Persistence, spatial/graph capabilities and migration strategy

**Status:** Accepted at architectural-design level — D1–D30 and 30 cross-decision invariants approved on 2026-11-29. Implementation validation deferred; PM-001–PM-030 are future validation requirements, not executed tests.  
**Detailed decision record:** [ADR-012 — Persistence, Spatial/Graph Capabilities and Migration Strategy](adr-012-persistence-spatial-graph-capabilities-and-migration-strategy.md)

**Approved technology and architecture direction**
1. One canonical relational transactional system of record owns committed domain state; files, caches, graph projections, search indexes, and analytics are not independent authorities.
2. PostgreSQL is the reference relational platform; PostGIS core is the reference spatial extension. Exact supported versions/extensions require a maintained compatibility matrix and implementation validation.
3. The initial reference planning target is PostgreSQL 18 with a compatible stable PostGIS 3.7.x release, subject to a fresh security/compatibility review before implementation. This is not a claim of tested compatibility.
4. Canonical topology remains explicit relational domain records. Core traversal uses governed relational/application queries; geometry never creates connectivity.
5. pgRouting is optional and workload-dependent. A separate graph database is not in the baseline and requires evidence plus a separate decision.
6. Large raster, point-cloud, imagery, CAD/BIM, 3D, and evidence payloads follow ADR-009 storage abstractions; relational persistence holds canonical metadata and references.
7. Tenant isolation applies to primary and derived persistence, spatial/graph queries, caches, jobs, exports, and backups under ADR-005. Physical isolation remains deployment-profile-specific.
8. Database constraints and domain validation jointly enforce invariants; concurrent identity, topology, connection, and allocation changes require atomic integrity protection.
9. Temporal persistence is selective under ADR-006; product-wide event sourcing is not required. Security audit, domain history, integration/sync records, and diagnostics remain distinct.
10. Derived graph/search/spatial/analytical projections are versioned, freshness-aware, and rebuildable. Analytical results do not silently mutate authoritative facts.
11. Schema/data migrations are versioned, attributable, ordered, preconditioned, restartable where applicable, and postcondition-validated.
12. Expand–migrate–validate–contract is the default compatible evolution strategy; production recovery prefers governed forward correction over assumed destructive rollback.
13. Database major upgrades are separate from application schema migrations and require exact extension compatibility review and rehearsal.
14. Destructive/high-risk migration requires verified backup and tested restore. Tenant, offline-client, and optional-module compatibility is explicit.
15. Installation, extension, backup, restore, and migration packages must support customer-controlled and air-gapped deployments.
16. Partitioning, sharding, separate graph/document stores, event brokers, distributed SQL, and microservices require evidence and separate governance where they alter architecture boundaries.

**Official technical reference basis:** PostgreSQL's official versioning policy describes a five-year major-version support period; its 2026-11-29 release table identifies PostgreSQL 18/17/16/15 as supported and PostgreSQL 14's final release as 2026-11-12. PostGIS 3.7.0 (released 2026-10-29) documents PostgreSQL 14–19 compatibility. These are dated planning inputs only; supported combinations must be rechecked at implementation/release time. See the detailed ADR for official links and scope notes.

**Cross-ADR boundaries:** ADR-001–ADR-004 own domain semantics; ADR-005 owns tenant/security; ADR-006 owns temporal history; ADR-007 owns spatial meaning/CRS/quality; ADR-008 owns ingestion/reconciliation; ADR-009 owns binary evidence storage; ADR-010 owns offline operation; ADR-011 owns modules/entitlements. ADR-012 selects persistence direction and migration governance without redefining those domain contracts.

**Validation boundary:** PM-001–PM-030 are future validation requirements, not executed tests. No database installation, schema/ORM, extension activation, migration tooling, benchmark, backup/restore drill, graph engine, or runtime/conformance testing is authorized. ADR-012 remains accepted at architectural-design level and open for separately authorized implementation validation and evidence review.

## 4. Implementation readiness and validation plan

The controlled execution plan is maintained in [Implementation Readiness & Validation Plan](../implementation-readiness-and-validation-plan.md). The accepted [G0 Baseline Integrity & Traceability Report](../g0-baseline-integrity-traceability-report.md), [ADR Invariant-to-Scenario Traceability Crosswalk](../adr-invariant-scenario-traceability-crosswalk.md), [Synthetic Fixture & Evidence Contracts](../synthetic-fixture-evidence-contracts.md), and [G1 P0 Scenario Scope Approval](../g1-p0-scenario-scope-approval.md) and [G1 P0 Scenario Specification](../g1-p0-scenario-specification.md) record the current acceptance baseline. These documents supplement, and do not replace, the priority order and individual ADRs in this register.

The plan defines:
- workstreams WS-0 through WS-7, preserving the dependency order and treating ADR-005 security/tenant boundaries as cross-cutting prerequisites;
- a validation coverage register for ID, DM, SEC, TH, SP, IM, EV, OS, ENT, and PM scenario families;
- deterministic synthetic fixture packs F-01 through F-11;
- validation evidence layers L0 through L5;
- approval gates G0 through G6 from baseline integrity through release authorization;
- a candidate MVP boundary and deployment-profile validation strategy;
- accountable roles, risk controls, deliverables, and the immediate documentation-only backlog.

**Current execution state (2026-12-06):** G0 — Baseline Integrity is **Passed**. G1 — Domain Acceptance is **Passed for documentation/specification scope** through G1-P0-SPEC-001 v1.0.0: 38 approved DM scenarios plus 18 IDV and 22 SECV decompositions, all with logical seed selectors, actor context, acceptance boundaries and evidence assertions. All 78 remain Not Run; no fixture datasets have been instantiated. P1/P2 and other future ADR requirement families retain their proposed status. Implementation, fixture instantiation, test execution, and release remain unauthorized.

**No code, schema, migration, installation, benchmark, runtime/security test, or production configuration is authorized by the plan.** Each such activity requires its own explicit scope and authorization.

### 4.1 G2 — Platform and Data Readiness

The G2 assessment is maintained in [G2 Platform and Data Readiness Assessment](../g2-platform-and-data-readiness-assessment.md), record **G2-READINESS-001 v0.1.0**.

- **Status:** OPEN / NOT PASSED.
- **Baseline:** PR #4 merge commit `43bbf7e0c8e38222044851c4384354cca939b438`.
- **Coverage:** 13 readiness domains spanning tenant/security boundaries, data authority, temporal retention, spatial governance, ingestion/reconciliation, evidence storage, offline/air-gap, persistence compatibility, deployment profiles, entitlements, threat boundaries, and operational resilience.
- **Required output:** named owners, data-governance registers, first-release deployment profile selection, compatibility requirements, architecture/security review findings, and explicit Product Owner acceptance.
- **Non-authorization:** no database installation, schema/ORM/migration, fixture generation/loading, test execution, benchmark, security test, deployment, or release is authorized.
- **Next gate:** G3 technical design may be proposed only after G2 has passed or bounded deferrals have been explicitly accepted.

G2 distinguishes accepted architectural semantics from the operational policies and technical evidence still required. The PostgreSQL/PostGIS direction remains the ADR-012 reference baseline; exact supported combinations require fresh upstream compatibility/security review and subsequent AVERGEO validation. No supported-version or deployment-profile claim is established by this assessment.

## 5. Approval, validation and closure workflow

1. Record the decision scope and explicit Product Owner approval; do not infer approval from a draft, recommendation, commit, or merge.
2. Keep accepted design decisions distinct from implementation validation requirements and execution evidence.
3. Plan validation scenarios with prerequisites, expected outcomes, evidence, and an explicitly authorized execution scope.
4. Record each validation result as Not Run, Passed, Failed, or Blocked; a planned scenario is not a test result.
5. Update the canonical domain model and traceability matrix only when approved decisions change their semantics, and preserve source-study traceability.
6. Close an ADR only after its separately defined validation/closure criteria have been reviewed and accepted.

**No implementation or test execution begins solely because an ADR is accepted or a validation scenario is documented.**
