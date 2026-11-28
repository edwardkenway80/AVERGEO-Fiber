# AVERGEO Fiber — ADR-005: Tenant, Organization, Authorization and Audit Context

**Status:** Accepted at architectural-design level — D1–D14 approved; implementation validation deferred  
**Priority:** P0  
**Publication branch:** main  
**Original drafting branch:** foundation/technical-baseline  
**Decision owner:** Product owner  
**Scope:** Tenant boundaries, organizational structure, identity, authentication context, authorization, delegated access, service identities, privileged operations, and security audit context.

---

## 1. Context

AVERGEO Fiber is designed as one independent product supporting three deployment and commercial profiles:

- **Pro:** Professional or small-team deployment, commonly within one organization.
- **Enterprise:** Customer-controlled deployment with potentially complex organizational structures, delegated administration, and integrations.
- **Cloud:** Centrally operated multi-tenant service with strict isolation between customer tenants.

These deployment profiles must share the same domain semantics and security invariants.

The architecture must distinguish concepts that are frequently conflated:

- Tenant identity is not organizational identity.
- A user identity is not a tenant membership.
- Authentication is not authorization.
- A role assignment is not unrestricted access to every resource.
- Organizational hierarchy does not automatically grant access to all subordinate data.
- A database boundary is not, by itself, a complete security model.
- An audit record is not necessarily proof that an operation was authorized or successful.

ADR-001 establishes asset identity and the importance of ownership-scoped external identifiers. ADR-002 and ADR-003 define physical network structures and connectivity. ADR-004 defines logical circuits, services, allocations, capacity, lifecycle, and business auditability.

ADR-005 establishes the security and organizational context under which those domain objects may be accessed and modified.

It does not select a database, authentication server, authorization framework, identity provider, or deployment technology.

## 2. Decision drivers

1. Strict tenant isolation in Cloud.
2. Support for simple Pro installations and complex Enterprise organizations.
3. Stable domain identities independent of customer identity providers.
4. Explicit and auditable tenant membership.
5. Fine-grained authorization over domain resources.
6. Consistent enforcement across APIs, imports, exports, background jobs, files, and integrations.
7. Least privilege and separation of duties.
8. Trusted attribution of human and machine actors.
9. Protection against unauthorized cross-tenant and cross-organization access.
10. Preservation of historical security and business decisions.
11. Configurable organizational and operational policies without weakening core security invariants.
12. Portability across deployment profiles.

## 3. Considered architectural options

### Option A — One unified tenant-aware security model

A common tenant, identity, organization, authorization, and audit model is used across all deployment profiles. Physical isolation and operational configuration may differ by deployment.

### Option B — Separate security models per edition

Pro, Enterprise, and Cloud use different domain identities, authorization structures, and access-control semantics.

### Option C — Tenant identity as a mandatory organizational attribute

Every organization is treated as a tenant, and the tenant boundary is derived from the organization hierarchy.

### Evaluation

**Option A is recommended.**

Option B creates product fragmentation and inconsistent security behavior.

Option C incorrectly conflates commercial/security isolation with organizational structure. One tenant may contain several organizations, and an organization may have multiple operational units without becoming a separate tenant.

---

# 4. Architectural decisions

## Decision 1 — Tenant as an Independent Security Boundary

**Decision:** Tenant is an independent domain and security entity with a stable identity, distinct from organizations, users, and deployment instances.

Approved design rules:

1. A Tenant represents an independently governed customer or customer environment within the product's tenancy model.
2. Tenant identity is stable and does not depend on organization names, customer codes, domains, or database identifiers.
3. A tenant owns or governs its tenant-scoped data and its organizational and authorization policies.
4. Tenant boundaries are mandatory security boundaries in Cloud.
5. Pro and Enterprise retain the same tenant semantics even when deployed as a single-tenant installation.
6. One Enterprise tenant may contain multiple organizations, business units, departments, and operational teams.
7. A tenant must not gain access to another tenant's resources through organizational relationships, shared identifiers, integrations, or administrative convenience.
8. Tenant suspension or termination must follow an explicit lifecycle and must not silently erase historical records or audit evidence.
9. Cross-tenant collaboration, where required, must be represented through explicit, authorized sharing relationships. It is never inferred from common ownership, location, or integration.
10. A deployment instance and a tenant are separate concepts. One deployment may host one or multiple tenants according to its approved deployment profile.
11. Tenant is a security and governance boundary; it does not replace or redefine the legal or operational ownership of assets, which remains governed by ADR-001.
12. Tenant membership, administration, or data access must not be inferred from an asset's owning, operating, maintaining, or responsible organization.

**Consequences:** Tenant becomes the primary logical security boundary without forcing every customer into a particular organizational structure or database architecture.

## Decision 2 — Deployment Isolation Profiles

**Decision:** The product shall use one tenant-aware security model while supporting deployment-specific isolation profiles.

Proposed design rules:

1. **Pro:** A single-tenant deployment is the default profile. Its internal tenant context remains explicit even if there is only one tenant.
2. **Enterprise:** Customer-controlled deployment supports the customer's approved isolation and organizational requirements. It may operate as a single tenant or support multiple tenant boundaries where explicitly required.
3. **Cloud:** Multi-tenancy is supported, with strict isolation of tenant-owned data and tenant-scoped operations.
4. The same domain identity and authorization rules apply across all profiles.
5. Physical isolation may be implemented through separate deployment instances, databases, schemas, partitions, row-level controls, or combinations of these mechanisms.
6. No single physical database-isolation strategy is mandated by this ADR.
7. Every deployment profile must demonstrate that its chosen isolation mechanism satisfies the same logical tenant-security invariants.
8. Isolation must cover more than primary records: files, attachments, search indexes, caches, exports, reports, background jobs, integration messages, and backups must preserve tenant boundaries.
9. Cross-tenant administrative operations, if supported by the platform operator, require a separately governed privileged-access mechanism.
10. A deployment must not be considered secure merely because tenant identifiers are included in records.
11. An isolation profile is a product-level logical and assurance contract, not a mandate for one physical architecture. Each deployment must document its selected mechanisms, threat assumptions, operational controls, and evidence that the common invariants are met.
12. The product must not silently downgrade an approved isolation profile when moving between deployment environments or editions.

**Consequences:** The product remains portable across local, customer-controlled, and centrally hosted deployments without introducing separate security architectures.

## Decision 3 — Organization and Organizational Hierarchy

**Decision:** Organization is an independent organizational entity within a tenant. Organizational hierarchy is explicitly represented and does not automatically grant access.

Proposed design rules:

1. An Organization has its own stable identity and belongs to a tenant.
2. A tenant may contain multiple organizations.
3. Organizations may have parent-child relationships where required.
4. Organizational structures may represent companies, subsidiaries, business units, departments, regions, operational units, or teams.
5. Organizational hierarchy must not be confused with the physical network topology or ownership of a network asset.
6. An organization may own, operate, maintain, administer, or be responsible for resources through explicit domain relationships.
7. Organizational parentage alone does not grant unrestricted access to all child organizations or their resources.
8. Access inheritance must be explicitly defined by authorization policy and scope; the default is no inheritance.
9. Organizational restructuring must preserve historical identity and attribution.
10. Transferring an asset or responsibility between organizations must follow the ownership and lifecycle rules of the relevant domain, including ADR-001.
11. Organizational identifiers and external codes are governed separately from immutable internal identities.

**Consequences:** Complex Enterprise structures can be represented without turning organizational hierarchy into an implicit privilege-escalation mechanism.

## Decision 4 — Identity, User Principal and Tenant Membership Separation

**Decision:** Identity, product user principal, and tenant membership are separate concepts.

Proposed design rules:

1. An authenticated identity represents an individual or machine recognized by an authentication authority.
2. A User Principal represents the corresponding identity within AVERGEO's security domain.
3. A User Principal has a stable internal identity independent of username, email address, display name, or external identity-provider identifier.
4. External identity-provider identifiers are stored as governed identity mappings, not used as the sole internal primary identity.
5. A User Principal may be associated with multiple tenants through explicit Tenant Membership records when the deployment and policies permit it.
6. A User Principal may have different roles and permissions in different tenants.
7. Tenant membership is not implied by successful authentication.
8. A user without an active membership or explicit authorized access relationship must not access tenant-owned resources.
9. Deactivation of an external identity or membership must not silently delete historical actions or audit attribution.
10. Duplicate identities from different identity providers must be resolved through an explicit identity-linking process, not automatically merged using email equality alone.
11. Machine identities are not represented as human users.
12. Identity linking, unlinking, suspension, and recovery must be attributable and auditable.

**Consequences:** A person can work with multiple customers without mixing their roles, memberships, or data boundaries.

## Decision 5 — Authentication and Trusted Security Context

**Decision:** Authentication establishes the identity of the caller; authorization determines what that caller may do. Tenant context must be resolved through trusted server-side mechanisms.

Proposed design rules:

1. Authentication establishes the verified identity of a human user, service account, or external system.
2. Authentication success does not automatically grant access to any tenant or resource.
3. The active tenant context must be resolved from trusted identity and membership information, together with the deployment's authorized tenant-selection mechanism.
4. A tenant identifier supplied by a client, URL, header, request body, or UI selection is not authoritative by itself.
5. The server must validate that the authenticated subject is authorized to operate in the resolved tenant.
6. The active organizational context must also be validated against the subject's memberships and applicable authorization policy.
7. A user who belongs to multiple tenants must explicitly operate within one validated tenant context for each operation.
8. The server must not accept a client-provided organization or tenant context as proof of permission.
9. Authentication tokens and sessions must be validated according to their issuer, audience, validity, intended use, and applicable security policy.
10. Token expiry, revocation, session termination, and identity suspension must be respected by protected operations.
11. Authentication and identity-provider failures must not cause the system to fall back to unrestricted access.
12. Authentication methods may vary by deployment, including local identity management or federation with an external identity provider.

