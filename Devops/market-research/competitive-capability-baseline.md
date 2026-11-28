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

1. Retrieve and analyze accessible 3-GIS product documentation and G2 review evidence.
2. Inspect 1Spatial product pages and technical materials, not only the corporate homepage.
3. Identify standards and interoperability requirements relevant to fiber network models and geospatial data exchange.
4. Map benchmark capabilities against the reference DAT, separating reusable product core from customer-specific requirements.
5. Produce a phased capability map and architecture decision log before implementation.

---
Initial research snapshot: 2026-11-28.
