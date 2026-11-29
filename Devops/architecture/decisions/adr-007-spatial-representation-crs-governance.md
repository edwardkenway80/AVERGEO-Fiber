# AVERGEO Fiber — ADR-007: Spatial Representation, CRS and Positional Quality Governance

**Status:** Accepted at architectural-design level — D1–D20 and 24 cross-decision invariants approved by Product Owner direction on 2026-11-29; implementation validation deferred.  
**Priority:** P1  
**Decision owner:** Product Owner  
**Scope:** Spatial feature identity and references; geometry representations and their purposes; coordinate reference systems (CRS); coordinate operations; dimensionality; positional quality and uncertainty; geometry validation; spatial metadata; spatial API interoperability; and spatial-history governance.  
**Dependencies:** ADR-001, ADR-005, ADR-006  
**Related ADRs:** ADR-002, ADR-003, ADR-004, ADR-008, ADR-009, ADR-010, ADR-012  
**Implementation boundary:** This ADR defines product-level domain and governance rules. It does not select a database, GIS library, CRS registry vendor, projection, national grid, geometry storage format, API framework, spatial index, or implementation schema.

## 1. Context

AVERGEO Fiber manages infrastructure across different countries, operators, source systems, survey methods, engineering disciplines, deployment profiles, and data-quality levels. Spatial information may originate from GNSS surveys, total stations, engineering drawings, CAD/BIM models, legacy GIS, imagery, LiDAR, construction records, field observations, or external network systems.

These sources do not necessarily share:
- a coordinate reference system, datum, realization, coordinate epoch, axis order, units, or dimensionality;
- a positional accuracy, precision, measurement method, or confidence level;
- a geometry purpose or authority, such as design, surveyed, construction, accepted as-built, schematic, or generalized display;
- a geometry type or representation scale;
- a common update cycle, source authority, or temporal validity.

A single geometry field, a hard-coded SRID, or an implicit display-time reprojection cannot safely represent these differences. Nor can geometry be allowed to become a substitute for the product's explicit physical or logical network relationships.

The product must answer, with traceable evidence:
- Which real-world or domain subject does this spatial representation describe?
- What does the geometry represent, and for which purpose and time is it valid?
- In which CRS, datum/reference frame, coordinate epoch, axis order, units, and dimensions are its coordinates expressed?
- Which coordinate operation produced a transformed representation, using which parameters, resources, software, and stated accuracy?
- What is known—and not known—about positional quality and uncertainty?
- Was the geometry structurally valid and fit for a specific workflow?
- Is a displayed or derived geometry authoritative, accepted, source-preserved, or merely a visualization?
- Can the original spatial evidence and the platform's subsequent transformations or corrections be reconstructed?

## 2. Architectural foundations and boundaries

1. **ADR-001:** Asset identity is independent of geometry, external identifiers, and mutable attributes. A geometry change does not by itself create, merge, split, or replace an Asset.
2. **ADR-002:** Network Nodes and Segments and their explicit graph relationships own physical topology. Spatial intersection, proximity, snapping, shared coordinates, or shared geometry never establish network connectivity.
3. **ADR-003:** Fiber endpoints, splices, terminations, patching, and passive optical paths own physical optical continuity. A spatial representation does not create an optical connection.
4. **ADR-004:** Logical circuits, services, allocations, and protection relationships remain distinct from spatial features and physical geometry.
5. **ADR-005:** Tenant boundaries, authorization, trusted actor context, and security audit govern access to spatial records and evidence.
6. **ADR-006:** Spatial assertions, versions, source lineage, transformations, corrections, effective time, recorded time, retention, and reconstruction follow the temporal and provenance contract.
7. **ADR-008:** Import staging, mapping, validation, reconciliation, and commit behavior are governed by ADR-008. ADR-007 defines the spatial meaning and minimum spatial-quality contract that an import must preserve.
8. **ADR-009:** Binary evidence such as survey files, point clouds, imagery, CAD/BIM files, and transformation grids is governed by the evidence/file-storage abstraction. A domain record must not depend on a machine-local file path.
9. **ADR-012:** Persistence and implementation technology choices remain deferred to the relevant technology decision.

The GIS & Spatial Reference capability owns spatial representation and coordinate-reference semantics. It does not own Asset identity, network connectivity, optical continuity, circuit assignment, or authorization policy.

## 3. Decision drivers

