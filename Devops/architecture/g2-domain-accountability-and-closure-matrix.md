# AVERGEO Fiber — G2 Domain Accountability and Closure Matrix

**Record ID:** G2-ACCOUNTABILITY-001  
**Version:** 0.1.0  
**Date:** 2026-12-06  
**Status:** Product-level role allocation drafted; customer-specific appointment and independent review pending  
**Applies to:** G2-READINESS-001, G2-GOV-REG-001, ADR-001–ADR-012  
**Purpose:** Assign accountable functions and define the minimum evidence needed to close each G2 readiness domain without inventing customer personnel or legal facts.

## 1. Accountability model

Roles below are functional accountabilities. They are not invented names or claims that a staffed independent team exists.

- **Product Owner (PO):** product scope, first-release exclusions, gate decisions and residual product-risk acceptance.
- **Architecture Lead (AL):** canonical model, ADR consistency, module/service boundaries, technical decision records.
- **Domain Authority (DA):** customer-appointed Asset Owner / Network Operator / delegated domain authority for customer records.
- **Security & Privacy Reviewer (SPR):** independent review of trust boundaries, authorization, privileged access, privacy and security risk.
- **Data/GIS Reviewer (DGR):** CRS, source data, positional quality, spatial exchange and data lineage.
- **Platform/Operations Owner (POps):** installation, dependencies, database lifecycle, backup/restore, monitoring and operational recovery.
- **Integration Owner (IO):** source-system contracts, field authority, import/reconciliation and external API governance.
- **QA/Validation Lead (QVL):** scenario baseline, fixtures, execution evidence, reproducibility and defect disposition.
- **Release Owner (RO):** release packaging, support matrix, operational acceptance and release evidence.

In the current product phase, the PO and AL functions may be performed by the same project principal. Security review must still be independently performed before G2 closure; a self-review is not independent review. Customer Domain Authority appointments are required before customer data is loaded or operated, not for the abstract product design itself.

## 2. Thirteen-domain accountability and evidence matrix

| Domain | Accountable product function | Required reviewer | Current evidence | Remaining closure evidence | G2 disposition |
|---|---|---|---|---|---|
| G2-01 Tenant/organization isolation | AL | SPR | ADR-005/011; threat boundaries TB-01–TB-04, TB-07, TB-10 | Review all API, database, job, file, search, cache, export, backup and support paths; record negative boundary cases | Product invariant accepted; independent review open |
| G2-02 Identity/authentication/authorization | AL | SPR | ADR-005; human/service/device/support actor inventory | Trusted-context propagation and protected-action catalogue mapped to the On-Premises trust model | Product invariant accepted; identity-provider selection deferred to customer deployment |
| G2-03 Data ownership/authority | PO | DA + IO | Six governance registers; source authority rules | Customer-specific named owners and field-level source-of-record contracts before ingestion | Product model accepted; customer appointment deferred |
| G2-04 Temporal/provenance/retention | AL | DA + customer legal/privacy authority | ADR-006/009; retention governance rules | Customer record-class schedules, legal holds, statutory/contractual basis and disposition obligations | Product rules accepted; legal schedules deferred |
| G2-05 Spatial reference/quality | DGR | DA | ADR-007; 2D first-release scope; CRS/quality governance | Customer CRS catalogue, grids, source accuracy and purpose-specific thresholds | Product scope accepted; customer spatial profile deferred |
| G2-06 Import/reconciliation | IO | AL + DA | ADR-008/010; staged import and source authority rules | First-source contracts, field mappings, quarantine and commit authorities | Generic contract accepted; named source integrations deferred |
| G2-07 Evidence/file storage | AL | SPR + POps | ADR-009; evidence identity/integrity and access boundaries | Storage adapter selection, malware/quarantine policy, key custody and restore evidence | Logical requirements accepted; provider and runtime evidence deferred to G3/G5 |
| G2-08 Offline/air-gap | PO | SPR + POps | ADR-010; first-release full air-gap and field sync deferred | No G2 blocker for first release; preserve future requirements and prohibit support claims | Explicitly deferred from first release |
| G2-09 Persistence/data lifecycle | AL | POps + DGR | ADR-012; PostgreSQL/PostGIS upstream candidate evidence | Select one G3 candidate; dependency/package matrix; migration and recovery design | Direction accepted; AVERGEO qualification deferred |
| G2-10 Deployment/operations | PO | POps + customer operator | On-Premises target and responsibility baseline | Product installation/support boundary and customer RACI before production deployment | Product target accepted; operational proof deferred |
| G2-11 Editions/entitlements | PO | AL + commercial authority | ADR-011; core safeguards non-optional | First-release capability/edition matrix or explicit deferral of commercial packaging | Core architecture accepted; commercial packaging deferred |
| G2-12 Security/privacy/threats | PO | Independent SPR | G2-SEC-BOUNDARY-001; 12 abuse cases | Independent threat review, likelihood/impact, treatment owners, residual-risk decision | Open; mandatory G2 closure item |
| G2-13 Resilience/observability | POps | AL + RO | ADR-006/009/010/012; responsibility baseline | Backup scope, restore objectives, audit/telemetry separation, incident/upgrade/rollback runbooks | Requirements captured; runtime proof deferred to G5/G6 |