**Consequences:** Tenant and organization context become trusted authorization inputs rather than user-controlled request parameters.

## Decision 6 — Hybrid Authorization Model: RBAC and ABAC

**Decision:** Authorization shall use a hybrid model combining Role-Based Access Control (RBAC) and Attribute-Based Access Control (ABAC).

Proposed design rules:

1. RBAC provides understandable permission bundles through named roles.
2. ABAC evaluates relevant attributes of the subject, resource, requested action, and environment.
3. Authorization decisions may consider:
   - Subject identity and active status.
   - Tenant membership.
   - Organization membership and scope.
   - Assigned roles and explicit permissions.
   - Resource ownership and organizational responsibility.
   - Resource classification and sensitivity.
   - Requested action.
   - Operational state and applicable workflow.
   - Relevant contextual restrictions.
4. Roles are assigned within an explicit tenant and, where required, an organizational scope.
5. Roles must not be interpreted as global permissions unless explicitly defined as platform-level privileges.
6. ABAC policies may refine access but must not override tenant isolation or core integrity invariants.
7. Permission evaluation must be performed by trusted server-side authorization logic.
8. Authorization must default to deny when no applicable policy grants access.
9. Permissions must be validated for every protected operation, not merely when a user opens a page or establishes a session.
10. New resources and operations must not become accessible by default because no policy has yet been written.
11. Policies must be identifiable, versioned, reviewable, and attributable.
12. A policy evaluation must be explainable enough to identify the subject, resource, requested action, relevant policy, and decision outcome.

**Consequences:** The product supports simple role assignments while retaining the contextual precision needed for large network operators and complex operational environments.

## Decision 7 — Resource Scope and Access Inheritance

**Decision:** Authorization is evaluated against explicit resource scope and governed relationships. Organizational or geographical proximity alone does not grant access.

Proposed design rules:

1. Supported authorization scopes include:
   - Platform.
   - Tenant.
   - Organization.
   - Organizational unit.
   - Operational team or project, where applicable.
   - Explicit resource or resource group.
2. A role assignment must identify its applicable scope.
3. A permission granted at one scope does not automatically extend to unrelated scopes.
4. Parent-to-child permission inheritance is permitted only through explicit, versioned policy.
5. Inheritance must define which actions and resource types are covered and whether exceptions are allowed.
6. Access to an asset, network, cable, fiber, circuit, service, or allocation must be evaluated against its applicable ownership, responsibility, tenant, and organizational context.
7. Resource sharing between organizations in the same tenant must be explicit where the resource's sensitivity or responsibility requires it.
8. Geographic proximity, shared routes, common ducts, or network connectivity must never be interpreted as authorization relationships.
9. A resource transfer or organizational reassignment must trigger appropriate authorization reassessment.
10. Missing or unresolved ownership and organizational context must not result in broader access.

**Consequences:** Access follows explicit responsibility and scope rather than assumptions based on hierarchy or geography.

## Decision 8 — Permission Semantics and Protected Operations

**Decision:** Permissions are defined as explicit actions over typed resource categories, with sensitive operations separately controlled.

Proposed design rules:

1. Permissions represent actions such as:
   - Read.
   - Create.
   - Update.
   - Delete or retire, where permitted.
   - Approve.
   - Assign or release resources.
   - Export.
   - Import.
   - Configure.
   - Administer.
2. Permissions must be associated with relevant resource categories and scopes.
3. A generic Administrator role must not imply the ability to bypass all domain integrity rules.
4. Sensitive operations require explicit authorization, including:
   - Tenant administration.
   - Organizational restructuring.
   - Identity and role administration.
   - Resource ownership transfer.
   - Circuit activation and decommissioning.
   - Allocation and release.
   - As-Built acceptance.
   - Security policy modification.
   - Bulk export.
   - Privileged integration configuration.
5. Read permission does not imply export permission.
6. Create or update permission does not imply approval permission.
7. Approval permission does not automatically imply permission to perform the approved operation.
8. UI visibility is not a security boundary; hidden controls must still be protected by server-side authorization.
9. Bulk operations must validate authorization for their full target scope.
10. Unauthorized operations must be rejected without partially changing authoritative data.
11. Authorization checks must be enforced at the authoritative service or application boundary for every operation, including direct API calls and asynchronous execution; UI checks are supplementary only.
12. Permission names and role labels must have documented semantics and must not be treated as interchangeable across resource types without an explicit policy mapping.

**Consequences:** Permissions reflect operational responsibilities and protect critical network operations from overly broad administrative roles.

## Decision 9 — Delegation, Separation of Duties and Approval Authority

**Decision:** Delegated authority and separation of duties are explicit authorization relationships and workflow constraints.

