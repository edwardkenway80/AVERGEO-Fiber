# AVERGEO Fiber — Competitive Capability Baseline

**Status:** Initial desk research; not a product specification or implementation commitment.  
**Branch:** `foundation/technical-baseline`

## Purpose

Extract capability patterns from public material about:
- Open Fiber RealCity
- 3-GIS Network Solutions
- 1Spatial

Use these patterns as market and architecture inputs for AVERGEO Fiber. Do not copy proprietary implementation details, wording, branding, or assume that a competitor capability is required in the first release.

## 1. Open Fiber RealCity — planning and digital-twin patterns

The supplied IlSoftware article (published 25 October 2023) describes RealCity as a 3D, georeferenced representation of territory and fiber infrastructure used to support FTTH planning.

Observed capability patterns:
- 3D territory visualization and remote inspection.
- Representation of buildings, streets, infrastructure, network routes, and network nodes.
- Remote measurement, including distances between access chambers and areas requiring surface restoration.
- Building and dwelling-unit inventory to support coverage planning.
- Preliminary design support: excavation approach, fiber sizing, and placement of secondary flexibility points/cabinets.
- Exchange of georeferenced information between the 3D environment and a GIS network database.
- Remote work-quality monitoring and reduced dependence on conventional field surveys.

Product implications to evaluate:
- A territory/context model distinct from the authoritative engineering network model.
- 2D/3D synchronized visualization.
- Building/address/MDU inventory and serviceability calculations.
- Measurement and quantity-takeoff tools for planning and construction.
- GIS interoperability and traceable synchronization.
- Field-verification workflows; remote inspection should not be represented as a universal substitute for field validation.

Source: https://www.ilsoftware.it/open-fiber-realcity-cose-e-come-funziona/

## 2. 3-GIS Network Solutions — telecom network management benchmark

The supplied G2 reviews page could not be retrieved during this initial pass. No review sentiment, rating, or user quotation is asserted here.

Research targets for the next pass:
- End-to-end fiber inventory and connectivity modelling.
- Logical and physical network views.
- Route, duct, cable, fiber, splice, closure, cabinet, and site asset management.
- Connectivity tracing and impact analysis.
- Capacity, utilization, and available-fiber analysis.
- Design, as-built, and operational lifecycle workflows.
- Integrations with OSS/BSS, work management, and field tools.
- User-reported strengths, limitations, usability, implementation effort, and support quality (to be extracted only from accessible review evidence).

Source supplied: https://www.g2.com/products/3-gis-network-solutions/reviews

## 3. 1Spatial — geospatial data quality and governance benchmark

The current 1Spatial homepage describes capabilities and positioning around location master data management, including:
- Validation and automated quality checks.
- Auditing and data lineage/governance patterns.
- Cleansing and correction of spatial and non-spatial data.
- Synchronization and enrichment of authoritative location data.
- Data quality workflows at scale.
- Utility and underground-asset use cases, including support for mapping and asset management.
- Migration support to ArcGIS Utility Network.

Product implications to evaluate:
- Configurable validation rules and quality profiles.
- Topology and attribute integrity checks.
- Exception queues, correction workflows, and approval history.
- Quality dashboards and measurable data-quality indicators.
- Controlled imports, transformations, reconciliation, and synchronization.
- Open interfaces and migration/portability strategy.

Corporate note: the current 1Spatial website states that VertiGIS completed its acquisition of 1Spatial on 30 April 2026. This is market context, not a technical capability.

Source: https://1spatial.com/

## 4. Cross-benchmark capability themes

| Capability domain | Market signal | AVERGEO Fiber evaluation |
|---|---|---|
| Network inventory | Authoritative asset and connectivity model | Core candidate |
| GIS + 3D digital twin | Territory and network context in 2D/3D | Differentiating capability; phased |
| Planning and design | Coverage, quantities, routes, sizing, cabinet placement | Core workflow candidate |
| Connectivity intelligence | Trace, capacity, impact, dependency analysis | Core candidate |
| Data quality governance | Rules, validation, audit, correction | Foundational platform capability |
| Field operations | Survey, evidence, offline capture, as-built updates | Phased operational module |
| Construction monitoring | Progress, quantities, restoration, QA | Candidate module |
| Integrations | GIS, OSS/BSS, work orders, external datasets | Platform capability; adapter-based |
| Analytics | Coverage, utilization, quality, operational KPIs | Phased |

## 5. Evidence discipline

Every capability added to the product backlog must be tagged as one of:
- **Observed:** explicitly described by a cited source.
- **Inferred:** a reasonable product implication, not directly stated by the source.
- **Proposed:** an AVERGEO design decision awaiting validation.
- **Implemented:** present in code and verified.
- **Validated:** tested against representative operational data and acceptance criteria.

Do not convert competitor marketing statements into AVERGEO performance claims or service-level commitments.

## 6. Open research tasks

1. Deepen 3-GIS technical research: data model, APIs, mobile/offline sync, security, and deployment.
2. Deepen 1Spatial research: rule-engine configuration, execution architecture, integrations, and licensing/deployment options.
3. Identify standards and interoperability requirements relevant to fiber network models and geospatial data exchange.
4. Map benchmark capabilities against the reference DAT, separating reusable product core from customer-specific requirements.
5. Produce a phased capability map and architecture decision log before implementation.

