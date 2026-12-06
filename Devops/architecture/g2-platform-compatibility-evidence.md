# AVERGEO Fiber — G2 Platform Compatibility Evidence Register

**Record ID:** G2-PLATFORM-EVIDENCE-001  
**Version:** 0.1.0  
**Review date:** 2026-12-06  
**Status:** Upstream evidence captured; AVERGEO compatibility NOT validated  
**Authority:** Platform/Operations with Architecture review  
**Target profile:** Customer-controlled On-Premises, per G2-PO-DEC-001  
**Boundary:** Evidence register and candidate selection only. No installation, extension activation, benchmark, migration, restore drill or runtime test was performed.

## 1. Important update to the prior planning target

The earlier ADR-012 planning note referenced PostgreSQL 18 with compatible PostGIS 3.7.x. Upstream has since released PostgreSQL 19 (2026-11-19), and PostGIS 3.7.0 (2026-10-30) documents support for PostgreSQL 14–19. The PostGIS Windows installer listing also includes PostgreSQL 19 with PostGIS 3.7.0.

Therefore PostgreSQL 18 must no longer be treated as the only current planning candidate. PostgreSQL 19 + PostGIS 3.7.0 is now a leading G3 evaluation candidate; PostgreSQL 18 + PostGIS 3.7.0 remains a fallback candidate where customer OS/package support or ecosystem dependencies justify it. Neither combination is an AVERGEO-supported platform until the complete application/dependency/migration/backup/restore/security validation matrix passes.

## 2. Upstream evidence snapshot

| Component | Official upstream evidence checked 2026-12-06 | Planning interpretation | AVERGEO status |
|---|---|---|---|
| PostgreSQL | PostgreSQL 19 release announced 2026-11-19; upstream versioning policy publishes per-major support windows and minor releases | Evaluate PostgreSQL 19 first; retain PostgreSQL 18 as a candidate where packaging or ecosystem support requires it | Not installed or validated |
| PostGIS | PostGIS 3.7.0 release 2026-10-30; requirements state PostgreSQL 14–19, GEOS 3.10+, PROJ 6.1+, libgmp | PostGIS 3.7.0 is the current candidate line for PostgreSQL 18/19 evaluation | Not installed or validated |
| PostGIS Windows bundles | Official installer listing includes PostgreSQL 19, 18, 17 and 16 with PostGIS 3.7.0; listing notes a 2026-11-28 rerelease | Useful packaging evidence for Windows, not a complete cross-platform support guarantee | Installer not tested |
| GEOS | PostGIS 3.7.0 requires GEOS 3.10+; GEOS 3.15+ enables additional functions | Pin exact GEOS package per platform and test only required functions | Not validated |
| PROJ | PostGIS 3.7.0 requires PROJ 6.1+ | Record database/application PROJ versions, grid packages, network policy and reproducible operation resources | Not validated |
| pgRouting | Optional under ADR-012; Windows bundle listing mentions pgRouting 4.0.3 | Keep optional; enable only after a concrete routing requirement and independent compatibility/security review | Not selected |
| Application runtime / OS / CPU | No AVERGEO matrix exists yet | G3 must choose supported OS editions, architectures, runtimes and package channels | Not defined |
| Backup/restore and upgrades | Upstream compatibility alone does not prove application-level recoverability | Validate database, PostGIS extension, application schema, evidence storage and version transitions together | Not tested |

## 3. Candidate matrix for G3

| Candidate | Upstream compatibility evidence | Why evaluate | Required qualification |
|---|---|---|---|
| PostgreSQL 19 + PostGIS 3.7.0 | PostGIS upstream lists PostgreSQL 14–19; official Windows bundle lists PG19/PostGIS 3.7.0 | Newest major line; current upstream candidate | OS/package availability, application driver/ORM, extensions, migrations, restore, security and representative workload |
| PostgreSQL 18 + PostGIS 3.7.0 | Official Windows bundle lists PG18/PostGIS 3.7.0; PostGIS range includes PG18 | Conservative alternate for ecosystem/package constraints | Same full qualification; do not assume compatibility from bundle alone |
| PostgreSQL 17 + compatible PostGIS | Upstream PostGIS range includes PG17; Windows bundle lists PG17/PostGIS 3.7.0 | Compatibility fallback if customer environment requires it | Lifecycle review and full qualification; avoid expanding supported matrix without demand |

**Selection rule:** G3 should prefer the smallest support matrix that satisfies the target customer profile and has reproducible package, upgrade, restore and security evidence. Supporting multiple major versions creates a permanent test and maintenance obligation; do not declare all candidates supported by default.

## 4. Required evidence before an AVERGEO support claim

For every selected OS/CPU/package combination, capture:

1. Exact PostgreSQL major/minor, PostGIS version and extension inventory.
2. Exact GEOS, PROJ, GDAL (only if required), libxml2, libjson-c, libgmp and other transitive native dependencies.
3. Package source, signature/checksum verification, build provenance, licence and redistribution obligations.
4. Supported OS editions, CPU architecture, filesystem and service-account assumptions.
5. Installation, extension activation, configuration and upgrade instructions.
6. Application driver/runtime compatibility and connection/security configuration.
7. Schema migration forward path, failure handling and recovery/rollback limitations.
8. Backup scope across database, evidence binaries, configuration, secrets/keys and external references.
9. Restore to a clean environment, integrity checks, extension compatibility and historical-data verification.
10. Security advisory monitoring, patch windows, end-of-support policy and customer notification.
11. Representative workload envelope and performance evidence, with hardware/configuration recorded.
12. Offline package availability and dependency provenance for the selected customer-controlled deployment profile.

## 5. Standards and interoperability evidence

- OGC GeoPackage Encoding Standard 1.4.0 is the preferred portable geospatial exchange candidate. Its compliance rules do not guarantee preservation of every AVERGEO domain concept; mappings and loss reports are required.
- OGC Features and Geometries JSON (JSON-FG) — Part 1: Core, v1.0.0 (OGC 21-045r1), released 2026-05-21 — extends GeoJSON with declared CRS, temporal characteristics and conformance metadata. Evaluate only where API exchange needs justify it.
- OGC API Features should be considered for interoperable feature access, with explicit CRS and filtering semantics; exact parts and versions must be selected in G3.
- ISO 19111 governs referencing by coordinates; ISO 19157-1 provides a quality framework. Neither establishes one universal CRS or positional-accuracy threshold for all customers.

No OGC/ISO conformance claim is made by naming these standards.

## 6. Official source register

- PostgreSQL release announcement: https://www.postgresql.org/about/news/postgresql-19-released-3449/
- PostgreSQL versioning policy: https://www.postgresql.org/support/versioning/
- PostGIS 3.7.0 release: https://postgis.net/2026/10/PostGIS-3.7.0/
- PostGIS 3.7.0 release notes: https://postgis.net/docs/release_notes.html
- PostGIS Windows released versions: https://postgis.net/documentation/getting_started/install_windows/released_versions/
- OGC GeoPackage Standard: https://www.ogc.org/standards/geopackage/
- OGC JSON-FG announcement: https://www.ogc.org/announcement/ogc-releases-the-features-and-geometries-json-json-fg-standard/

**Current disposition:** upstream facts materially update the old planning assumption and justify evaluating PostgreSQL 19 + PostGIS 3.7.0 first. This is not an AVERGEO compatibility result. G3 must perform the authorized reproducible qualification before any supported-platform statement.
