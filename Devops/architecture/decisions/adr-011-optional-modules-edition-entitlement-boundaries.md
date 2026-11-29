# AVERGEO Fiber — ADR-011: Optional Modules and Edition Entitlement Boundaries

**Status:** Accepted at architectural-design level — D1–D24 and 24 cross-decision invariants approved on 2026-11-29; implementation validation deferred.  
**Decision owner:** Product Owner  
**Scope:** Product modules, editions, entitlements, commercial grants, deployment capability, licensing, provisioning, expiry, offline/air-gapped operation, module lifecycle, data preservation, compatibility, and entitlement enforcement.  
**Related ADRs:** ADR-001–ADR-010, ADR-012  
**Implementation boundary:** Product architecture and governance contracts only. No licensing server, entitlement service, module code, schema, migration, packaging, or runtime behavior is authorized by this ADR.

## 1. Context

AVERGEO Fiber is one reusable product intended for compact/local, customer-controlled Enterprise, Dedicated/Private Cloud, and centrally operated Cloud deployments. It must support a stable domain core and optional capabilities such as OTDR analysis, advanced analytics, raster/3D processing, field/offline workflows, projects/construction, NOC presentation, and specialized integrations.

Commercial editions, purchased modules, deployment profiles, tenant boundaries, organizational structure, user roles, and authorization are different dimensions. Conflating them creates security gaps, product forks, inconsistent data semantics, accidental data loss when a module is disabled, and edition-specific behavior that corrupts interoperability.

This ADR establishes a product-level entitlement model. It does not decide final prices, sales packages, contractual terms, or the exact commercial contents of Pro and Enterprise.

## 2. Decision drivers

1. One canonical domain model and invariant set across all editions and deployments.
2. Optional modules must be independently bounded, discoverable, versioned, and dependency-governed.
3. Core inventory, identity, topology, optical continuity, circuits, allocations, security, temporal history, spatial semantics, evidence integrity, and data quality cannot be weakened by commercial packaging.
4. Entitlements must be enforced server-side and must not be confused with authorization.
5. Pro, Enterprise, and Cloud may package capabilities differently without creating divergent domain semantics.
6. Local, disconnected, and air-gapped deployments need verifiable entitlement operation without mandatory continuous internet access.
7. Expiry, revocation, downgrade, module removal, and failed renewal must preserve customer data and auditability.
8. Module dependencies, compatibility, upgrades, and decommissioning must be predictable and supportable.
9. Customer-owned data must remain exportable and governable independently of continued purchase of an optional module.
10. Entitlement checks must not become an alternate route around ADR-005 tenant isolation or protected-action authorization.

## 3. Options considered

### Option A — Unified capability catalogue with explicit entitlement grants (selected)
A shared product capability catalogue defines core capabilities, optional modules, edition bundles, dependencies, compatibility, and deployment constraints. A governed entitlement grant makes a capability available to a tenant/deployment for a scoped period or under a perpetual grant. Server-side authorization remains a separate mandatory check.

**Advantages:** consistent product semantics, clear packaging, offline-verifiable grants, controlled dependencies, and no edition forks.  
**Costs:** requires a versioned catalogue, entitlement lifecycle, provisioning, support tooling, and compatibility policy.

### Option B — Separate codebase or domain model per edition
Each edition has its own capabilities and potentially different schemas or business rules.

**Rejected:** creates drift, migration divergence, inconsistent APIs, duplicated security controls, and incompatible data semantics.

### Option C — UI feature hiding as the licensing boundary
All functions exist and only the interface hides unavailable options.

**Rejected:** UI hiding is not enforcement; direct API calls, background jobs, exports, and integrations could bypass the commercial boundary.

### Option D — One unrestricted product with contractual-only module restrictions
All technical capabilities are enabled and limitations exist only in customer contracts.

**Rejected as the sole model:** contract terms remain important, but the product cannot reliably represent, audit, or enforce technical capability grants.

## 4. Approved architectural decisions

### D1 — One product, one canonical domain model
All editions and modules use the same canonical domain semantics, identity rules, integrity invariants, security boundaries, and historical meaning. Commercial packaging may restrict capability availability, not redefine the meaning of stored facts.

