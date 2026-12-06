# AVERGEO Fiber — DevOps & Architecture Governance

This directory is the entry point for the product's architecture baseline, technical planning, engineering governance, and future delivery practices.

## Product scope

AVERGEO Fiber is planned as a reusable, internationally deployable platform for managing fiber-optic networks and related infrastructure across FTTH, FTTB, FTTO, public, private, industrial, and utility environments.

The architecture is intended to support a modular product core, configurable network models, GIS capabilities, integrations, operational workflows, and governed lifecycle management. The documents in this repository describe the target design; they must not be interpreted as evidence that these capabilities have already been implemented.

## Documentation map

| Area | Primary document |
|---|---|
| Product capabilities and architecture foundation | [Architecture Foundation & Product Capability Map](architecture/architecture-foundation-product-capability-map.md) |
| Canonical domain model | [Canonical Domain Model](architecture/canonical-domain-model.md) |
| ADR-001 — asset identity, ownership and lifecycle | [ADR-001 — Asset Identity, External Identifiers, Ownership and Lifecycle](architecture/decisions/adr-001-asset-identity-ownership-lifecycle.md) |
| ADR-002 — physical topology and route semantics | [ADR-002 decision brief](architecture/decisions/adr-roadmap-and-prioritized-decisions.md#adr-002--physical-graph-routes-and-network-segments) |
| ADR-003 — cable construction and optical connectivity | [ADR-003 decision brief](architecture/decisions/adr-roadmap-and-prioritized-decisions.md#adr-003--cable-construction-fiber-endpoints-and-connectivity) |
| ADR-004 — logical circuits, allocation and capacity | [ADR-004 — Logical Circuits, Resource Allocation and Capacity](architecture/decisions/adr-004-logical-circuits-allocation-capacity.md) |
| ADR-005 — tenant, organization, authorization and audit context | [ADR-005 — Tenant, Organization, Authorization and Audit Context](architecture/decisions/adr-005-tenant-organization-authorization-audit-context.md) |
| ADR-006 — temporal history, provenance and correction | [ADR-006 — Temporal History, Provenance, Correction and Retention](architecture/decisions/adr-006-temporal-history-provenance-correction.md) |
| ADR-007 — spatial representation, CRS and positional quality | [ADR-007 — Spatial Representation, CRS and Positional Quality Governance](architecture/decisions/adr-007-spatial-representation-crs-governance.md) |
| ADR-008 — import, validation and reconciliation | [ADR-008 — Import, Validation and Reconciliation](architecture/decisions/adr-008-import-validation-reconciliation.md) |
| ADR-009 — evidence and file storage abstraction | [ADR-009 — Evidence and File Storage Abstraction](architecture/decisions/adr-009-evidence-file-storage-abstraction.md) |
| ADR-010 — offline synchronization and conflict lifecycle | [ADR-010 — Offline Synchronization and Conflict Lifecycle](architecture/decisions/adr-010-offline-synchronization-conflict-lifecycle.md) |
| ADR-011 — optional modules and edition entitlement boundaries | [ADR-011 — Optional Modules and Edition Entitlement Boundaries](architecture/decisions/adr-011-optional-modules-edition-entitlement-boundaries.md) |
| ADR-012 — persistence, spatial/graph capabilities and migration strategy | [ADR-012 — Persistence, Spatial/Graph Capabilities and Migration Strategy](architecture/decisions/adr-012-persistence-spatial-graph-capabilities-and-migration-strategy.md) |
| Architecture decision register and roadmap | [ADR Roadmap & Prioritized Decisions](architecture/decisions/adr-roadmap-and-prioritized-decisions.md) |
| Domain validation scenarios | [Domain Validation Scenarios](architecture/domain-validation-scenarios.md) |
| Cross-ADR consistency review | [Cross-ADR Consistency Review and Documentation Corrections](architecture/cross-adr-consistency-review.md) |
| ADR-003 validation planning | [ADR-003 Validation & Execution Plan](architecture/adr-003-validation-execution-plan.md) |
| Traceability and deployment matrix | [DAT Traceability & Deployment Matrix](architecture/dat-traceability-deployment-matrix.md) |
| Implementation readiness and validation | [Implementation Readiness & Validation Plan](architecture/implementation-readiness-and-validation-plan.md) |
| G0 baseline integrity and traceability | [G0 Baseline Integrity & Traceability Report](architecture/g0-baseline-integrity-traceability-report.md) |
| Synthetic fixture and evidence contracts | [Synthetic Fixture & Evidence Contracts](architecture/synthetic-fixture-evidence-contracts.md) |
| G1 P0 scenario scope approval | [G1 P0 Scenario Scope Approval](architecture/g1-p0-scenario-scope-approval.md) |
| G1 P0 scenario specification | [G1 P0 Scenario Specification v1.0.0](architecture/g1-p0-scenario-specification.md) |
| G2 platform and data readiness | [G2 Platform and Data Readiness Assessment](architecture/g2-platform-and-data-readiness-assessment.md) |
| G2 governance registers | [G2 Governance Registers](architecture/g2-governance-registers.md) |
| G2 Product Owner decisions | [G2 Product Owner Decision Record](architecture/g2-product-owner-decisions.md) |
| G2 threat and trust boundaries | [G2 Threat and Trust-Boundary Register](architecture/g2-threat-trust-boundary-register.md) |
| G2 platform compatibility evidence | [G2 Platform Compatibility Evidence Register](architecture/g2-platform-compatibility-evidence.md) |
| G2 review findings and Unicode hygiene | [G2 External Review Findings and Unicode Hygiene](architecture/g2-review-findings-and-unicode-hygiene.md) |
| G2 cross-document consistency review | [G2 Cross-Document Consistency Review](architecture/g2-cross-document-consistency-review.md) |
| G2 accountability and closure matrix | [G2 Domain Accountability and Closure Matrix](architecture/g2-domain-accountability-and-closure-matrix.md) |
| G3–G6 controlled delivery framework | [G3–G6 Controlled Delivery Framework](architecture/g3-g6-controlled-delivery-framework.md) |
| ADR invariant-to-scenario crosswalk | [ADR Invariant-to-Scenario Traceability Crosswalk](architecture/adr-invariant-scenario-traceability-crosswalk.md) |
| Competitive capability baseline | [Competitive Capability Baseline](market-research/competitive-capability-baseline.md) |
| Source GIS study and technical extraction | [Data/GIS Review](../data-gis-review/README.md) |

Detailed decisions remain in their individual ADR documents. This README is the concise project-status and governance index; it does not supersede those documents.

## Architecture decision status

The following status reflects the decisions recorded in the architecture documents. Approval at design level is not implementation approval or evidence of runtime validation.

| ADR | Subject | Current status |
|---|---|---|
| ADR-001 | Identity, ownership, merge/split, and lifecycle foundations | **Accepted at architectural-design level: D1–D12 and fourteen cross-decision invariants approved on 2026-11-29.** Implementation/domain validation remains deferred. |
| ADR-002 | Network topology, routes, segments, and physical installation | **Approved at architectural design level.** Implementation and domain validation remain pending. |
| ADR-003 | Fiber construction, connection points, splicing, passive components, and tracing | **Approved design baseline.** Validation planning is documented; implementation validation is deferred. The approved validation-scenario scope is limited to the scenarios explicitly recorded in the ADR and its validation plan. |
| ADR-004 | Logical circuits, resource allocation, capacity, protection, and lifecycle | **12 architectural decisions approved.** Implementation and domain validation remain pending. |
| ADR-005 | Tenant, organization, identity, authentication, authorization, and security context | **Accepted at architectural-design level: D1–D14 approved on 2026-11-29.** Implementation, schema design, and runtime validation remain deferred and are not authorized. SEC-001–SEC-022 are future validation requirements, not executed tests. |
| ADR-006 | Temporal history, provenance, correction, and retention | **Accepted at architectural-design level: D1–D20 and 24 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. TH-001–TH-024 are future validation requirements, not executed tests. |
| ADR-007 | Spatial representation, CRS and positional quality | **Accepted at architectural-design level: D1–D20 and 24 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. SP-001–SP-030 are future validation requirements, not executed tests. |
| ADR-008 | Import, validation and reconciliation | **Accepted at architectural-design level: D1–D24 and 26 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. IM-001–IM-030 are future validation requirements, not executed tests. |
| ADR-009 | Evidence and file storage abstraction | **Accepted at architectural-design level: D1–D24 and 26 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. EV-001–EV-030 are future validation requirements, not executed tests. |
| ADR-010 | Offline synchronization and conflict lifecycle | **Accepted at architectural-design level: D1–D26 and 26 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. OS-001–OS-030 are future validation requirements, not executed tests. |
| ADR-011 | Optional modules and edition entitlement boundaries | **Accepted at architectural-design level: D1–D24 and 24 cross-decision invariants approved on 2026-11-29.** Implementation validation remains deferred and is not authorized. ENT-001–ENT-030 are future validation requirements, not executed tests. |
| ADR-012 | Persistence, spatial/graph capabilities and migration strategy | **Accepted at architectural-design level: D1–D30 and 30 cross-decision invariants approved on 2026-11-29.** PostgreSQL + PostGIS is the reference technology direction; implementation validation remains deferred and is not authorized. PM-001–PM-030 are future validation requirements, not executed tests. |

For exact decision wording, boundaries, assumptions, and validation requirements, consult each ADR.

## Product editions and deployment models

Product editions and deployment models are separate dimensions:

### Deployment models

- **On-Premises:** the platform is deployed and operated on the customer's infrastructure.
- **Cloud SaaS:** AVERGEO hosts and operates the platform as a service.
- **Dedicated / Private Cloud:** a cloud environment dedicated to one customer, with independent isolation. Operational responsibility is determined contractually.

Dedicated / Private Cloud describes environment dedication and isolation; it does not by itself determine who operates the environment.

### Product editions

**Pro** and **Enterprise** are candidate commercial editions, not deployment models. ADR-011 establishes the architectural entitlement model: one canonical domain core, versioned capability catalogue, explicit tenant/deployment-scoped grants, independent server-side authorization, and governed module lifecycle/data preservation. The final commercial feature matrix, supported edition/deployment combinations, prices, and subscription terms remain separate product/commercial release decisions. Do not assume that every edition is available under every deployment model.

Edition/module availability cannot weaken core identity, security, domain integrity, history, evidence preservation, export, or migration safeguards. Entitlement does not replace ADR-005 authorization.

See [ADR-011](architecture/decisions/adr-011-optional-modules-edition-entitlement-boundaries.md), [Architecture Foundation & Product Capability Map](architecture/architecture-foundation-product-capability-map.md), and [DAT Traceability & Deployment Matrix](architecture/dat-traceability-deployment-matrix.md).

## Engineering and documentation governance

- Preserve original source studies and customer-provided source material; do not modify them as part of architecture documentation work.
- Keep customer-specific requirements and evidence distinct from the reusable product core.
- Distinguish explicitly between requirements, proposed decisions, approved design decisions, implemented behavior, and verified behavior.
- Record assumptions, constraints, trade-offs, dependencies, decision ownership, and unresolved questions.
- Keep each ADR's status accurate. A document being committed, reviewed, or merged does not constitute approval of its proposed decisions.
- Do not infer physical connectivity from geometry, proximity, shared routes, or containment; follow the explicit domain rules in the relevant ADRs.
- Make architectural changes traceable through commits and reviewed change sets. Update this index when the project baseline or decision status changes.

## Repository baseline and delivery status

- The initial architecture and technical-planning documentation baseline was merged into **main** through [PR #1](https://github.com/edwardkenway80/AVERGEO-Fiber/pull/1).
- Merge commit: 27f5ab21002a28a44aadaf6d50a7cdb630656aaa.
- The initial merge established a documentation and architecture baseline. ADR-001 (D1–D12), ADR-005 (D1–D14), ADR-006 (D1–D20 plus 24 cross-decision invariants), ADR-007 (D1–D20 plus 24 cross-decision invariants), ADR-008 (D1–D24 plus 26 cross-decision invariants), ADR-009 (D1–D24 plus 26 cross-decision invariants), ADR-010 (D1–D26 plus 26 cross-decision invariants), ADR-011 (D1–D24 plus 24 cross-decision invariants), and ADR-012 (D1–D30 plus 30 cross-decision invariants) have subsequently been accepted at architectural-design level on 2026-11-29. Their implementation validation remains deferred; no implementation authorization is implied.
- The baseline is documentation and planning. No production application implementation, database schema, migrations, CI validation, or runtime test execution is claimed by this status.
- Static/document review must not be described as successful runtime or integration testing. Validation scenarios are planned specifications until executed and evidenced.

## Next architecture work

1. **Completed:** Product Owner accepted G0 on 2026-12-06; see the [G0 report](architecture/g0-baseline-integrity-traceability-report.md) and row-level [ADR invariant-to-scenario crosswalk](architecture/adr-invariant-scenario-traceability-crosswalk.md) (223 formal invariants, five ADR-002 core topology invariants, and 30 DAT source rows).
2. **Completed:** G1 documentation/domain-acceptance gate passed on 2026-12-06. [G1 P0 Scenario Specification v1.0.0](architecture/g1-p0-scenario-specification.md) specifies 38 approved DM scenarios and decomposes IDV-001–018 and SECV-001–022. All 78 remain Not Run; no fixture datasets or tests have been instantiated/executed.
3. **In progress:** G2 readiness has a working governance-register package, accepted product-level first-release scope decisions, an initial threat/trust-boundary register and refreshed upstream platform evidence. Customer-specific legal/operational inputs and Architecture/Security review remain open. G2 is OPEN / NOT PASSED; see [G2-READINESS-001](architecture/g2-platform-and-data-readiness-assessment.md) and [G2 Product Owner decisions](architecture/g2-product-owner-decisions.md).
4. Define the commercial edition/module/deployment compatibility matrix as a product release artifact under ADR-011; record it as an explicit product decision rather than assuming edition/profile compatibility.
5. Seek separate authorization before any code, schema, migration, installation, fixture generation/loading, benchmark, security test, or runtime validation.

## Source-study boundary

The original GIS/customer study under [data-gis-review](../data-gis-review/README.md) is retained as source material. Its presence in the repository does not make its customer-specific structure or data the mandatory architecture of the reusable AVERGEO Fiber product.