- CRS identity must be explicit, resolvable, and independent of a numeric SRID alone.
- Source coordinate values and their original spatial evidence must not be silently overwritten by transformations.
- Multiple simultaneous geometries and representations must be supported where the real-world subject and workflow require them.
- Geometry purpose, authority, temporal validity, and acceptance must be explicit.
- Coordinate transformations must be reproducible and their limitations visible.
- Unknown, ambiguous, or incomplete CRS information must not be guessed.
- Dimensionality, vertical reference, coordinate epoch, axis order, units, and precision must not be lost silently.
- Positional quality must be described and evaluated against a use-case-specific specification, not an invented universal threshold.
- Geometry validity, spatial relationships, physical network topology, and optical connectivity must remain separate concepts.
- Spatial data must remain interoperable across Pro Local, Enterprise On-Premises/Air-Gapped, Dedicated/Private Cloud, and Cloud SaaS.
- The product must remain usable without mandatory external CRS services or online access.
- Historical reconstruction, access control, correction, retention, and data lineage must remain consistent with ADR-005 and ADR-006.

## 4. Options considered

### Option A — Governed spatial representation model (selected)

Represent spatial features and geometry representations explicitly, associate every coordinate set with a defined CRS, retain source and transformation provenance, govern purpose and authority, and evaluate positional quality against declared workflow specifications.

**Advantages:** Supports multiple sources, geometry purposes, CRS diversity, historical reconstruction, offline operation, and controlled interoperability without confusing geometry with network semantics.

**Trade-offs:** Requires explicit metadata, validation profiles, and governance of transformations and geometry acceptance.

### Option B — One geometry and one fixed CRS per Asset

Store one geometry per Asset in one product-wide CRS and replace it whenever new information arrives.

**Rejected because:** It conflates identity and representation, loses simultaneous design/survey/as-built views, cannot preserve source CRS semantics, and makes source comparison and historical reconstruction unreliable.

### Option C — Preserve source files and reproject only for display

Keep unmanaged source geometry and apply ad hoc transformations when rendering or querying.

**Rejected because:** It leaves spatial semantics implicit, makes analytical results difficult to reproduce, hides transformation uncertainty, and cannot provide a consistent authoritative spatial contract.

### Option D — Treat every geometry as an independent Asset

Create a new Asset identity for each geometry version or representation.

**Rejected because:** A geometry representation is not necessarily a real-world asset. This would fragment identity and confuse spatial revisions with physical asset succession.

## 5. Approved architectural decisions

### D1 — Separate domain identity, spatial feature, and geometry representation

An Asset or other domain subject retains its identity independently of its spatial representations. A spatial feature is a governed description of a real-world or conceptual subject for a defined spatial purpose. A geometry representation is a particular coordinate-based shape associated with that feature.

The model must not require every Asset to have geometry, and it must not assume that every geometry is an Asset. A spatial feature may refer to an Asset, Network Node, Network Segment, facility, administrative feature, project object, or another governed subject through an explicit typed relationship.

### D2 — Support multiple concurrent spatial representations

A subject may have multiple spatial representations at the same time where they serve distinct purposes, scales, dimensions, sources, or authority levels. Examples include design, construction, surveyed, accepted as-built, schematic, generalized, and display representations.

Representations must not overwrite one another merely because one is newer. Selection of a representation for a workflow must use an explicit purpose, applicability, authority, status, and temporal context.

### D3 — Govern geometry purpose, authority, and acceptance independently

Every governed geometry representation must identify its intended purpose and its authority/acceptance state. Purpose and authority are separate dimensions.

A survey-derived geometry is not automatically an accepted as-built representation. A contractor submission is not automatically an authoritative operational baseline. A generalized or cartographic geometry must not silently replace an engineering or operational representation.

Acceptance authority is defined by the relevant organizational and workflow policy. The product must record the accountable actor, decision, scope, time, and evidence. It must not impose one universal approval role for all customers or jurisdictions.

### D4 — CRS is explicit metadata, not a numeric SRID assumption

Every coordinate set used as governed spatial data must be associated with an explicit CRS definition or a clearly declared unresolved CRS state. A numeric SRID alone is not a sufficient cross-system CRS contract.

A CRS reference must preserve, where applicable:
- authority or registry identifier and code;
- registry/version information where relevant;
- the resolved CRS definition or a versioned definition snapshot;
- CRS type and dimensionality;
- datum/reference frame and coordinate system;
- axis definitions, directions, order, and units;
- vertical component or compound CRS information;
- coordinate epoch or dynamic reference-frame context where applicable.

The product must not mandate EPSG as the only authority, a single global CRS, a country-specific projection, or a single numeric SRID across all deployments.

### D5 — CRS registry and resolution must support offline and governed operation

The product must use a governed CRS catalogue/registry abstraction. CRS identifiers should resolve through recognized authorities where available, while allowing explicitly governed local or engineering CRSs when no suitable registered CRS exists.

The registry must support versioned definitions, aliases, deprecation/supersession status, source authority, and provenance. A deployment may maintain a locally packaged registry snapshot so that disconnected and air-gapped installations can resolve approved CRS definitions without a live internet dependency.