### D2 — Separate product dimensions explicitly
The product shall distinguish:
- **Deployment profile:** where/how the platform is operated (local/on-premises, customer-controlled, Dedicated/Private Cloud, Cloud SaaS).
- **Edition:** a commercial package/bundle such as Pro or Enterprise.
- **Module:** a bounded product capability with an explicit contract and lifecycle.
- **Entitlement:** a governed grant allowing a tenant/deployment to use one or more capabilities.
- **Tenant:** the independent security boundary under ADR-005.
- **Organization:** a business/operational structure within a tenant.
- **User and membership:** identity and tenant relationship under ADR-005.
- **Permission:** authorization to perform a protected action on a resource.
- **Deployment capability:** a technical capability available in the actual deployment, independent of commercial entitlement.
None is inferred from another.

### D3 — Define a versioned capability catalogue
A product-owned catalogue shall define stable capability identifiers, names, descriptions, core/optional classification, module ownership, dependencies, conflicts, supported edition bundles, deployment constraints, minimum compatible product/module versions, lifecycle state, and data-retention behavior. Catalogue changes are versioned and attributable.

Capability identifiers are stable opaque product identifiers, not display labels, prices, or edition names. Renaming a label does not silently change capability identity.

### D4 — Protect the invariant-bearing core
The core capability set includes the minimum services required to preserve canonical identity, tenant/security enforcement, authorization, domain integrity, history/provenance, evidence references and integrity, data export, migration/upgrade safety, and essential product administration. Optional modules cannot replace, weaken, or bypass these services.

A capability required to read, preserve, export, migrate, or safely retire existing customer data cannot be commercially disabled in a way that strands or corrupts that data.

### D5 — Bound modules by explicit domain and service contracts
Each module shall declare its responsibilities, owned workflows, public commands/queries/events, data it owns or extends, APIs, permissions it requires, evidence/temporal/spatial behavior, dependencies, configuration, operational resources, and decommissioning behavior.

Modules may depend on shared platform services and other modules only through versioned contracts. They must not reach into another module's private persistence structures or silently assume its presence.

### D6 — Separate module boundaries from deployment processes
A modular monolith is the initial product architecture. A module boundary is a logical ownership and contract boundary, not a mandate for a separate process, database, microservice, container, or independently deployed service. Physical extraction requires evidence and a separately approved architecture decision.

### D7 — Distinguish core, optional, bundled, and deployment-provided capabilities
- **Core:** required for safe operation of the product baseline.
- **Optional module:** separately governable capability.
- **Edition bundle:** commercial grouping of core and optional capabilities.
- **Deployment-provided capability:** infrastructure or adapter capability made available by the operator/customer (for example, a supported storage adapter, GPU, local raster source, or identity provider).
- **Integration capability:** an explicitly configured connection to an external system.
A deployment-provided capability does not itself grant commercial entitlement, and a commercial entitlement does not guarantee hardware, network, provider, or third-party availability.

### D8 — Edition bundles are versioned mappings, not domain types
Pro and Enterprise are commercial bundles whose exact feature matrices are maintained in a product catalogue and commercial policy. Edition names must not appear as domain identity, ownership, lifecycle, authorization role, or data classification. A tenant may change edition without changing the identity or meaning of its assets, circuits, evidence, or history.

The final edition/module/deployment compatibility matrix remains a product/commercial release artifact; this ADR does not invent final prices or promise every combination.

### D9 — Entitlements are explicit, scoped grants
An entitlement grant shall identify, as applicable: grant identity, tenant/deployment scope, capability or bundle, issuer/authority, grant basis, effective time, expiry or perpetual status, product/catalogue compatibility, constraints/quotas, issue time, signature/integrity evidence, status, and supersession/revocation references.

The scope is explicit. A tenant grant does not automatically apply to another tenant, deployment, subsidiary, user, device, or environment. Cross-deployment transfer requires an authorized transfer/reissue process and auditable revocation or supersession of the prior grant.