Proposed design rules:

1. A user may receive delegated authority only through an explicit, attributable, and scope-limited assignment.
2. Delegation must specify the delegator, delegate, scope, permitted actions, validity period, and reason where required.
3. Delegation must not exceed the delegator's own authorized scope.
4. Delegation may be temporary and must support expiry and revocation.
5. High-impact operations may require separation between the requester, reviewer, approver, and executor.
6. Where policy requires independent approval, the same person must not satisfy incompatible roles in the same approval transaction.
7. Approval authority is distinct from technical execution authority.
8. A delegated administrator cannot bypass tenant isolation, identity integrity, or core domain invariants.
9. Emergency exceptions must use a separate controlled mechanism and must be recorded for subsequent review.
10. Approval and delegation policies must be versioned and their applied versions retained with the resulting decisions.
11. Separation-of-duties rules must be evaluated across the complete approval transaction, including delegated and service-initiated steps, so role changes cannot be used to satisfy incompatible duties artificially.
12. The product must support policy-defined thresholds and exceptions, but an exception must be explicit, scoped, attributable, time-bounded where appropriate, and reviewable; it must not override immutable security or domain invariants.

**Consequences:** Enterprise governance can enforce accountability without hard-coding one universal organizational workflow.

## Decision 10 — Service Accounts and External System Identities

**Decision:** Non-human actors have independent identities, explicit authorization, and traceable ownership.

Proposed design rules:

1. Service accounts and integration identities are distinct from human User Principals.
2. Every non-human identity must have an identifiable owner or responsible organization.
3. Each identity must be assigned only the permissions required for its documented purpose.
4. Service identities must be restricted by tenant, scope, resource categories, and permitted operations.
5. Interactive human login must not be assumed for a machine identity.
6. Credentials, certificates, and tokens must be governed through controlled issuance, rotation, expiry, and revocation.
7. Integration identities must not inherit the privileges of the user who configured the integration.
8. Background jobs, imports, exports, scheduled tasks, and event consumers must execute under an attributable machine or delegated execution identity.
9. A machine identity must not impersonate a human actor without an explicit, authorized delegation mechanism that preserves both identities.
10. External integrations must respect the contracts, ownership, and reconciliation rules established in ADR-004.
11. Failed or revoked integration identities must not retain access through cached or stale authorization context.
12. Credentials and secrets must never be exposed in logs, audit records, error messages, or ordinary configuration exports; secret material handling remains subject to a separate implementation/security design.
13. Service identity lifecycle must include accountable provisioning, ownership transfer, periodic review, suspension, and decommissioning.

**Consequences:** Automated operations remain secure and attributable without disguising machine activity as human activity.

## Decision 11 — Security Context Propagation and Isolation Across Operations

**Decision:** A validated security context must be consistently propagated across all operations that access or modify protected resources.

Proposed design rules:

1. The security context includes, as applicable:
   - Authenticated subject.
   - Subject type.
   - Tenant identity.
   - Active organizational scope.
   - Assigned authorization context.
   - Delegation information.
   - Request or correlation identity.
   - Relevant policy/version references.
2. The context is established and validated by trusted application boundaries.
3. Downstream operations must not reconstruct tenant identity from untrusted input.
4. API requests, database operations, search, reporting, file access, background jobs, asynchronous events, imports, exports, and integrations must preserve the applicable security scope.
5. Queued work must retain a verifiable originating actor or an explicitly designated service identity.
6. Authorization must be re-evaluated when queued work executes if the relevant permissions, identity, membership, or policy may have changed.
7. Cached data and search results must not be returned across tenant or unauthorized organizational boundaries.
8. Bulk exports and generated reports must enforce the same resource scope as direct reads.
9. File references and storage locations must not be treated as authorization grants.
10. Failure to resolve or validate a required security context must stop the protected operation.
11. Context propagation must not permit a less-trusted downstream component to elevate the caller's privileges.
12. Transactional operations must preserve the security context in their resulting audit records.
13. Context propagation must resist confused-deputy behavior: a downstream component may act only within the authority explicitly delegated to it and may not elevate the originating subject or its own service identity.
14. A queued command must carry a verifiable, integrity-protected reference to its initiating context or a clearly designated service execution context; it must not rely on mutable client-supplied identity fields.

**Consequences:** Security enforcement is consistent beyond the interactive application and covers the full product execution lifecycle.

## Decision 12 — Security Audit and Actor Attribution

**Decision:** Security audit is an independent, attributable record of security-relevant activity and decisions, complementary to the business audit and domain history defined in ADR-004.

Proposed design rules:

1. Security audit records must capture relevant authentication, authorization, identity, membership, role, policy, delegation, privileged-access, and administrative events.
2. Audit events must identify the actor:
   - Human principal.
   - Service account.
   - External system.
   - Platform operator or privileged administrator.
