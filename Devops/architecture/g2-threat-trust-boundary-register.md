# AVERGEO Fiber — G2 Threat and Trust-Boundary Register

**Record ID:** G2-SEC-BOUNDARY-001  
**Version:** 0.1.0  
**Status:** Architecture working baseline — review required  
**Authority:** Product Owner; Architecture and Security review roles  
**Scope:** First-release customer-controlled On-Premises target under G2-PO-DEC-001  
**Boundary:** Threat identification and control requirements only. No threat-model workshop, security test, scan, penetration test or independent security review is claimed as completed.

## 1. Purpose and method

This register identifies principal assets, actors, trust boundaries, abuse cases and required control evidence before G3 technical design. It is a threat inventory, not a completed risk assessment. Likelihood, impact, residual risk and risk acceptance require a documented review with the relevant deployment and customer context.

Use STRIDE as a threat-classification aid where useful, and OWASP ASVS 5.0.0 as a candidate application-security verification catalogue. Neither framework replaces the accepted AVERGEO domain invariants or constitutes certification.

## 2. Protected assets

- Customer network inventory: assets, nodes, routes, cables, fibers, splices, topology and as-built representations.
- Logical network state: circuits, endpoints, allocations, capacity, protection groups and service relationships.
- Spatial data: source and derived geometry, CRS metadata, coordinate-operation grids, positional-quality evidence and sensitive infrastructure locations.
- Evidence: photographs, survey files, CAD/BIM, test measurements, import packages, approvals, hashes, versions and provenance.
- Identity and security material: credentials, tokens, keys, tenant memberships, authorization policies, privileged sessions and security audit records.
- Customer and personal data: user identities, contact details, contractual records, operational assignments and attributable actions.
- Operational state: database contents, backups, replicas, exports, caches, jobs, logs, telemetry and upgrade/migration artifacts.
- Product supply chain: application packages, dependencies, update manifests, signatures and release provenance.

## 3. Actors and security principals

| Actor | Trust assumption | Required boundary |
|---|---|---|
| Ordinary human user | Authenticated identity does not imply access to every tenant/resource | Server-side tenant, action and resource-scope authorization |
| Tenant administrator | Administrative authority is scoped, attributable and governed | Cannot bypass core integrity or access another tenant implicitly |
| Asset Owner / Network Operator | Domain authority depends on the specific responsibility and approved delegation | Domain approval is distinct from tenant membership and platform administration |
| External identity provider | Authenticates principals under an agreed contract | AVERGEO validates trusted identity, membership, issuer/audience and lifecycle state |
| Integration/service identity | Non-human identity with declared source and permitted operations | Narrow scopes, credential lifecycle, idempotency, attribution and revocation |
| Field device / transfer station | Device may be lost, stale, compromised or disconnected | Enrollment, device identity, limited operation eligibility and server-side revalidation |
| Product support personnel | No standing customer-data access is presumed | Customer-approved, time-bound, scoped, attributable and audited access |
| Platform/DB operator | Infrastructure privileges may expose stored data | Separation of duties, customer responsibility, secret controls and independent audit |
| External storage/monitoring provider | Provider access and subprocessors depend on contract | Data minimization, tenant scope, encryption/key custody and exit controls |
| Imported source package | Content may be malformed, stale, malicious or unauthorized | Quarantine, provenance, validation, reconciliation and explicit commit authority |

## 4. Trust boundaries

| Boundary ID | Boundary | Primary threats | Required control outcomes | Governing ADR |
|---|---|---|---|---|
| TB-01 | Client/browser/desktop to application API | Forged identity context, injection, replay, broken object-level authorization, request tampering | Server-created trusted context; input validation; protected-action authorization; secure session/token lifecycle; audit | ADR-005, ADR-008 |
| TB-02 | Tenant to tenant | IDOR/BOLA, cache leakage, search/index leakage, export or job scope confusion | Tenant scope enforced at every read/write path including background jobs, files, search, caches, exports and support | ADR-005, ADR-011 |
| TB-03 | User role to privileged action | Privilege escalation, delegated authority misuse, approval collusion, break-glass abuse | Least privilege, separation of duties, explicit protected actions, scoped delegation, time-limited emergency access and security audit | ADR-005 |
| TB-04 | Application service to database | SQL injection, over-privileged service account, cross-tenant query defect, unreviewed migration | Least-privileged database identities, parameterized access, tenant-safe data access, migration review and recovery plan | ADR-005, ADR-012 |
| TB-05 | Import source to canonical domain | Malicious files, parser exploits, spoofed source authority, duplicate/replay, destructive overwrite, CRS deception | Staging/quarantine, file limits, malware controls, source attribution, schema/CRS validation, conflict classification and authorized commit | ADR-008, ADR-007, ADR-009 |
| TB-06 | Evidence metadata to binary storage | Path traversal, unauthorized download, object substitution, malicious content, hash mistaken for authenticity | Independent evidence identity, access checks, content/version integrity, safe storage references, scanning/quarantine and provenance | ADR-009, ADR-005 |
| TB-07 | Domain state to derived projections | Stale graph/search/tile/cache data, cross-tenant derived leakage, projection treated as authority | Source version, tenant scope, freshness disclosure, controlled rebuild and no write-back as canonical truth | ADR-006, ADR-012 |
| TB-08 | Application to external integrations | Confused deputy, overbroad credentials, field authority ambiguity, replay, inconsistent clocks | Per-integration contract, scoped identity, field-level system of record, idempotency, provenance, reconciliation and revocation | ADR-005, ADR-008, ADR-010 |
| TB-09 | Backup/export/replica boundary | Data exfiltration, incomplete deletion, stale credentials, unprotected removable media | Classification inheritance, encryption/key custody policy, access audit, legal-hold propagation, expiry and disposition evidence | ADR-006, ADR-009 |
| TB-10 | Product support to customer environment | Unapproved remote access, cross-tenant access, hidden privileged actions | No standing access; customer approval, narrow scope, expiry, attribution, session audit and post-access review | ADR-005, ADR-011 |
| TB-11 | Build/package/update supply chain | Compromised dependency, unsigned package, tampered update, untracked build artifact | Dependency inventory, provenance, signature verification, vulnerability monitoring, reproducible release evidence and rollback planning | ADR-009, ADR-012 |
| TB-12 | Offline/air-gap transfer | Stolen device, stale authorization, package tampering, replay, clock manipulation | Deferred from first release; before later support require signed manifests, device identity, operation IDs, expiry/staleness policy, revocation and reconciliation | ADR-010 |