A CRS code must not be assumed to have identical semantics across arbitrary registries or undocumented local conventions. Local engineering systems must be explicitly defined and scoped; an unknown local grid must not be relabelled as a familiar EPSG code.

### D6 — Preserve source coordinates and distinguish assignment from transformation

The product must distinguish:
- declaring or correcting the CRS metadata associated with existing coordinate values;
- transforming coordinate values from one CRS to another;
- deriving a new geometry from other spatial inputs.

Assigning a CRS label does not transform coordinate values. A transformation changes coordinate values and must be represented as a distinct, traceable operation.

Original source coordinate values and source geometry evidence must be preserved according to the retention policy. Correcting a mistaken CRS declaration must not be disguised as a coordinate transformation or erase the original assertion.

### D7 — Coordinate operations must be explicit, qualified, and reproducible

A coordinate transformation or conversion must identify, as applicable:
- source and target CRS;
- coordinate operation identity and method;
- operation parameters or executable pipeline reference;
- area of use and applicability constraints;
- required coordinate epoch or time-dependent parameters;
- required grid files or other external resources and their versions/checksums;
- software/library and relevant version;
- operation execution time and accountable process/actor;
- stated or estimated operation accuracy and any known limitations;
- input and output representation identities.

Operation selection must consider the location, epoch, dimensionality, required accuracy, and availability of required resources. The product must not silently select an unsuitable operation merely because it is available.

If multiple operations are possible and the difference is material to the workflow, the system must expose the choice or require a governed policy. If the necessary grid or operation resource is unavailable, the operation must fail or be explicitly downgraded under an approved quality policy; it must not silently substitute an undocumented lower-accuracy operation.

### D8 — Support dynamic reference frames and coordinate epochs where applicable

The model must be capable of representing dynamic CRS/reference-frame semantics and coordinate epoch where the source CRS or required operation depends on time, including relevant geodetic movement.

Coordinate epoch is not the same as observation time, survey date, transaction time, or geometry valid time. These temporal concepts must remain separately represented in accordance with ADR-006.

The product must not require coordinate epochs for static CRSs or workflows where the information is not applicable. Missing epoch information must be disclosed when it materially affects transformation suitability.

### D9 — Axis order, units, and coordinate tuple semantics must be unambiguous

Coordinate tuples must be interpreted using the axis definitions, order, directions, units, and dimensionality of their declared CRS.

Interchange formats and APIs must declare their coordinate conventions and honor the contract of the selected standard/profile. The product must not assume that every geographic coordinate tuple is longitude/latitude or that every projected tuple is expressed in metres.

Any axis-order or unit normalization at an API or adapter boundary must be explicit, deterministic, and tested. It must not mutate the authoritative source coordinate values without recording a derived representation or transformation.

### D10 — Dimensionality and vertical referencing must be explicit

The model must distinguish 2D, 3D, and other supported coordinate dimensions where required by the spatial subject and workflow. Z values must not be assumed to represent height above mean sea level or any specific vertical datum.

Where elevation/height is meaningful, the vertical CRS or vertical reference, units, and height type (for example ellipsoidal or gravity-related height) must be identified when known and required. Compound CRS and vertical transformations must be supported where the selected operation and workflow require them.

A missing or unknown vertical reference must be declared as such; it must not be silently interpreted as a known elevation datum.

### D11 — Geometry type and representation dimensionality must follow the subject and use case

The product must support appropriate geometry types and dimensions for the governed use cases, including point, curve/line, surface/polygon, and collections, with 3D or measured coordinates where justified.

No universal geometry type may be imposed on all asset classes. Geometry constraints must be declared by the relevant feature type, representation purpose, and workflow profile.

Schematic, generalized, cartographic, and engineering representations may use different geometric forms, but their semantics and limitations must be explicit. A schematic line is not proof of a surveyed physical route.

### D12 — Geometry validity, spatial relations, and network topology are separate validation domains

Geometry structural validity (such as coordinate structure, ring closure, self-intersection rules, and geometry-type constraints) must be evaluated separately from:
- spatial relationships such as overlap, containment, distance, or intersection;
- domain-specific spatial constraints;
- Network Node/Segment graph validity under ADR-002;
- optical continuity under ADR-003;
- logical connectivity and allocation under ADR-004.

A geometry intersection, shared vertex, overlap, proximity, snapping operation, or matching coordinate must never create or imply a physical network edge, splice, termination, patch connection, circuit mapping, or service activation.

Spatial topology checks may identify candidates or exceptions for review, but authoritative network relationships require explicit domain operations and permissions.

### D13 — Geometry validation must be profile-driven and purpose-aware

