# GIS Data Review Workspace

Purpose: temporary analysis area for source GIS schemas and SQL dumps before any reusable concepts are promoted into AVERGEO Fiber.

## Input
Place the source file `data_gis_complet.sql` here for review.

## Review rules
- Treat the source as Algeria-specific and customer/context-specific until proven otherwise.
- Extract only generic, reusable domain concepts, entity relationships, topology patterns, validation rules, and useful GIS structures.
- Exclude Algerian administrative classifications, local codes, laws, coordinate-system assumptions, customer names, operational records, credentials, personal data, and other jurisdiction-specific content from the product core.
- Preserve useful local concepts only as optional reference examples or configurable extensions, never as hard-coded global defaults.
- Do not copy source tables wholesale into the canonical product model.
- Separate findings into: reusable core, configurable reference data, optional extensions, and excluded/local-only material.
- Record provenance and licensing/redistribution concerns before reusing any source content.

## Security and repository handling
The original SQL may contain sensitive, proprietary, or licensed data. Do not publish or commit the raw dump to a public repository until it has been inspected and explicitly cleared for that purpose. It can instead be supplied privately for analysis.

## Output
The review should produce a concise mapping to the AVERGEO Fiber canonical domain model, with recommendations and exclusions. No production schema or application code is generated from this source without a separate decision.
