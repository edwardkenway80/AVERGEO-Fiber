# AVERGEO Fiber — G2 Product Owner Decision Record

**Record ID:** G2-PO-DEC-001  
**Version:** 1.0.0  
**Decision date:** 2026-12-06  
**Authority:** Product Owner  
**Status:** Product-scope decisions accepted; customer/jurisdiction assignments explicitly deferred  
**Parent:** G2-READINESS-001 / G2-GOV-REG-001  
**Boundary:** Product and governance decisions only. This record does not authorize implementation, database changes, testing, security assessment execution, deployment or release.

## 1. Purpose

This record closes product-level choices that can be responsibly made without inventing customer facts, legal obligations, service commitments or technical validation results. A deferred decision is bounded by an owner, reason and release consequence; it is not silently treated as approved.

## 2. Accepted Product Owner decisions

| ID | Decision | Disposition | First-release consequence |
|---|---|---|---|
| G2-PO-01 | Deployment profile | **ACCEPTED:** Customer-controlled On-Premises is the primary first-release target. Compact/local is limited to development, demonstration and controlled evaluation until separately qualified. Dedicated/private cloud, shared SaaS and full air-gapped deployment are deferred. | No production support claim for deferred profiles. |
| G2-PO-02 | Customer and operating model | **ACCEPTED:** One customer-controlled deployment serving one customer organization as the initial operating model. The tenant security boundary remains mandatory in the domain and authorization model; single-customer deployment does not permit bypassing tenant controls. Multi-tenant SaaS operations are deferred. | First release is not a shared multi-customer SaaS service. |
| G2-PO-03 | Product classification vocabulary | **ACCEPTED as a vocabulary only:** Public/reference, internal operational, geospatially sensitive, personal, security-sensitive, commercial/contractual, evidence/source, derived/analytical, and backup/replica/offline-copy categories. | Actual records remain unclassified until the applicable customer/jurisdiction authority assigns labels. Unknown classification is not Public; it receives restricted handling and cannot be externally published by default. |
| G2-PO-04 | Named domain authorities | **DEFERRED per customer deployment.** The role taxonomy in G2-GOV-REG-001 is accepted; names, organizations, principals and delegated scopes require customer appointment. | No customer data may be operationally governed until the authority mapping is approved. |
| G2-PO-05 | Retention governance | **ACCEPTED as a product rule:** configurable, record-class schedules; explicit triggers; legal holds; controlled disposition; and treatment of replicas, backups, exports and offline copies. No universal duration or automatic indefinite retention is approved. | Actual durations and legal bases remain customer/jurisdiction decisions. No retention value may be invented by product defaults. |
| G2-PO-06 | First-release spatial scope | **ACCEPTED:** 2D fiber-network GIS as the core operational scope, with explicit CRS metadata, traceable coordinate operations, versioned spatial representations, and purpose-specific positional-quality acceptance. Z/vertical values may be preserved where present but do not imply a complete 3D engineering capability. Advanced 3D, point-cloud, raster-analysis, full CAD/BIM authoring and linear-referencing workflows are deferred unless separately scoped. | G3 must define the supported interchange profiles and validation evidence. No universal accuracy threshold is imposed. |
| G2-PO-07 | Initial integration scope | **ACCEPTED:** governed file-based GIS/data exchange and documented versioned API contracts are the initial integration boundary. GeoPackage is the preferred portable geospatial exchange candidate; GeoJSON and CSV are secondary exchange candidates subject to CRS, schema and loss-of-information rules. Prebuilt OSS/BSS/NMS/EMS/SDN/ERP/CRM connectors are deferred until a named customer requirement and field-level system-of-record contract exist. | No connector or format is claimed implemented or validated. G3 must select exact versions, profiles and conformance tests. |
| G2-PO-08 | Operations and support responsibility | **ACCEPTED as the default responsibility model:** customer controls infrastructure, operating system, database service, network, identity-provider relationship, backup/restore operation and customer data governance. Product supplier controls product release artifacts, product documentation, defect correction and security advisories for the supplied product. Any managed operation or support access requires a separate contract and scoped, approved, time-limited, attributable and audited access. | This is a product baseline, not a customer contract or SLA. |
| G2-PO-09 | Numeric service objectives | **ACCEPTED:** no numeric availability, throughput, scale, RPO or RTO promise is approved at this stage. G3 must define measurement methods and representative workload/recovery evidence; numeric commitments may be set only for a named deployment profile and contractual service boundary. | No marketing or procurement claim may invent service levels. |
| G2-PO-10 | Offline and air-gap scope | **ACCEPTED:** full air-gapped deployment and field-device offline synchronization are deferred from the first release. The on-premises product must not depend on a vendor-hosted runtime service for its core domain operations, but this does not constitute an air-gap support claim. | Offline packages, device sync, signing, revocation, replay and delayed reconciliation remain future qualification work under ADR-010. |