3. Where a human initiates an operation executed by a service identity, both the originating actor and executing identity must be distinguishable.
4. Records must identify the tenant and organizational context where applicable.
5. Relevant events must include action, target resource, timestamp, outcome, and correlation reference.
6. Authorization denials and security-relevant failures must be recorded according to a governed security logging policy.
7. Privilege grants, revocations, role changes, membership changes, policy changes, and emergency access must be auditable.
8. Audit records must distinguish attempted, authorized, executed, rejected, and completed operations where the event lifecycle requires it.
9. Sensitive credentials, authentication secrets, access tokens, and unnecessary personal data must not be written into audit logs.
10. Audit records must be protected against unauthorized modification and deletion.
11. Audit access must itself be authorized and auditable.
12. Retention and archival must follow applicable legal, contractual, security, and operational requirements.
13. Audit records must preserve sufficient evidence to investigate suspected cross-tenant access or privilege escalation.
14. A security audit event does not replace the domain event or business decision record.
15. Audit events should distinguish the time of the security decision from the time the event was recorded when delayed or asynchronous processing makes that distinction material.
16. Audit integrity controls must make unauthorized alteration or deletion detectable; the ADR does not prescribe a particular append-only storage or cryptographic mechanism.

**Boundary with ADR-004:** ADR-004 owns business and domain traceability for circuits, services, allocations, changes, and operational decisions. ADR-005 owns the security context and attribution needed to establish who authenticated, who was authorized, under which scope and policy, and what security decision occurred. Related records may reference one another without duplicating their authoritative responsibilities.

**Consequences:** Security investigations and business-history reconstruction remain connected but semantically distinct.

## Decision 13 — Privileged Administration and Emergency Access

**Decision:** Privileged administrative access is separately governed and cannot bypass core tenant and domain integrity constraints.

Proposed design rules:

1. Platform administration, tenant administration, and organizational administration are distinct privilege categories.
2. A platform operator must not automatically receive unrestricted access to customer business data.
3. Support access to tenant data requires an explicit, authorized, purpose-limited mechanism.
4. Privileged access must be attributable to an individual or controlled service identity.
5. Privileged permissions should be time-limited where the operational purpose permits.
6. Sensitive administrative actions must be audited.
7. Emergency or break-glass access must require a documented reason and produce a security event.
8. Emergency access must be reviewed after use according to the applicable policy.
9. Emergency access does not authorize bypassing tenant isolation, referential integrity, physical connectivity rules, allocation consistency, or other non-overridable domain invariants.
10. Revocation of privileged access must take effect across relevant sessions and execution contexts according to the security policy.
11. The platform must distinguish the ability to administer authorization policies from the ability to inspect or modify customer domain data.
12. Break-glass access must be limited to a defined purpose, scope, and duration; it must generate immediate security evidence and require post-use review. Where immediate prior approval is impracticable, compensating review is mandatory.
13. Platform support access must be customer-authorized or governed by an explicit contractual and policy basis, with tenant visibility, attribution, and review; platform operation alone is not a blanket data-access grant.

**Consequences:** Operational support remains possible without creating an unrestricted universal administrator.

## Decision 14 — Authorization Governance and Immutable Security Invariants

**Decision:** Authorization policies are governed, versioned, and configurable within non-overridable security invariants.

Proposed design rules:

1. Tenant isolation is a core invariant, not a configurable business preference.
2. Deny-by-default is mandatory.
3. No user, organization, tenant administrator, service account, integration, or platform operator may bypass the core authorization boundary through ordinary configuration.
4. Authorization policies must have identifiable versions, ownership, approval status, and effective periods where required.
5. Changes to roles, permissions, scopes, inheritance, or policy rules must be attributable and auditable.
6. Policy changes must not silently rewrite the meaning of historical authorization decisions.
7. Permission reviews and privilege recertification must be supported by the governance model.
8. Stale memberships, expired delegations, revoked identities, and obsolete permissions must not remain effective merely because they were previously cached.
9. Authorization failures must not trigger insecure fallback behavior.
10. Security-sensitive policy changes must follow controlled approval and change-management procedures.
11. Policy evaluation must produce a deterministic decision for a defined subject, action, resource, and context under the applicable policy version.
12. Missing identity, tenant, ownership, or scope information must produce denial or an explicitly governed restricted state, never implicit unrestricted access.
13. The product must preserve the distinction between configurable authorization policy and immutable domain integrity.
14. A future implementation must demonstrate that every supported access channel enforces these invariants.
15. Policy administrators must not be able to approve their own high-impact policy changes where the applicable separation-of-duties policy requires independent approval.
16. Authorization policy rollback must be controlled and audited; rollback must not reactivate revoked identities, memberships, or delegations.
17. Security invariants must be tested independently of customer-configurable roles and policies.

**Consequences:** Customers can adapt authorization to their organizations without weakening the product's security foundation.

---

# 5. Cross-decision consistency rules

The fourteen decisions are governed by the following shared invariants. These rules are normative across all deployment profiles and apply to human and non-human actors:

| No. | Invariant | Architectural consequence |
|---|---|---|
| 1 | Tenant is not Organization | Organizational restructuring cannot redefine tenant isolation. |
| 2 | Authentication is not authorization | A verified identity does not imply tenant membership or resource access. |
| 3 | Membership is not unrestricted access | Access requires an applicable role, scope, and policy decision. |
| 4 | Client context is not trusted context | Tenant and organizational context must be validated server-side. |
| 5 | Role is not universal privilege | Resource scope and relevant attributes constrain permissions. |
| 6 | Organizational hierarchy is not automatic inheritance | Access inheritance requires explicit policy. |
| 7 | Machine identity is not human identity | Automated operations preserve machine and originating actor attribution. |
| 8 | UI visibility is not enforcement | Every protected operation requires server-side authorization. |
| 9 | Tenant isolation covers all data channels | Files, exports, search, caches, jobs, and integrations preserve scope. |
| 10 | Security audit is not business audit | Security attribution and domain history remain separate but linkable. |
| 11 | Administrator is not integrity override | Core domain invariants cannot be bypassed through privileges. |
| 12 | Missing context is not permission | Unknown or unresolved authorization inputs result in denial or restricted handling. |
| 13 | Tenant is not asset ownership | Tenant security scope does not replace the legal or operational ownership model in ADR-001. |
| 14 | Deployment profile is not physical architecture | Profiles define common security outcomes; deployment-specific mechanisms must demonstrate equivalent invariants. |
| 15 | Default inheritance is none | Parent organization, group, or resource relationships do not grant access without explicit policy. |
| 16 | Approval is not execution | Approval and execution authorities remain distinct where the workflow requires it. |
| 17 | Delegation cannot amplify authority | A delegate cannot exceed the delegator's effective scope or bypass separation of duties. |
| 18 | Machine execution remains attributable | Initiating human, delegated authority, and executing service identity remain distinguishable. |
| 19 | Asynchronous work is re-authorized | Queued work must validate relevant identity, membership, policy, and scope at execution time. |
| 20 | Privileged access is purpose-bound | Support and emergency access are scoped, attributable, time-limited where possible, and reviewed. |
| 21 | Policy history is preserved | Historical decisions retain the policy/version context under which they were made. |
| 22 | Security audit is protected evidence | Unauthorized audit alteration or deletion must be prevented or detectable. |
| 23 | Integrity is not configurable away | No role, policy, deployment profile, or administrator can bypass core domain invariants. |

## 6. Boundaries with preceding ADRs

### ADR-001 — Asset identity and lifecycle

ADR-001 remains authoritative for asset identity, external identifiers, ownership-scoped identifier uniqueness, and asset lifecycle.

ADR-005 determines the security context under which users and organizations may access or administer those assets.

An asset's owning organization is not automatically its tenant identity, and changing organizational responsibility must not silently change its immutable asset identity.

### ADR-002 — Physical network graph and route semantics

ADR-002 remains authoritative for physical graph and route semantics.

Sharing a route, segment, node, or containment relationship creates no authorization relationship.

### ADR-003 — Cable construction and physical connectivity

ADR-003 remains authoritative for cable construction, Fiber identity, endpoints, splices, terminations, connector mating, and physical continuity.

Authorization may restrict who can inspect or modify these relationships, but it cannot redefine their physical semantics.

### ADR-004 — Logical circuits, allocation and capacity

ADR-004 remains authoritative for logical circuits, services, allocation, capacity, protection, operational lifecycle, change impact, and business traceability.

ADR-005 supplies the security and actor context for the actions governed by ADR-004.

Allocation permission does not override allocation integrity; approval permission does not prove technical readiness; and privileged administration does not authorize invalid resource assignments.

---

# 7. Standards and authoritative references

The following references inform the architecture. Their scopes must not be overstated: they do not prescribe AVERGEO's exact entity model, role catalogue, tenant hierarchy, or database schema.

### 7.1 Information security management

**ISO/IEC 27001:2022 — Information security management systems — Requirements**

Provides requirements for establishing, implementing, maintaining, and continually improving an information security management system based on risk management.

Relevance:
- Information security governance.
- Risk-based security controls.
- Confidentiality, integrity, and availability.
- Organizational responsibility and continual improvement.

Reference: https://www.iso.org/standard/27001

### 7.2 Attribute-based access control

**NIST SP 800-162 — Guide to Attribute Based Access Control (ABAC) Definition and Considerations**

Defines ABAC through evaluation of attributes associated with the subject, object, requested operation, and relevant environment conditions against policies and rules.

Relevance:
- Hybrid RBAC/ABAC authorization.
- Context-sensitive decisions.
- Resource and subject attributes.
- Policy-driven authorization.

Reference: https://csrc.nist.gov/pubs/sp/800/162/upd2/final

### 7.3 Cloud access control