Validation rules must be selected according to geometry type, representation purpose, feature class, source specification, jurisdiction/customer profile, and workflow.

The validation contract must distinguish at least:
- structural/encoding validity;
- CRS and coordinate-range consistency;
- dimensionality and required ordinate checks;
- feature-type and geometry-type constraints;
- domain-specific spatial constraints;
- positional-quality fitness;
- transformation suitability;
- temporal and provenance completeness.

The product must not impose one universal tolerance, minimum accuracy, topology rule, or coordinate range for all countries, networks, scales, and workflows. A validation result must disclose the ruleset/version, inputs, result, severity, and any limitations.

### D14 — Positional quality and uncertainty must be explicit and evidence-based

Where positional quality is material, a geometry or dataset must be able to carry quality information such as:
- estimated horizontal and vertical accuracy or uncertainty, separately where applicable;
- measurement method and instrument/source;
- confidence level or statistical interpretation when known;
- sample size, evaluation method, and quality measure;
- survey date/observation time and responsible party;
- control/reference data and adjustment information where applicable;
- scale, resolution, precision, and known limitations;
- quality assessment result and the specification against which it was evaluated.

Precision, resolution, accuracy, and uncertainty are distinct concepts and must not be used interchangeably. Unknown quality must be represented as unknown, not as zero error or assumed compliance.

The product must not fabricate accuracy from coordinate decimal places, file format, source reputation, or successful geometry validation.

### D15 — Quality thresholds are governed by product specifications and use cases

The product may define reusable quality measures and validation profiles, but acceptance thresholds must be set by a declared product specification, customer/jurisdiction profile, or workflow requirement.

ISO 19157-1 provides principles for describing, evaluating, and reporting geographic-data quality; it does not prescribe one universal minimum acceptable accuracy for all datasets. Therefore AVERGEO Fiber must not claim a universal positional-accuracy threshold from that standard.

A quality result must identify whether it is measured, estimated, inherited from a source, derived by a transformation, or unknown. It must not collapse these categories into one unqualified score.

### D16 — Derived, generalized, and display geometries must retain lineage

A geometry derived from another geometry, dataset, network, or analytical process must retain lineage to its inputs and transformation/derivation method, including relevant software/ruleset versions and time.

A display geometry, generalized geometry, map tile, cached geometry, or spatial index representation is a derived view and must not silently become the authoritative geometry.

If a derived representation cannot be reproduced because its source inputs, transformation resources, or processing definition are no longer available, the product must disclose that limitation. It must not claim full reproducibility.

### D17 — Spatial history follows ADR-006 and preserves prior representations

Changes to geometry, CRS metadata, purpose, authority, quality, transformation, or acceptance must be historically traceable under ADR-006.

The product must distinguish effective/valid time from platform-controlled transaction/recorded time, and preserve source observation/survey time separately where applicable. A backdated correction must not erase what the platform previously recorded or knew.

A newly accepted geometry representation does not automatically delete, overwrite, or invalidate other representations. Supersession, correction, retirement, and retention must be explicit and attributable.

### D18 — Spatial APIs and exports must declare CRS and coordinate semantics

Spatial APIs and export contracts must declare the CRS of every geometry-valued payload or collection using an interoperable identifier/representation supported by the applicable standard and profile.

The API contract must specify axis order, units, dimensionality, default CRS, supported output CRSs, and behavior for unsupported or ambiguous CRS requests. A transformation requested for presentation must not alter the authoritative stored representation.

Adapters must follow the selected encoding/API standard rather than assume one coordinate convention across GeoJSON, GML, WKT, CAD/BIM, and other formats. CRS metadata must not be silently dropped during export.

### D19 — Spatial data governance must be deployment-neutral and tenant-safe

The same spatial semantics and validation principles apply across Pro Local, Enterprise On-Premises/Air-Gapped, Dedicated/Private Cloud, and Cloud SaaS. Deployment profiles may differ in registry distribution, processing resources, external connectivity, storage adapters, and operational controls, but must not create divergent domain meaning.

All spatial features, geometry representations, evidence references, CRS catalogue access, transformation jobs, and exports remain subject to ADR-005 authorization and tenant boundaries. A CRS definition may be shared as reference data where policy allows, but customer spatial data and transformation evidence must not leak across tenants.

### D20 — Raster, point-cloud, 3D, and linear-reference scope is explicit

The spatial architecture must not assume that all spatial information is a simple 2D vector geometry.

Raster/coverage, imagery, point clouds, meshes, 3D scenes, CAD/BIM representations, and linear referencing may be supported through separately governed spatial-data abstractions and optional modules. Their storage, tiling, processing, licensing, scale, performance, and evidence lifecycle are not fully specified by this ADR and must be addressed by dedicated module/technology decisions where needed.