### D10 — Entitlement is not authorization
A successful entitlement check means a capability is commercially/contractually available within its grant scope. It does not authorize a user to access a tenant, resource, record, workflow, or protected action. Every protected operation must independently pass ADR-005 authentication, tenant-context, resource-scope, and authorization checks.

Conversely, an authorized user cannot use a capability that is not entitled or technically available. The effective decision is the intersection of entitlement, authorization, deployment capability, module health/availability, and applicable domain policy.

### D11 — Enforce entitlements on every execution path
Enforcement applies server-side to interactive APIs, background jobs, scheduled tasks, imports, exports, batch operations, integrations, offline synchronization, report generation, and administrative actions. UI hiding is supplementary only. An unavailable capability must fail closed for new protected effects while allowing safe read/export/recovery operations required by data ownership and continuity policy.

### D12 — Define deterministic capability evaluation
Capability evaluation shall use a documented, versioned decision contract. It considers the target tenant/deployment, capability, grant state and time, edition/module compatibility, product version, dependencies, deployment support, quotas/limits, and any suspension or revocation. Evaluation returns a reasoned outcome such as Available, Not Entitled, Not Yet Effective, Expired, Revoked, Suspended, Incompatible, Dependency Missing, Deployment Unsupported, or Temporarily Unavailable.

Unknown, unverifiable, malformed, or contradictory grants do not authorize new protected effects. The system must distinguish a definitive denial from temporary inability to verify.

### D13 — Govern dependency and incompatibility graphs
Each module declares mandatory and optional dependencies, supported version ranges, conflicts, and migration prerequisites. The catalogue dependency graph must be acyclic for mandatory dependencies. Circular mandatory dependencies are rejected. Optional integrations cannot become hidden mandatory dependencies of the core.

Installing, upgrading, disabling, or removing a module requires dependency evaluation before the change. Incompatible combinations are blocked or handled by a documented migration path; no silent partial activation is allowed.

### D14 — Version compatibility across product, module, catalogue, and data
The product shall distinguish product release version, module version, capability-catalogue version, entitlement format/version, API contract version, and persisted data/schema version. Compatibility is explicit and machine-verifiable where applicable. A product upgrade must not silently reinterpret an old entitlement or make customer data unreadable.

Entitlement format evolution requires a controlled compatibility window, signature/key rotation strategy, and migration/renewal policy. Unsupported versions fail safely with actionable diagnostics.

### D15 — Govern entitlement issuance, renewal, transfer, suspension, and revocation
Only an authorized product/commercial authority may issue or change grants. Issuance and lifecycle changes are attributable and auditable. Renewal creates a new grant/version or governed extension; it does not erase prior grant history. Revocation and suspension have explicit scope, effective time, reason, issuer, and propagation semantics. Reinstatement is a new attributable decision, not silent restoration of an expired record.

### D16 — Support offline and air-gapped entitlement verification
Disconnected deployments may use signed, locally verifiable entitlement artifacts with explicit tenant/deployment binding, validity period or perpetual status, catalogue/product compatibility, issuer identity, and revocation/update strategy. Verification must not require continuous external connectivity.

Offline operation does not mean indefinite authorization or immunity from revocation. The deployment policy shall define maximum accepted staleness, renewal/update channels, trusted time assumptions, recovery for clock uncertainty, and the behavior when a grant expires or cannot be refreshed. These values are product/deployment policy, not universal constants in this ADR.

Air-gap activation and updates use controlled, integrity-verified packages. Packages cannot carry unrestricted credentials or bypass local authorization, deployment policy, or audit.

### D17 — Define expiry and grace behavior without unsafe assumptions
The product shall distinguish entitlement expiry from service outage, payment dispute, administrative suspension, and product support expiry. Any grace period is an explicit commercial/deployment policy with start/end, permitted capabilities, warning state, and audit trail. There is no implicit universal grace period.

After expiry or revocation, new optional protected effects are blocked according to policy. Existing records remain readable to authorized users to the extent required for continuity, audit, legal obligations, and export. The platform must not silently delete or corrupt data.

