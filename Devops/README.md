# AVERGEO Fiber — DevOps & Technical Planning

This directory contains the project's technical foundation and execution-planning documents.

## Scope

- Product and platform technical strategy
- Architecture principles and system boundaries
- Development, branching, CI/CD, and release workflows
- Infrastructure, deployment, observability, security, backup, and disaster recovery planning
- Product-edition strategy (e.g. Pro and Enterprise) and deployment models (On-Premises, Cloud SaaS, Dedicated / Private Cloud)
- Phased implementation roadmap and acceptance criteria

## Documentation rules

- Treat the original reference study as a source document; do not modify it.
- Distinguish documented requirements, proposed design decisions, and implemented/verified capabilities.
- Record assumptions, trade-offs, dependencies, and open decisions explicitly.
- Keep customer-specific requirements separate from the reusable product core.
- Make changes through reviewed commits on the dedicated foundation branch.

## Status

The initial architecture and product-planning baseline is documented on `foundation/technical-baseline` and proposed for review through PR #1. ADR-001 is partially approved; ADR-002, ADR-003, and ADR-004 are accepted at design level with implementation validation deferred; ADR-005 remains proposed pending explicit product-owner approval. This baseline contains documentation only: no product code, database schema, migrations, or runtime tests are claimed.