Where these resources expose coordinate-based positions, they must preserve applicable CRS, dimensionality, epoch, provenance, quality, and transformation semantics. A raster cell, point-cloud point, BIM object, or linear reference must not be forced into a misleading vector-geometry representation merely to fit the core spatial feature model.

## 6. Cross-decision invariants

The following invariants apply across the decisions above:

1. A domain Asset identity is not a geometry identity.
2. A geometry representation does not create a new Asset unless a separate governed asset-identity decision requires it.
3. A subject may have multiple concurrent geometry representations with distinct purposes or authority.
4. No geometry representation is authoritative merely because it is the newest, most detailed, or easiest to display.
5. Every governed coordinate set has an explicit CRS association or an explicit unresolved-CRS state.
6. A numeric SRID alone is not a sufficient interoperable CRS definition.
7. CRS assignment and coordinate transformation are different operations.
8. Original source coordinates and source evidence are preserved according to retention policy.
9. Every performed coordinate transformation has traceable source/target CRS and operation provenance.
10. A transformation is not considered suitable solely because a software library can execute it.
11. Required grid resources, coordinate epochs, area-of-use limits, and accuracy constraints must be considered before transformation.
12. Axis order, units, and dimensionality are interpreted from the declared CRS and encoding contract.
13. Z is not assumed to be a known vertical height without an identified reference.
14. Unknown CRS, epoch, vertical datum, or positional quality is represented as unknown when material; it is never guessed.
15. Geometry validity does not establish positional accuracy or fitness for use.
16. Positional accuracy is not inferred from coordinate decimal places or display resolution.
17. Quality thresholds are profile/specification-driven, not universal product constants.
18. Geometry intersection, proximity, overlap, containment, or snapping does not establish network connectivity.
19. Physical graph, optical continuity, logical connectivity, and spatial relations remain separately governed.
20. Derived/display geometries retain lineage and cannot silently become authoritative.
21. Geometry and CRS changes are historically traceable under ADR-006.
22. Spatial data and operations remain subject to tenant isolation and authorization under ADR-005.
23. Spatial validation and transformation must be reproducible to the extent that inputs, definitions, resources, and software records are retained; limitations must be disclosed.
24. No implementation technology, fixed global CRS, database SRID policy, or universal accuracy threshold is selected by this ADR.

## 7. Domain concepts and minimum conceptual attributes

This section defines conceptual information, not database tables or a physical schema.

### 7.1 Spatial Feature

A governed spatial description of a real-world, domain, or conceptual subject.

Conceptual information:
- stable spatial-feature identity;
- typed subject reference where applicable;
- feature class/type and catalogue version;
- descriptive and classification metadata;
- spatial representations and their purposes;
- source/authority and temporal references;
- lifecycle/status and provenance.

A Spatial Feature may be associated with a domain Asset, Network Node, Network Segment, facility, project object, or external feature. It does not replace the identity of the referenced subject.

### 7.2 Geometry Representation

A versioned spatial representation of a Spatial Feature.

Conceptual information:
- stable representation identity and version;
- geometry type and coordinate dimension;
- coordinate values or a governed reference to the representation resource;
- CRS reference and coordinate epoch where applicable;
- purpose, scale/resolution, authority, and acceptance state;
- source, observation time, valid time, and recorded time;
- positional-quality description and validation results;
- derivation/transformation lineage;
- supersession/correction relationship and retention classification.

### 7.3 CRS Definition and Registry Entry

A governed definition of a coordinate reference system.

Conceptual information:
- authority/registry and identifier;
- registry version or definition version where available;
- CRS type and coordinate-system definition;
- datum/reference frame and coordinate system;
- axes, directions, order, and units;
- vertical/compound components where applicable;
- dynamic/static status and epoch requirements;
- definition encoding/reference, such as a standards-conformant WKT representation;
- source authority, validity, status, and provenance.

A WKT string alone must not be treated as a complete registry/provenance record. ISO 19162 explicitly notes that WKT may omit source metadata and applicability information.

### 7.4 Coordinate Operation

A governed operation that transforms or converts coordinates between CRS definitions.

Conceptual information:
- operation identity and method;
- source/target CRS;
- parameters/pipeline and applicability area;
- epoch requirements and time-dependent parameters;
- required grids/resources and integrity/version identifiers;
- software/engine and version;
- stated accuracy and limitations;
- execution provenance and input/output representation references.

### 7.5 Positional Quality Assessment

A recorded assessment of the fitness or quality of a spatial representation for a defined purpose.

Conceptual information:
- subject representation and dataset scope;
- quality measure, unit, and evaluation method;
- measured/estimated/inherited/derived/unknown classification;
- observed result and confidence/statistical interpretation where available;
- reference/control dataset and sample information;
- specification/profile and version;
- evaluation actor/process, time, result, and limitations.