### D18 — Preserve data and provide safe downgrade/deactivation
Disabling or losing entitlement to a module stops new module-specific operations according to policy but does not automatically delete its data, evidence, history, identifiers, or references. The product shall preserve data integrity and referential resolution, provide authorized read-only access or a suitable export path where applicable, and document which functions become unavailable.

A downgrade must be preflighted for dependencies, data volume, unsupported features, and required exports. It cannot silently discard data, rewrite historical facts, break core records, or invalidate another module's references. Any transformation is versioned, attributable, reversible where technically feasible, and subject to backup/restore safeguards.

### D19 — Govern module installation, activation, suspension, and decommissioning
Module lifecycle states shall distinguish Available, Eligible, Installed, Configured, Active, Suspended, Disabled, Deprecated, and Decommissioned as separate concepts where applicable. Entitlement does not mean installation; installation does not mean configuration; configuration does not mean operational health.

Decommissioning requires dependency analysis, data/evidence disposition plan, retention/legal-hold review under ADR-006, evidence handling under ADR-009, API/event compatibility plan, export availability, and explicit approval. A module cannot be removed while it owns unresolved work or indispensable data without a governed transfer/archive strategy.

### D20 — Keep data ownership, export, and portability independent
Customer/tenant data remains governed by the applicable ownership, contract, tenant, retention, and legal rules, not by whether a module is currently licensed. The product shall provide documented export and migration mechanisms for customer data and associated metadata, temporal/provenance context, evidence references, spatial semantics, and relationships, subject to authorization and lawful restrictions.

Exports must declare format/version, scope, completeness limitations, CRS and spatial metadata where applicable, evidence manifests, and integrity/provenance information. A proprietary module must not make core customer data hostage to renewal.

### D21 — Apply tenant isolation and secure administration to entitlements
Entitlement records, activation artifacts, usage information, support operations, and diagnostics are tenant/deployment scoped under ADR-005. Platform operator access, cross-tenant support, emergency entitlement repair, and key-management actions require privileged, scoped, time-limited, attributable controls. No commercial administrator receives blanket domain access merely by changing a licence.

### D22 — Govern quotas, usage limits, and metering
Where a grant contains limits (for example, managed assets, users, storage, processing volume, concurrent jobs, or retention tiers), the metric, counting unit, aggregation window, scope, threshold behavior, and source of truth are explicit and versioned. Limits must be deterministic and auditable. Quotas cannot corrupt or partially apply a domain transaction. The product distinguishes hard limits, soft limits, warnings, and rate limits.

No quota or usage metric is selected as universal by this ADR. Metering must minimize personal data and must not leak another tenant's activity.

### D23 — Treat feature flags as rollout controls, not entitlements
Feature flags may control staged rollout, experiments, emergency disablement, or operational availability. They are not a substitute for entitlement grants, authorization, or deployment capability. Flag changes are versioned, scoped, attributable, and cannot bypass security or domain invariants. An entitled module may be temporarily unavailable due to rollout or health controls; the reason is reported distinctly.

### D24 — Maintain capability transparency and audit
Administrators shall be able to inspect the effective capability state, grant source, scope, validity, dependency status, deployment compatibility, quota state, and reason for denial, subject to authorization. Audit events cover grant issuance/change/revocation, activation/deactivation, module lifecycle changes, policy/catalogue updates, quota overrides, offline artifact import, and privileged intervention.

Logs and reports must not expose signing secrets, private keys, other tenants' grants, or sensitive commercial information beyond the actor's authority.

## 5. Cross-decision invariants

The following 24 invariants are part of the approved architectural baseline:

1. One canonical domain model and core invariant set apply across all editions and deployment profiles.
2. Deployment profile, edition, module, entitlement, tenant, organization, user, membership, permission, and infrastructure capability remain distinct.
3. Commercial packaging cannot redefine domain identity, ownership, topology, connectivity, lifecycle, or historical meaning.
4. Core integrity, security, history, export, and migration safeguards cannot be made optional.
5. Every module has an explicit bounded responsibility and versioned contract.
6. Logical module boundaries do not mandate separate processes or microservices.
7. Deployment-provided capability does not imply commercial entitlement.
8. Edition bundles are versioned catalogue mappings, not domain or security roles.
9. Entitlement grants are explicit, scoped, attributable, and time-aware.
10. Entitlement never substitutes for authentication, tenant isolation, or authorization.
11. Every protected execution path enforces entitlement server-side.
12. Unknown or unverifiable entitlement does not authorize new protected effects.
13. Mandatory module dependencies are explicit, compatible, and acyclic.
14. Product, module, catalogue, grant, API, and data versions are distinct and compatibility-governed.
15. Grant lifecycle changes preserve prior grant history and actor/reason provenance.
16. Air-gapped verification is local and integrity-protected; it does not bypass policy.
17. Grace periods and offline staleness limits are explicit policy, never assumed defaults.
18. Expiry/revocation blocks governed new effects without destructive data loss.
19. Module disablement does not erase data, evidence, history, or referential integrity.
20. Downgrade/decommissioning is preflighted, governed, attributable, and recoverable where feasible.
21. Customer data export/portability is not contingent on ongoing optional-module entitlement.
22. Entitlement administration remains tenant-safe and subject to privileged-access controls.
23. Quotas and metering are explicit, deterministic, auditable, and transaction-safe.
24. Feature flags are rollout controls, not entitlement or authorization mechanisms.

## 6. Boundaries with related ADRs

| ADR | Responsibility boundary |
|---|---|
| ADR-001 | Asset identity, ownership, responsibility, lifecycle, merge/split, and identity lineage. Editions cannot change these semantics. |
| ADR-002 | Physical graph, nodes, segments, routes, installation, and containment. Module absence cannot reinterpret physical connectivity. |
| ADR-003 | Cable construction, fibers, endpoints, splices, terminations, passive paths, and optical tracing. |
| ADR-004 | Logical circuits, services, resource allocations, capacity, protection, and change impact. |
| ADR-005 | Tenant, identity, trusted context, authorization, privileged administration, and security audit. Entitlement is an additional gate, not a replacement. |
| ADR-006 | Temporal history, provenance, correction, retention, legal hold, and erasure. |
| ADR-007 | Spatial representations, CRS, transformations, positional quality, and spatial lineage. |
| ADR-008 | Import, validation, source authority, reconciliation, and commit. |
| ADR-009 | Evidence identity, versions, storage abstraction, integrity, access, and retention. |
| ADR-010 | Offline operation, synchronization, revocation revalidation, conflicts, and air-gap exchange. |
| ADR-012 | Persistence, spatial/graph implementation capabilities, schema evolution, and migration. Entitlement records must use the selected persistence and migration governance. |

## 7. Product capability classification — initial architectural baseline

This table classifies capability families for architecture only. It is not a final commercial promise or price list.

| Capability family | Architectural classification | Boundary |
|---|---|---|
| Identity, tenant/security, authorization, audit, temporal provenance | Core platform | Never optional where needed to preserve integrity/security/history. |
| Asset inventory, network topology, cable/fiber connectivity, circuit/allocation integrity | Core domain | Editions may vary scale or workflow depth, not domain truth. |
| Essential GIS workspace, CRS semantics, spatial validation | Core platform capability | Advanced raster/3D/large-scale analytics may be optional. |
| Data import, validation, reconciliation, evidence access/export | Core platform services | Specialized adapters and high-volume automation may be optional. |
| Basic incident/work tracking and essential reporting | Core workflow capability | Advanced automation, analytics, and NOC presentation may be optional. |
| OTDR parsing/analysis and advanced measurement workflows | Optional module | Requires evidence/measurement contracts and supported format matrix. |
| Advanced forecasting, resilience simulation, spatial heatmaps | Optional module | Must disclose assumptions, freshness, and validation limits. |
| Offline field client and advanced synchronization workflows | Optional module/capability | Core server-side security, history, and data-integrity rules remain mandatory. |
| Projects/construction management | Optional or phased domain module | Must preserve accepted As-Built and asset history semantics. |
| Raster catalog/advanced raster processing, 3D/BIM/digital-twin context | Optional capability/module | Uses ADR-007 semantics; no assumption that all deployments provide GPU or large storage. |
| NOC/video wall and advanced operational display | Optional experience module | Presentation cannot become a source of domain truth. |
| Customer-specific integrations and vendor adapters | Optional integration modules | Contract, authorization, import/reconciliation, and audit remain mandatory. |

