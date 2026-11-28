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
| Architecture decision register and roadmap | [ADR Roadmap & Prioritized Decisions](architecture/decisions/adr-roadmap-and-prioritized-decisions.md) |
| Domain validation scenarios | [Domain Validation Scenarios](architecture/domain-validation-scenarios.md) |
| ADR-003 validation planning | [ADR-003 Validation & Execution Plan](architecture/adr-003-validation-execution-plan.md) |
| Traceability and deployment matrix | [DAT Traceability & Deployment Matrix](architecture/dat-traceability-deployment-matrix.md) |
| Competitive capability baseline | [Competitive Capability Baseline](market-research/competitive-capability-baseline.md) |
| Source GIS study and technical extraction | [Data/GIS Review](../data-gis-review/README.md) |

Detailed decisions remain in their individual ADR documents. This README is the concise project-status and governance index; it does not supersede those documents.

## Architecture decision status

The following status reflects the decisions recorded in the architecture documents. Approval at design level is not implementation approval or evidence of runtime validation.

| ADR | Subject | Current status |
|---|---|---|
| ADR-001 | Identity, ownership, merge/split, and lifecycle foundations | **Two decisions previously approved; complete D1–D12 proposal documented.** External identifier namespace and permission for history-preserving merge/split remain approved. The additional identity, detailed merge/split, ownership and lifecycle decisions await explicit Product Owner approval; implementation validation remains deferred. |
| ADR-002 | Network topology, routes, segments, and physical installation | **Approved at architectural design level.** Implementation and domain validation remain pending. |
| ADR-003 | Fiber construction, connection points, splicing, passive components, and tracing | **Approved design baseline.** Validation planning is documented; implementation validation is deferred. The approved validation-scenario scope is limited to the scenarios explicitly recorded in the ADR and its validation plan. |
| ADR-004 | Logical circuits, resource allocation, capacity, protection, and lifecycle | **12 architectural decisions approved.** Implementation and domain validation remain pending. |
| ADR-005 | Tenant, organization, identity, authentication, authorization, and security context | **Accepted at architectural-design level: D1–D14 approved on 2026-11-29.** Implementation, schema design, and runtime validation remain deferred and are not authorized. SEC-001–SEC-022 are future validation requirements, not executed tests. |

For exact decision wording, boundaries, assumptions, and validation requirements, consult each ADR.

## Product editions and deployment models

Product editions and deployment models are separate dimensions:

### Deployment models

- **On-Premises:** the platform is deployed and operated on the customer's infrastructure.
- **Cloud SaaS:** AVERGEO hosts and operates the platform as a service.
- **Dedicated / Private Cloud:** a cloud environment dedicated to one customer, with independent isolation. Operational responsibility is determined contractually.

Dedicated / Private Cloud describes environment dedication and isolation; it does not by itself determine who operates the environment.

### Product editions

**Pro** and **Enterprise** are candidate commercial editions, not deployment models. The complete compatibility matrix, feature boundaries, licensing, and subscription terms remain open for product and commercial definition. Do not assume that every edition is available under every deployment model.

See the [Architecture Foundation & Product Capability Map](architecture/architecture-foundation-product-capability-map.md) and [DAT Traceability & Deployment Matrix](architecture/dat-traceability-deployment-matrix.md).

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
- The initial merge established a documentation and architecture baseline. ADR-005 was subsequently accepted at architectural-design level (D1–D14) on 2026-11-29; its implementation validation remains deferred. ADR-001's current approval scope is recorded in its standalone ADR and the roadmap.
- The baseline is documentation and planning. No production application implementation, database schema, migrations, CI validation, or runtime test execution is claimed by this status.
- Static/document review must not be described as successful runtime or integration testing. Validation scenarios are planned specifications until executed and evidenced.

## Next architecture work

1. Review and explicitly approve, revise or reject the complete ADR-001 proposal; then close its decision-status gap while keeping implementation validation separate.
2. Define the product-edition and deployment-model compatibility matrix and its commercial boundaries.
3. Continue the prioritized architecture decision roadmap, keeping implementation authorization separate from design approval.
4. Define and execute implementation validation only when the relevant domain design and implementation scope are authorized.

## Source-study boundary

The original GIS/customer study under [data-gis-review](../data-gis-review/README.md) is retained as source material. Its presence in the repository does not make its customer-specific structure or data the mandatory architecture of the reusable AVERGEO Fiber product.