## 8. Governance rules and operational boundaries

### 8.1 Unknown and ambiguous CRS

If the source CRS is unknown, contradictory, or cannot be resolved reliably, the source coordinates must remain explicitly unresolved and must not be treated as if they were in the project's display CRS. The data may be staged or quarantined under ADR-008 until a qualified resolution is supplied.

If a local engineering grid is documented but not registered by a recognized authority, it may be represented through a governed local CRS definition with clear scope, parameters, authority, and provenance. It must not be assigned a misleading EPSG identifier.

### 8.2 Transformation resource failure

If an operation requires a grid file, datum resource, epoch, or other dependency that is unavailable or outside its applicability area, the transformation must be blocked or handled through a specifically approved lower-quality workflow. The result must expose the deviation and quality impact.

### 8.3 Geometry repair and snapping

Automatic repair, simplification, snapping, densification, precision reduction, or coordinate rounding creates a changed or derived representation. The operation must preserve the original representation and record its method, parameters, scope, and effect.

A repair routine must not silently alter an accepted operational geometry. Snapping for cartographic convenience must not mutate authoritative network node identity or create graph edges.

### 8.4 Geometry and network topology

Spatial checks may report candidate gaps, overlaps, crossings, or near-coincident endpoints. They may assist an authorized user in proposing a topology correction. The graph change itself must be executed through the explicit Network Node/Segment and connectivity rules under ADR-002 and relevant ADR-003 rules.

### 8.5 Accuracy and uncertainty

A geometry with unknown positional accuracy may still be useful for visualization or preliminary planning if the workflow permits it. It must not be silently accepted for a precision-critical survey, construction, safety, or engineering workflow whose specification requires evidence that is missing.

### 8.6 Retention and deletion

Spatial history and original evidence are subject to ADR-006 retention, legal-hold, privacy, and erasure policy. This ADR does not declare every original coordinate or geometry immutable forever. Any lawful erasure or restricted-retention action must preserve permitted audit/provenance evidence and comply with the applicable policy.

## 9. Standards and interoperability references

The following standards inform the conceptual model. They are not all mandatory product certifications, and their existence does not mean that AVERGEO Fiber is conformant or certified.

1. **ISO 19111:2019 — Geographic information — Referencing by coordinates**, including applicable amendments. It defines the conceptual schema and minimum information for CRS and coordinate operations, including dynamic reference-frame concepts. ISO's catalogue reported the 2019 edition as reviewed and confirmed in 2024. It informs CRS and coordinate-operation semantics; it does not prescribe AVERGEO's registry vendor, database schema, or one global CRS.
2. **OGC Abstract Specification Topic 2 — Referencing by coordinates**, aligned with ISO 19111:2019 and its amendments. It informs the coordinate-reference conceptual model.
3. **ISO 19162:2019 — Geographic information — Well-known text representation of coordinate reference systems**, including Amendment 1:2023; and **OGC CRS WKT 2.1.11**. These define text representations for CRS and coordinate-operation definitions. WKT is an encoding, not a complete substitute for registry provenance, applicability, or source metadata.
4. **ISO 19157-1:2023 — Geographic information — Data quality — Part 1: General requirements.** It informs the description, evaluation, and reporting of geographic-data quality. It does not set one universal minimum accuracy or acceptance threshold.
5. **ISO 19115-1:2014 — Geographic information — Metadata — Part 1: Fundamentals**, including amendments 1:2018 and 2:2020. It informs geographic metadata. As of this ADR date, ISO/CD 19115-1 (Edition 2) is under development; the draft must not be treated as a published replacement.
6. **ISO 19107:2019 — Geographic information — Spatial schema.** It informs spatial geometry and spatial-schema concepts; it does not define the product's network graph semantics.
7. **ISO 19112:2019 — Geographic information — Spatial referencing by geographic identifiers.** It informs location referencing through geographic identifiers and gazetteer concepts, complementary to coordinate referencing under ISO 19111.
8. **OGC API — Features, Part 1: Core and Part 2: Coordinate Reference Systems by Reference.** Part 1 defines core feature API behavior and a WGS 84 longitude/latitude default; Part 2 extends support for other CRS identifiers by reference. These standards inform API interoperability, not the internal canonical storage CRS.
9. **OGC GeoPackage Encoding Standard.** It provides an interoperable SQLite-based container with explicit spatial reference system metadata. It may be relevant to future exchange/offline packaging but is not selected as the product's authoritative persistence technology.
10. **INSPIRE Data Specification on Coordinate Reference Systems — Technical Guidelines (2024).** These provide an EU-specific harmonized data specification and implementation guidance. Their technical guidelines are not universal legal obligations outside their applicable INSPIRE context and do not define the product's global CRS policy.