**NIST SP 800-210 — General Access Control Guidance for Cloud Systems**

Provides access-control guidance across IaaS, PaaS, and SaaS service models.

Relevance:
- Cloud access-control responsibilities.
- Service-model-specific controls.
- Hierarchical access-control considerations.

Reference: https://csrc.nist.gov/pubs/sp/800/210/final

### 7.4 Security and privacy controls

**NIST SP 800-53 Rev. 5 — Security and Privacy Controls for Information Systems and Organizations**

Relevant control families include:
- Access Control (AC).
- Identification and Authentication (IA).
- Audit and Accountability (AU).
- Assessment, Authorization and Monitoring (CA).
- System and Communications Protection (SC).
- System and Information Integrity (SI).

Reference: https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final

**Currency note:** NIST published Release 5.2.0 in August 2025, including selected control and discussion updates to the Rev. 5 catalog. The reference is to the Rev. 5 control family baseline; implementation mapping should consult the current 5.2.0 materials rather than treating the 2020 text as the latest unchanged release.

### 7.5 Identity provisioning and interoperability

**IETF RFC 7643 — System for Cross-domain Identity Management: Core Schema**

Defines a platform-neutral schema and extension model for exchanging user and group identity information.

Reference: https://www.rfc-editor.org/rfc/rfc7643

**IETF RFC 7644 — System for Cross-domain Identity Management: Protocol**

Defines the SCIM protocol for identity provisioning and management across administrative domains.

Important limitation: SCIM does not define a universal multi-tenancy scheme or prescribe how tenants must be identified and isolated. RFC 7643 and RFC 7644 have subsequent updates, including RFC 9865 and RFC 9967; any SCIM implementation must consult the current updated specifications applicable to the features it adopts.

References:
- https://www.rfc-editor.org/rfc/rfc7644
- https://www.rfc-editor.org/rfc/rfc9865
- https://www.rfc-editor.org/rfc/rfc9967

### 7.6 Modern OAuth security

**IETF RFC 9700 — Best Current Practice for OAuth 2.0 Security (BCP 240)**

Provides current security recommendations for OAuth 2.0 deployments, including authorization-code protection and mitigation of token-related threats.

Relevance:
- Secure external authentication and authorization integrations.
- Token protection.
- Modern OAuth security practices.

Reference: https://www.rfc-editor.org/rfc/rfc9700

### 7.7 Authorization enforcement

**OWASP Authorization Cheat Sheet**

Provides practical security guidance including:
- Deny by default.
- Validate permissions on every request.
- Least privilege.
- Review of permissions and privilege creep.

Reference: https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html

### Standards interpretation

The references support security principles and interoperability practices. They do not mandate:

- AVERGEO's Tenant or Organization entities.
- The exact relationship between users and tenants.
- The proposed role and permission vocabulary.
- A specific RBAC/ABAC combination.
- A universal multi-tenant database structure.
- The exact audit-event schema.
- A specific authentication provider or authorization engine.

Those are explicit AVERGEO architectural decisions.

---

# 8. Required future validation scenarios

The following scenarios are the accepted future validation baseline for ADR-005. They remain requirements for later implementation evidence, not executed tests and not evidence of runtime security.

| ID | Scenario | Expected outcome |
|---|---|---|
| SEC-001 | User attempts to access a tenant without membership | Denied |
| SEC-002 | User changes tenant identifier in a request | No unauthorized tenant access |
| SEC-003 | User belongs to two tenants with different roles | Permissions remain tenant-specific |
| SEC-004 | User accesses a sibling organization without an applicable scope | Denied |
| SEC-005 | Parent organization access inheritance is disabled | Child resources remain inaccessible |
| SEC-006 | User has Read permission but attempts Export | Denied |
| SEC-007 | User has Update permission but attempts Approval | Denied |
| SEC-008 | Revoked membership is used through an old session or token | Access rejected according to revocation policy |
| SEC-009 | Service account attempts an operation outside its assigned scope | Denied |
| SEC-010 | Background job executes after originating authorization is revoked | Revalidated or rejected |
| SEC-011 | Search, file, cache, and export operations attempt cross-tenant access | Isolation preserved |
| SEC-012 | User attempts to access an asset through a shared route or duct relationship | No implicit authorization |
| SEC-013 | Delegated administrator attempts to exceed the delegator's scope | Denied |
| SEC-014 | Same actor attempts incompatible approval and execution roles | Rejected where separation of duties applies |
| SEC-015 | Platform operator requests customer data without approved support access | Denied |
| SEC-016 | Emergency access is activated | Reason, actor, scope, and subsequent review recorded |
| SEC-017 | Security policy is changed | Version and responsible actor recorded |
| SEC-018 | Unauthorized operation is rejected | No partial authoritative domain change |
| SEC-019 | Machine identity performs an operation on behalf of a human | Both identities remain distinguishable |
| SEC-020 | Tenant is suspended | Access is restricted without erasing required historical records |
| SEC-021 | Identity provider becomes unavailable | No insecure fallback or implicit access |
| SEC-022 | Tenant ownership or organizational responsibility changes | Authorization is reassessed without rewriting historical identity |