The commercial owner must publish a separately versioned edition/module/deployment compatibility matrix before selling a specific bundle. This ADR deliberately does not assert that every candidate capability is included in Pro, Enterprise, or Cloud.

## 8. Future validation requirements — not executed

The following ENT-001–ENT-030 requirements define future validation evidence. They are not runtime tests, do not prove implementation exists, and do not authorize execution.

| ID | Scenario | Required outcome |
|---|---|---|
| ENT-001 | Same canonical asset represented under two editions | Identity and domain meaning remain identical. |
| ENT-002 | User with permission but no module entitlement invokes module API | Server denies protected effect; UI hiding is not relied upon. |
| ENT-003 | Entitled user lacks resource permission | ADR-005 authorization denial remains effective. |
| ENT-004 | Entitlement exists but deployment lacks required adapter/capability | Capability is unavailable with a distinct reason. |
| ENT-005 | Entitlement is tenant A scoped and user targets tenant B | No cross-tenant capability leakage or effect. |
| ENT-006 | Mandatory dependency missing | Activation is blocked before partial module operation. |
| ENT-007 | Catalogue introduces a mandatory dependency cycle | Catalogue validation rejects the cycle. |
| ENT-008 | Product/module versions incompatible | Upgrade/activation is blocked or follows a declared compatibility path. |
| ENT-009 | Grant is malformed, unsigned, or signed by unknown authority | New protected effects fail closed. |
| ENT-010 | Grant is not yet effective | Capability is denied with Not Yet Effective outcome. |
| ENT-011 | Grant expires | New optional operations follow expiry policy; data is preserved. |
| ENT-012 | Grant is revoked while deployment is offline | Offline staleness policy is applied; reconnect revalidates and records outcome. |
| ENT-013 | Air-gapped deployment imports signed grant package | Integrity, issuer, scope, validity, and catalogue compatibility are verified locally. |
| ENT-014 | System clock is uncertain or moved backwards | Trusted-time policy prevents unintended extension of entitlement. |
| ENT-015 | Grace period configured | Only explicitly permitted capabilities remain available during the recorded interval. |
| ENT-016 | Module disabled with existing records | Records, history, evidence references, and relationships remain intact. |
| ENT-017 | Edition downgrade with advanced data present | Preflight identifies dependencies and data; no silent loss occurs. |
| ENT-018 | Module decommission requested with unresolved work | Decommission is blocked or requires governed transfer/archive. |
| ENT-019 | Optional module schema/data must be migrated | Migration preserves core invariants and references. |
| ENT-020 | Customer requests export after module entitlement expiry | Authorized export preserves data and relevant metadata. |
| ENT-021 | Quota reached during a multi-record transaction | Transaction outcome is atomic or explicitly governed; no partial corruption. |
| ENT-022 | Metering aggregates tenant usage | No other tenant's usage or existence is disclosed. |
| ENT-023 | Feature flag disables rollout for entitled module | Outcome is distinguished from Not Entitled and authorization denial. |
| ENT-024 | Background job executes optional capability | Entitlement and actor/service authorization are checked server-side. |
| ENT-025 | Integration invokes optional API | Same entitlement, tenant, and authorization gates apply. |
| ENT-026 | Entitlement issuer/key rotates | Valid grants remain verifiable through the documented transition; revoked keys are handled safely. |
| ENT-027 | Grant transferred to another deployment | Old scope is revoked/superseded and new scope is attributable. |
| ENT-028 | Privileged operator repairs entitlement | Scope, actor, reason, duration, and audit evidence are recorded. |
| ENT-029 | Catalogue update changes module classification | Existing grants and data are not silently reinterpreted. |
| ENT-030 | Core workflow runs with every optional module absent | Core identity, inventory, integrity, audit, history, and export remain operational. |