## 10. Consequences

### Positive

- Multiple geometry purposes and sources can coexist without fragmenting Asset identity.
- CRS and coordinate-operation semantics become explicit and auditable.
- Source coordinates, derived geometries, and accepted operational representations remain distinguishable.
- Quality claims can be evaluated against declared use cases instead of assumed from display precision.
- Spatial intersections and proximity cannot corrupt network topology or optical connectivity.
- Offline and air-gapped deployments can use controlled registry and transformation-resource packages.
- Spatial history aligns with ADR-006 and tenant/access rules align with ADR-005.

### Costs and trade-offs

- More metadata and governance are required for authoritative spatial workflows.
- CRS registry snapshots, transformation resources, and software versions need lifecycle management.
- Multi-representation storage and historical reconstruction increase complexity.
- Some legacy sources will remain unresolved or low-confidence until their CRS and quality evidence is established.
- A complete spatial-quality profile cannot be defined universally in this ADR; customer and workflow specifications remain necessary.

### Risks and mitigations

| Risk | Mitigation |
|---|---|
| Incorrect CRS assignment | Separate assignment from transformation; require evidence and explicit unresolved state. |
| Wrong transformation operation | Record operation, area, epoch, grids, accuracy, and software; block unsuitable operations. |
| Axis-order or unit confusion | Declare CRS/encoding conventions at boundaries and validate adapters. |
| Unknown vertical datum | Preserve as unknown; do not infer height semantics. |
| Geometry treated as network connectivity | Enforce separate graph/optical domain operations; spatial checks only propose candidates. |
| Multiple representations create ambiguity | Require purpose, authority, acceptance, temporal applicability, and explicit selection policy. |
| Quality metadata is mistaken for guaranteed accuracy | Record method, uncertainty, specification, and assessment limitations. |
| Offline deployment lacks CRS resources | Package approved registry snapshots and required transformation resources with version/integrity metadata. |
| Derived geometry becomes authoritative accidentally | Preserve lineage and explicit acceptance state; separate display/cache/index representations. |
| Tenant leakage through spatial operations | Apply ADR-005 authorization and tenant context to queries, jobs, exports, and evidence. |

## 11. Validation requirements — not yet executed

The following scenarios are future validation requirements. They are not implementation tests, do not imply implementation exists, and have not been executed.

| ID | Scenario | Expected architectural behavior |
|---|---|---|
| SP-001 | One Asset has design, survey, and accepted as-built geometries | Distinct representations coexist; identity remains unchanged; purpose and authority are explicit. |
| SP-002 | Geometry is revised without changing the physical Asset | New representation/version is recorded; Asset identity is retained. |
| SP-003 | Asset has no known geometry | Asset remains valid; no synthetic geometry is required. |
| SP-004 | Geometry exists without a managed Asset | It may be represented as a separately governed spatial feature with explicit subject semantics. |
| SP-005 | Import with a recognized CRS identifier | CRS definition resolves through the configured registry/catalogue and is recorded with provenance. |
| SP-006 | Same numeric code appears under different authorities or registry contexts | Ambiguous identifiers are not treated as interchangeable; authority and version are retained. |
| SP-007 | Source CRS is unknown | Coordinates remain unresolved/quarantined; no guessed reprojection occurs. |
| SP-008 | Local engineering grid has documented parameters but no EPSG code | A governed local CRS definition is supported without inventing an authority code. |
| SP-009 | CRS metadata is corrected but coordinates are unchanged | The correction is recorded as a metadata/interpretation correction, not a coordinate transformation. |
| SP-010 | Coordinates are transformed between two CRSs | A new derived representation and coordinate-operation provenance are recorded; source coordinates remain preserved. |
| SP-011 | Required transformation grid is missing | Operation is blocked or explicitly downgraded by an approved profile; no silent fallback occurs. |
| SP-012 | Two possible coordinate operations have materially different accuracy | Operation selection follows area, epoch, and quality policy; ambiguity is surfaced where needed. |
| SP-013 | Dynamic CRS requires coordinate epoch | Missing or incompatible epoch is detected and disclosed; time-dependent operation is not guessed. |
| SP-014 | Geographic CRS axis order differs from an API convention | Adapter follows the declared API/CRS contract; no silent axis swap corrupts stored coordinates. |
| SP-015 | Projected coordinates use non-metre units | Units are honored and explicitly converted only through a recorded operation where required. |
| SP-016 | Geometry has Z but no known vertical reference | Z is not reported as a known orthometric or ellipsoidal height. |
| SP-017 | Geometry is structurally valid but has poor positional accuracy | Structural validity passes independently; fitness-for-use assessment may fail or remain unknown. |
| SP-018 | Geometry is structurally invalid | It is rejected, quarantined, or flagged according to the declared workflow; source evidence is retained. |
| SP-019 | Two network segments cross geometrically | No graph node or connectivity is created from the crossing alone. |
| SP-020 | Two cable endpoints are spatially coincident | No splice, termination, or patch connection is created without explicit ADR-003 domain operations. |
| SP-021 | Geometry is automatically snapped or repaired | Original representation remains available; derived output records method, parameters, and provenance. |
| SP-022 | Display/generalized geometry differs from engineering geometry | Display output remains a derived representation and cannot replace the authoritative engineering record. |
| SP-023 | Positional quality is unknown | Unknown is preserved; it is not converted to zero error or a passing score. |
| SP-024 | Quality threshold differs by workflow/customer profile | Validation applies the declared versioned profile; no universal threshold is assumed. |
| SP-025 | Backdated geometry correction is recorded | ADR-006 valid-time and transaction-time semantics preserve prior platform knowledge and correction lineage. |
| SP-026 | Geometry is transformed in an air-gapped deployment | The approved local registry and required operation resources are used; missing resources are disclosed. |
| SP-027 | Spatial feature is queried across tenant boundaries | ADR-005 authorization and isolation prevent unauthorized disclosure through direct query, job, cache, or export. |
| SP-028 | Raster/point-cloud/BIM resource is supplied | It is handled through its appropriate spatial-resource abstraction and is not forced into an invalid simple vector model. |
| SP-029 | CRS registry definition is updated or deprecated | Existing records retain the definition/version used; new resolution follows governed registry lifecycle rules. |
| SP-030 | A derived geometry cannot be reproduced due to missing source/resource | The reproducibility limitation is reported; the derived output is not falsely represented as fully reproducible. |