## 9. Future implementation evidence requirements

Before ADR-005 can be considered validated at implementation level, the future implementation must demonstrate:

1. Cross-tenant read, write, search, export, file, and background-job isolation.
2. Pro single-tenant behavior under the same logical security model.
3. Enterprise organizational and delegated-scope enforcement.
4. Cloud multi-tenant isolation.
5. Correct resolution and validation of tenant context.
6. RBAC/ABAC decisions with explainable outcomes.
7. Deny-by-default behavior for unknown or missing context.
8. Revocation and expiration behavior.
9. Service-account attribution and least privilege.
10. Security audit integrity and historical reconstruction.
11. Separation of security audit from business/domain audit.
12. Rejection of unauthorized operations without partial data changes.
13. Evidence that privileged users cannot bypass core domain invariants.
14. Consistent enforcement across all supported access channels.

Execution must use synthetic test identities, tenants, organizations, resources, and operations.

A successful conceptual review must never be represented as a successful runtime security test.

## 10. Explicit non-goals

This ADR does not:

- Select PostgreSQL Row-Level Security or another database isolation mechanism.
- Select an identity provider or authentication server.
- Mandate OAuth, OpenID Connect, SAML, or local authentication as the only supported method.
- Select a particular authorization framework or policy engine.
- Define a complete production role catalogue.
- Define the final database schema or ORM entities.
- Define the final API endpoints or token format.
- Select encryption, secrets-management, or key-management products.
- Define all legal retention periods or jurisdiction-specific privacy obligations.
- Authorize implementation, database creation, migrations, or runtime tests.
- Replace ADR-006's broader temporal-history and provenance decisions.

---

# 11. Consequences and trade-offs

### Positive consequences

- One security architecture supports all product editions.
- Tenant isolation is independent of organizational complexity.
- Users can work across multiple tenants without mixing permissions.
- Enterprise organizational structures can evolve without changing tenant identity.
- Fine-grained authorization is possible without an unmanageable number of fixed roles.
- Machine and human activity remain distinguishable.
- Privileged administration is controlled and auditable.
- Security enforcement covers APIs, files, exports, background work, and integrations.
- Future persistence and deployment choices remain open.

### Trade-offs

- A hybrid authorization model requires disciplined policy governance.
- Explicit scopes and memberships introduce additional domain relationships.
- Cross-tenant collaboration requires carefully governed sharing mechanisms.
- Audit integrity and retention require operational planning.
- Security context must be propagated consistently across asynchronous operations.
- Enterprise flexibility increases the need for clear administrative boundaries.

These trade-offs are accepted as necessary for a product intended for professional and enterprise network-management environments.

---

# 12. Approval record

**Approved architectural direction:** Option A — one unified tenant-aware identity and authorization model, with deployment-specific isolation profiles.

**Decision count:** 14.

**Architectural decision approval:** D1–D14 approved by the product owner at the architectural-design level on 2026-11-29, following the review and standing approval instruction in this conversation.

**Implementation authorization:** Not granted by this approval.

**Implementation authorization:** Not granted by this ADR.

**Database/schema design:** Deferred.

**Runtime validation:** Deferred.

**ADR status:** Accepted at the architectural-design level — D1–D14 approved; implementation validation deferred.

**Closure condition:** Architectural review is complete for D1–D14 and the cross-decision invariants. Any material change to these decisions requires a new recorded review. Implementation, schema design, and runtime validation remain separate future gates.

---

## 13. Decision summary

| No. | Decision | Approved outcome |
|---|---|---|
| 1 | Tenant identity | Independent security boundary |
| 2 | Deployment isolation | One model, deployment-specific isolation |
| 3 | Organization | Independent hierarchy inside a tenant |
| 4 | Identity and membership | Separate identity, principal, and membership |
| 5 | Authentication context | Trusted server-side resolution |
| 6 | Authorization model | Hybrid RBAC + ABAC |
| 7 | Resource scope | Explicit scope and governed inheritance |
| 8 | Permission semantics | Typed actions and protected operations |
| 9 | Delegation and approval | Explicit delegation and separation of duties |
| 10 | Machine identities | Independent identities and least privilege |
| 11 | Security context propagation | Consistent enforcement across all channels |
| 12 | Security audit | Independent, attributable security records |
| 13 | Privileged administration | Controlled and time-limited where applicable |
| 14 | Authorization governance | Versioned policies and immutable security invariants |

**Final architectural principle:**

AVERGEO Fiber must provide one coherent security model in which every operation is attributable to a verified subject, evaluated within a trusted tenant and organizational context, authorized against an explicit resource scope, and recorded according to its security and domain significance. No deployment profile, administrator, integration, or configuration may bypass the core isolation and integrity invariants.
