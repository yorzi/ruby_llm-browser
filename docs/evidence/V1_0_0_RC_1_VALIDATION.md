# 1.0.0.rc.1 Local Release Validation

2026-10-21, Asia/Shanghai. The owner asked for a 1.0 audit and preparation of the
1.0.0.rc.1 release. This note records local checks of the prepared working tree. It
is not a publication record: no tag was created or pushed, and nothing was published.

## Scope

The candidate freezes the offline public API and ships fixes from the 1.0 audit:

| Commit | Change |
| --- | --- |
| `b7f4304` | Duplicate Rails job deliveries attach without fencing the delivery that claimed the row |
| `13445f5` | WHATWG numeric-host classification; `verify_dns: false` honored |
| `9c4ed26` | URL provenance strips userinfo and keeps query encoding |
| `abdae31` | Act approval resolver reads symbol-keyed arguments |
| `a3f308b` | Approval consumption tidy-up, no behavior change |
| `23040a9` | Release workflow marks candidate tags as GitHub prereleases |

Each behavior fix landed with a regression test that failed before the change. The
roadmap now records the owner's decision to cut this candidate before the live
milestone and pilots. Those remain required for 1.0.0.

## Completed Checks

All local Ruby checks use Ruby 3.3.5 on arm64 macOS. Database suites run sequentially.

| Check | Result |
| --- | --- |
| `bin/check --browser --package`, RubyLLM 2.1.1 / Rails 8.1.4 | 389 examples, 0 failures |
| RubyLLM 2.0.0 / Rails 8.1.4 | 389 examples, 0 failures |
| RubyLLM 2.0.0 / Rails 8.0.5.1 | 389 examples, 0 failures |
| RuboCop | 115 files, no offenses |
| Plain Ruby, Rails adapter, durable Rails result examples | Passed |
| Offline Chrome workflows and network controls | 8 examples, 0 failures |
| Pinned Stagehand 3.21.0 fixture runner | 22 examples, 0 failures |
| Released metadata check | `RELEASE_METADATA_PASS version=1.0.0.rc.1 files=95` |
| Clean core and optional Rails installation | `CORE_PACKAGE_PASS`, `RAILS_PACKAGE_PASS`, including generator migration and separate-worker result retrieval |
| Refreshed lockfile audit and activated core-runtime audit | No known vulnerabilities; ruby-advisory-db `5fd86bbd406995ea4ed2df84651b209e28072031`, 1,266 advisories |
| Documentation build | Stable v0.4.4 at `/` plus the working tree at `/next/` |
| `python3 scripts/check_docs_site.py` | 8,061 local links, 0 broken; evidence excluded |
| Project docs rules | 22 guides, 0 errors; 11 warnings for legacy pointers, historical evidence, and the expected pre-tag version mismatch |

Desktop and mobile workbench screenshots, including the redirected final-URL canary,
were inspected. Canary receipts remain `qualified: false`.

The locally built package tested in isolation has SHA-256:

`c3cd860e896d0c886525c5fa8a6cb59a9db88677959f170b822c65548562ee6c`

The release workflow rebuilds the archive, so this checksum is not a claim about the
public artifact. Publication verification must compare the actual GitHub and RubyGems
downloads and install that public artifact separately.

Ignored logs and browser artifacts:

- `tmp/release-1.0.0.rc.1/local-check.log`
- `tmp/release-1.0.0.rc.1/local-stagehand.log`
- `tmp/release-1.0.0.rc.1/docs-build.log`
- `tmp/browser/20261021T112337-72739/`
- `tmp/local-stagehand/20261021T112512-75125/`

## Remaining Before Publication

- Push the release commit to `main` and confirm remote CI on the exact commit.
- Create and push tag `v1.0.0.rc.1`; the workflow publishes a GitHub prerelease.
- Verify the public RubyGems artifact, its clean installation, and `/next/` docs.

## Boundaries

No real Stagehand server, provider session, model request, or billable browser
operation ran. These checks do not qualify network isolation, connection-time DNS/IP
enforcement, server compatibility, expiry, teardown, lost-start recovery, or billing.
PostgreSQL was not exercised. The candidate is offline-only and does not meet the
1.0.0 acceptance criteria for a supported live deployment or the pilot workflows.