---
Initial research snapshot: 2026-11-28.


## 7. Expanded findings — 3-GIS

The current 3-GIS | Web product material positions it as a browser-based telecom network system of record across planning, design, construction, documentation, maintenance, and operations.

Observed capability patterns:
- Centralized physical and logical network model: fiber, copper, ducts, equipment, splicing, and asset relationships.
- Design-to-build workflow: lateral creation, work orders, project tracking, material placement, and constructible work packets.
- Connectivity intelligence: signal-path tracing, wavelength documentation, open-fiber route identification, and end-to-end path visibility.
- Operational intelligence through queries, reports, diagrams, integrations, and enterprise data.
- Lifecycle continuity between planned, designed, constructed, as-built, changed, and service-ready states.
- Enterprise integration through APIs to CRM, OSS/BSS, serviceability, reporting, permitting, and construction workflows.
- Companion capabilities include field mobility, administration/governance, diagramming, and route/service-area prospecting.
- Product FAQs describe OTDR-result ingestion and use of slack loops, sag, and sequential values to help locate faults and identify common assets across outages.

Sources:
- [3-GIS | Web product](https://www.3-gis.com/software/3-gis-web)
- [3-GIS FAQs](https://www.3-gis.com/faqs)

### G2 review evidence — limited sample

The supplied legacy URL did not resolve in the initial request, but the current [3-GIS | Web G2 profile](https://www.g2.com/products/3-gis-web/reviews) was accessible. It showed **one review** and a **4.5/5** rating at the time of research; G2 explicitly says there are not enough reviews for buying insight.

The single reviewer (telecommunications, mid-market) valued browser availability and using the platform as the database for installed city fiber plant. The reported drawback was a single browser window: menus and filtered data open within the same window and cannot be docked on separate screens.

Interpretation: this is a useful usability signal, not statistically representative evidence. AVERGEO should evaluate multi-panel workspaces, detachable/independent views where feasible, and multi-monitor workflows rather than assuming browser-only UX is sufficient.

For additional anecdotal context only, [Capterra's 3-GIS reviews](https://www.capterra.com/p/135010/3-GIS-Network-Solutions/reviews/) include comments on offline web/mobile access, telecom-specific asset fields, connectivity setup, import reliability, performance/lag, and interface complexity. These are individual historical reviews and must not be treated as verified current product limitations.

## 8. Expanded findings — 1Spatial

The official product catalogue describes a broader geospatial data-management platform rather than only a GIS viewer:
- 1Integrate: automated validation, cleansing, transformation, and data enhancement.
- 1Data Gateway: self-service web portal for spatial data validation, processing, and analytics.
- 1Capture: configurable field survey application.
- 1Integrate 3D: master-data management for 3D alongside 2D/2.5D data.
- 1Integrate for ArcGIS: enterprise data compliance.
- 1Edit: spatial editing with quality assurance.
- 1Generalise: automated production of smaller-scale data products.
- 1Spatial Management Suite: planning, maintenance, publishing, and production workflow automation.
- FME is also listed for format translation, restructuring, and integration.

The official data-quality material defines quality in terms of fitness for purpose, with accuracy dimensions (positional, topological, temporal, thematic) and completeness dimensions (missing information and level of detail). Its described operating pattern is requirements discovery, conformance assessment, baseline gap analysis, and continuous rules-based validation and cleansing. It emphasizes user-managed rules, repeatability, and technology-neutral processing.

Sources:
- [1Spatial products](https://1spatial.com/products/)
- [1Spatial data quality](https://1spatial.com/about-us/capabilities/data-quality/)

## 9. Architecture implications to carry forward

These are proposed AVERGEO design directions, not commitments to reproduce competitor products:

1. **Authoritative network graph:** model physical assets and logical connectivity explicitly; support traceable end-to-end paths and capacity state.
2. **Lifecycle state model:** preserve lineage from proposed design through approved design, construction, as-built, operational change, and retirement.
3. **Geospatial data governance:** make validation rules configurable, versioned, testable, and auditable; distinguish blocking errors from warnings.
4. **Interoperability layer:** use documented APIs, import/export adapters, and controlled synchronization rather than embedding all integrations into the core domain.
5. **Field-to-office loop:** support offline-capable capture, evidence, redlines, inspection, and controlled reconciliation into authoritative records.
6. **2D/3D context separation:** keep engineering-grade network topology authoritative while allowing a separate territory/building/3D context model linked by stable identifiers.
7. **Workspace usability:** design for complex professional tasks, multi-panel views, configurable filters, bulk editing, and high-volume import validation.
8. **Operational analytics:** derive serviceability, utilization, capacity, outage impact, construction progress, and data-quality indicators from governed source records.

## 10. Updated evidence and decision rules

- The G2 sample for 3-GIS | Web is currently too small to support a comparative rating conclusion.
- Vendor feature pages describe intended product capability; independent validation and technical documentation are still required for performance, limits, security, and deployment claims.
- Capterra review comments are anecdotal and historical; use them to generate test questions, not as factual defect assertions.
- The acquisition notice on 1Spatial's site says VertiGIS completed the acquisition on 30 April 2026; treat this as corporate context only.
- Next research should prioritize data models, APIs, deployment architecture, offline synchronization, security controls, and migration/exit options.