## 12. Approval and implementation boundary

**Accepted scope:** D1–D20 and all 24 cross-decision invariants are accepted at architectural-design level on 2026-11-29.

**Validation status:** SP-001–SP-030 are future validation requirements; none are claimed as executed or passed.

Acceptance does not authorize:
- application code or API implementation;
- database schema, ORM, migrations, or spatial-index design;
- selection of PostGIS, GeoPackage, a geometry engine, CRS registry vendor, or transformation library;
- production CRS catalogue population or jurisdiction-specific CRS policy;
- runtime, integration, performance, or conformance testing;
- a claim of ISO/OGC certification or conformance.

Those activities require a separately defined and authorized implementation/validation scope. ADR-007 remains open for implementation evidence and closure review even though its architectural decisions are accepted.

## 13. Decision summary

AVERGEO Fiber adopts a **CRS-aware, multi-representation, provenance-preserving spatial model**. Spatial features and geometry representations remain distinct from domain Asset identity. CRS definitions and coordinate operations are explicit and versioned; source coordinates are preserved; transformations are qualified and traceable; positional quality is evidence-based and profile-driven; and geometry never substitutes for physical or logical network connectivity.

This is a product-wide architectural contract, not a database schema or a claim of implementation.

## 14. References

- ISO 19111:2019 — Geographic information — Referencing by coordinates: https://www.iso.org/standard/74039.html
- OGC Abstract Specification Topic 2 — Referencing by coordinates: https://docs.ogc.org/as/18-005r8/18-005r8.pdf
- ISO 19162:2019 — Well-known text representation of coordinate reference systems: https://www.iso.org/standard/76496.html
- ISO 19162:2019/Amd 1:2023: https://www.iso.org/standard/86172.html
- OGC CRS WKT 2.1.11: https://www.ogc.org/standards/wkt-crs/
- ISO 19157-1:2023 — Geographic information — Data quality — Part 1: General requirements: https://www.iso.org/standard/78900.html
- ISO 19115-1:2014 — Geographic information — Metadata — Part 1: Fundamentals: https://www.iso.org/standard/53798.html
- ISO/CD 19115-1 (Edition 2, under development as of 2026-11-29): https://www.iso.org/standard/91591.html
- ISO 19107:2019 — Geographic information — Spatial schema: https://www.iso.org/committee/54904/x/catalogue/
- ISO 19112:2019 — Geographic information — Spatial referencing by geographic identifiers: https://www.iso.org/standard/70742.html
- OGC API — Features: https://www.ogc.org/standards/ogcapi-features/
- OGC API — Features Part 2: CRS by Reference: https://docs.ogc.org/is/18-058/18-058.html
- OGC GeoPackage: https://www.ogc.org/standards/geopackage/
- INSPIRE CRS Technical Guidelines (2024): https://knowledge-base.inspire.ec.europa.eu/publications/inspire-data-specification-coordinate-reference-systems-technical-guidelines_en