## 3. G2 risk register — preliminary product-level triage

The following is an inherent-impact triage for prioritizing design review. It is not a quantitative risk assessment, likelihood estimate, residual-risk score or customer risk acceptance.

| Risk ID | Risk statement | Inherent impact | Accountable function | Required treatment before G2 closure | Release restriction |
|---|---|---|---|---|---|
| G2-R01 | Cross-tenant disclosure through non-API paths (jobs, files, exports, caches, backups or support) | Critical | AL | Independent end-to-end trust-boundary review; map every data path and negative case | No production data until authorization boundaries are verified |
| G2-R02 | Unauthorized privileged/support access | Critical | PO + SPR | Define no-standing-access default, approval, scope, expiry, attribution and review | No supplier support access without customer-approved contract and controls |
| G2-R03 | Import overwrites authoritative network facts | High | IO | Source/field authority, staging, reconciliation, idempotency and explicit commit | No unattended authoritative import |
| G2-R04 | Sensitive infrastructure geometry is disclosed | Critical | PO + DGR | Customer classification, export policy, precision/disclosure review | No public/external map export until classified and authorized |
| G2-R05 | Migration/restore loses domain history or evidence | Critical | POps | Cross-store backup scope, restore design and later witnessed restore drill | No production migration until recovery evidence exists |
| G2-R06 | CRS/axis/grid ambiguity corrupts spatial placement | High | DGR | Explicit CRS, operation provenance, grid availability and purpose-specific acceptance | Unknown CRS is quarantined; no guessed transformation |
| G2-R07 | Malicious evidence/import content compromises processing | High | SPR + IO | Quarantine, safe parsing, limits, scanning and isolated processing design | Untrusted files cannot be treated as accepted evidence |
| G2-R08 | Concurrent allocation or approval violates capacity/SoD | High | AL + QVL | Transaction and approval design; race and separation-of-duties tests in G5 | No production allocation workflow before concurrency evidence |
| G2-R09 | Package/dependency compromise | High | POps + RO | Dependency inventory, provenance, signature/checksum and vulnerability process | No release without artifact integrity and dependency evidence |
| G2-R10 | Unsupported deployment or service-level claims | High | PO + RO | Evidence-backed support matrix and explicit exclusions | No SLA/RPO/RTO/performance claims before qualification |

### Risk method and acceptance boundary

1. Impact labels are preliminary and intentionally conservative.
2. Likelihood and residual risk remain **Not Assessed** until Architecture and Security reviewers evaluate a concrete On-Premises deployment context.
3. Risk acceptance authority is the Product Owner for product risks and the customer authority for customer-specific operational/legal risks.
4. A risk cannot be accepted if doing so would waive an invariant in ADR-001–ADR-012.
5. High or critical residual risks require documented treatment and explicit Product Owner decision; security-critical findings require independent Security review.

## 4. G2 closure evidence checklist

- [x] Product-level first-release deployment target and exclusions recorded.
- [x] Product-level data classification vocabulary and retention governance approach recorded without inventing legal labels or durations.
- [x] Product-level spatial and integration scope bounded.
- [x] Functional accountabilities and reviewer roles assigned.
- [x] Threat assets, actors, trust boundaries and initial abuse cases inventoried.
- [x] Upstream database compatibility evidence refreshed.
- [ ] Independent Architecture review completed and findings recorded.
- [ ] Independent Security/Privacy review completed; likelihood, impact and residual risks assessed.
- [ ] On-Premises operating responsibility annex reviewed by an identified operator/customer context before production deployment.
- [ ] G2 dossier reviewed and explicitly accepted by the Product Owner.

**Gate disposition:** G2 remains OPEN / NOT PASSED. The checkboxes above distinguish completed product-level documentation from evidence that cannot be truthfully produced without an independent reviewer, customer context or runtime activity.