## 3. Non-waivable product constraints

1. ADR-005 tenant isolation and server-side authorization remain mandatory even in a single-customer deployment.
2. No deployment or edition profile may weaken identity, audit, domain integrity, evidence provenance, history, export or migration safeguards.
3. Geometry, proximity, shared routes or common containment never create physical or logical connectivity.
4. Imports remain staged, validated and reconciled under ADR-008; source origin is not authority.
5. Unknown classification is never treated as public. No external publication/export is permitted until an authorized classification and disclosure policy exists.
6. Customer/jurisdiction authorities determine legal basis, privacy roles, retention durations, legal holds, residency, data-subject obligations and contractual restrictions.
7. No implementation, support, performance, security or compliance claim follows from this product-scope decision record.

## 4. Explicitly deferred customer and technical decisions

The following are not Product Owner guesses and remain controlled inputs:

- Named Asset Owner, Network Operator, data steward, correction approver, tenant administrator and legal/privacy authority for each customer.
- Actual data classification labels and handling obligations for customer datasets.
- Record-class retention periods, legal basis, litigation holds, erasure and statutory retention.
- Data residency, cross-border transfer, key custody, customer-managed keys and incident-notification obligations.
- Customer-specific CRS catalogue, coordinate-operation grids, survey accuracy thresholds and acceptance authorities.
- Exact API contracts, import mappings, supported file-format profiles and connector priorities.
- Contractual support hours, service levels, RPO/RTO, backup frequency and recovery commitments.
- Any dedicated-cloud, SaaS, air-gap or multi-tenant production support claim.

Each deferred item must be recorded with the accountable customer authority, rationale, affected scope, mitigation and release exclusion before that scope is offered.

## 5. Standards and technical references

The decisions above are product choices informed by, but not dictated wholesale by, standards. G3 must verify exact editions and applicable requirements before claiming conformance.

- OGC GeoPackage Encoding Standard 1.4.0: portable geospatial exchange candidate; use does not by itself guarantee semantic equivalence or lossless transfer.
- OGC Features and Geometries JSON (JSON-FG): an extension path for GeoJSON use cases requiring richer feature/CRS semantics; not a replacement mandate for every interface.
- OWASP Application Security Verification Standard (ASVS) 5.0.0: candidate security verification catalogue for the application/API threat model; using it is not certification.
- PostgreSQL and PostGIS upstream lifecycle/compatibility documentation: authoritative inputs for version selection, not evidence that AVERGEO has been tested.

## 6. Change control and acceptance

A change to first-release profile, customer model, integration scope, spatial scope or deferred capability requires a versioned Product Owner decision and impact review against ADR-001–ADR-012, the G2 registers and G1 validation scope.

**Decision outcome:** Product-level G2-PO-01, 02, 03, 05, 06, 07, 08, 09 and 10 are accepted or explicitly deferred as recorded. G2-PO-04 and all customer/jurisdiction assignments remain deferred. This record does not pass G2. G2 remains OPEN pending threat-boundary review, customer-specific inputs where required, platform evidence planning, cross-review and explicit Product Owner gate acceptance.