## 5. Priority abuse cases for G3 design

| ID | Abuse case | Required design response | Required future evidence |
|---|---|---|---|
| THR-001 | User changes an asset identifier in a request to access another tenant's record | Tenant and resource authorization on every server-side operation; opaque identifiers are not authorization | Cross-tenant negative tests for APIs, files, search, exports and jobs |
| THR-002 | Background job executes under the initiating user's stale or broader context | Verifiable context propagation, explicit service identity and reauthorization at execution time | Job-context isolation and revocation tests |
| THR-003 | Import package claims authority over all fields and overwrites accepted network data | Field-level source authority, staged reconciliation, conflict review and explicit commit | Import conflict and unauthorized-source scenarios |
| THR-004 | Malicious or oversized evidence file exploits a parser or exhausts storage | Quarantine, type/size limits, safe parsing, malware inspection and resource limits | Malformed-file, decompression-bomb and storage exhaustion tests |
| THR-005 | GeoJSON/CSV coordinates are interpreted in the wrong CRS or axis order | Explicit CRS/axis/units and source-vs-transformed representation provenance | CRS ambiguity, axis-order and missing-grid tests |
| THR-006 | Sensitive infrastructure map is exported through a public or weakly protected endpoint | Classification-aware disclosure policy plus tenant/resource authorization | Export authorization and disclosure-control tests |
| THR-007 | A cache, tile, graph projection or report serves data from another tenant or stale source version | Tenant-keyed isolation, source version and freshness controls | Cache poisoning, stale projection and tenant isolation tests |
| THR-008 | Support operator uses privileged access without customer approval | Scoped, time-limited, attributable support access with independent audit | Privileged-access workflow and audit integrity tests |
| THR-009 | Backup, export or offline copy survives disposition or legal-hold changes incorrectly | Copy inventory, hold propagation, expiry and documented technical limits | Backup/export disposition and restore-with-hold tests |
| THR-010 | Integration replays an accepted operation or forges its source identity | Stable idempotency key, authenticated integration identity and replay handling | Duplicate, replay, revocation and partial-batch tests |
| THR-011 | Concurrent allocations or approvals bypass capacity or separation-of-duties rules | Transactional concurrency controls and explicit approval authority | Race, double-allocation and approval-separation tests |
| THR-012 | Compromised package or dependency enters a customer-controlled installation | Signed release artifacts, dependency provenance and vulnerability response process | Signature verification and software composition evidence |

## 6. Required security design principles

1. Authentication, tenant membership, authorization, entitlement and domain authority are separate checks.
2. Deny by default for unclassified external disclosure, untrusted source authority and unapproved privileged access.
3. No client-supplied tenant, actor, role, owner or trusted context is accepted without server-side verification.
4. Every asynchronous operation preserves attributable, verifiable security context and is revalidated at execution/commit.
5. All customer data paths are tenant-scoped: API, database, search, cache, file, tile, export, background job, logs and support.
6. Secrets are never written to ordinary logs; security audit is distinct from domain audit and operational telemetry.
7. Import and evidence processing treat external content as untrusted, including filenames, metadata, archive contents, links and embedded documents.
8. No geometry or measurement creates network connectivity or authoritative asset identity.
9. Backup, export and offline copies remain within the applicable classification, access, retention and legal-hold controls.
10. Core security and integrity safeguards cannot be disabled by edition, module or deployment profile.

## 7. Review status and risk treatment

| Review item | Current status | Closure evidence |
|---|---|---|
| Asset and actor inventory | Drafted in this register | Architecture and Security review |
| Trust-boundary inventory | Drafted in this register | Validate against selected deployment and data-flow diagrams |
| Threat/abuse-case catalogue | Initial 12 cases drafted | Threat workshop; add customer-specific threats and abuse paths |
| Likelihood/impact/residual risk | Not assessed | Named reviewers, context, scoring method and accepted risk owner |
| Security control mapping | Preliminary ADR mapping | Map to OWASP ASVS 5.0.0 requirements and accepted ADR invariants |
| Independent review | Not performed | Independent architecture/security review record |
| Security tests/scans | Not run and not authorized | Separate test authorization and approved scope |

## 8. References

- OWASP Application Security Verification Standard 5.0.0: https://asvs.owasp.org/
- OWASP ASVS downloads and versioned requirements: https://asvs.owasp.org/downloads/
- NIST SP 800-30 Rev. 1 (risk assessment methodology): https://csrc.nist.gov/pubs/sp/800/30/r1/final
- NIST SP 800-53 Rev. 5 (security and privacy control catalogue): https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final

These references are guidance/catalogues. This document does not claim certification or conformance.

**Current disposition:** useful initial G2 threat-boundary baseline; Architecture/Security review and risk assessment remain open. No security validation has been performed.