## 9. Consequences and risks

### Benefits
- A stable product core across commercial packages and deployment profiles.
- Explicit, testable boundaries between commercial availability and security authorization.
- Safer offline/air-gapped licensing without continuous external dependency.
- Predictable module dependencies, upgrades, downgrade, and decommissioning.
- Reduced risk of customer data lock-in or destructive expiry behavior.
- Clearer product packaging and supportability.

### Costs and trade-offs
- Requires a maintained capability catalogue, grant lifecycle, signing/trust model, and administrative tooling.
- Offline revocation and trusted-time behavior need careful policy and threat modelling.
- Optional modules must define contracts and data ownership before implementation.
- Downgrade and export may require compatibility tooling and retained read/export components.
- Commercial packaging must be maintained separately from engineering architecture.

### Principal risks and mitigations

| Risk | Mitigation |
|---|---|
| UI-only feature hiding | Server-side enforcement on every execution path. |
| Edition forks | One domain model and shared invariants. |
| Licence outage disables core | Separate verification availability from core data safety; define bounded offline policy. |
| Expiry strands customer data | Preserve read/export/migration and historical references. |
| Module dependency creates hidden coupling | Versioned dependency graph and contract ownership. |
| Entitlement confused with permission | Independent entitlement and ADR-005 authorization gates. |
| Offline clock manipulation extends licence | Explicit trusted-time and staleness policy; no universal default. |
| Support operator gains broad access | ADR-005 privileged-access controls and audit. |

## 10. Standards and reference alignment

This ADR defines product architecture, not a licensing protocol or legal interpretation. Relevant security and software-governance practices may inform later implementation, including:
- **ISO/IEC 27001 and ISO/IEC 27002:** information-security management and control guidance; reference is not certification or conformance.
- **OWASP Application Security Verification Standard:** useful guidance for server-side access control, authorization enforcement, and fail-secure behavior; it does not define AVERGEO's commercial entitlement model.
- **W3C Verifiable Credentials Data Model:** may inform interoperable signed grant representation if selected later; it is not required by this ADR and does not replace authorization, revocation policy, or product catalogue governance.
- **RFC 7519 (JWT)** or other signed formats may be evaluated for compact grant artifacts, but no token format, algorithm, key system, or online licensing vendor is selected here.

Any later conformance claim must identify the exact published version, scope, implemented controls, and evidence. No certification or conformance is claimed.

## 11. Explicit non-goals and implementation boundary

This ADR does not:
- set prices, subscription lengths, contractual terms, final Pro/Enterprise feature lists, or sales commitments;
- select a licence server, payment processor, token format, cryptographic algorithm, key-management product, identity provider, or metering vendor;
- authorize implementation of entitlement APIs, schemas, migrations, module packaging, background enforcement, or licensing UI;
- choose exact offline grace periods, revocation propagation limits, quota values, or legal retention periods;
- authorize runtime, penetration, offline, air-gap, concurrency, upgrade, downgrade, or export testing;
- declare ENT-001–ENT-030 executed.

Implementation requires a separately approved scope, commercial matrix, threat model, trust/key lifecycle, module contracts, data-preservation plan, and recorded validation evidence.

## 12. Decision summary

AVERGEO Fiber adopts a unified, versioned capability catalogue and explicit tenant/deployment-scoped entitlement grants. Edition bundles and optional modules control commercial capability availability without changing the canonical domain model. Entitlement is independent of ADR-005 authorization and deployment capability. All execution paths enforce entitlements server-side. Offline and air-gapped deployments use locally verifiable grants under explicit staleness and trusted-time policy. Expiry, downgrade, and module decommissioning preserve customer data, history, evidence, and exportability.

## 13. Approval record

- **Approved scope:** D1–D24 and 24 cross-decision invariants, architectural-design level.
- **Approval date:** 2026-11-29.
- **Decision owner:** Product Owner.
- **Validation status:** ENT-001–ENT-030 are future validation requirements; not executed.
- **Implementation authorization:** Not granted.
- **ADR closure:** Remains open pending separately authorized implementation validation and evidence review.
