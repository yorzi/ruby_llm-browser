# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project aims to
follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Freeze the public API for the 1.0 series: tool constructors and the tool factory,
  result fields, statuses, error codes, backend and store contracts, and the Rails
  schema, job, reaper, and result delivery hooks. `StagehandBackend` and `Act` remain
  experimental. Live support and the pilot workflows remain open before 1.0.0.

### Fixed

- Accept only the literal `true` as a confirmed cleanup result in the Engine and
  Rails reaper. SDK acknowledgements and other truthy values retain cleanup state
  and concurrency quota.
- Copy and freeze session identity, URL and timestamp; serialize local start times
  without mutating the supplied or stored time.
- Reject wrong-name, wrong-version and corrupt gem archives before install
  verification, confirm the activated candidate version, and audit the optional
  installed Rails runtime as well as the core runtime.
- Require patched Crass and ERB in development/test bundles, and install patched
  ERB explicitly for isolated Rails verification instead of accepting an old default gem.
- A duplicate `Rails::OperationJob` delivery that read a reserved row before the
  first delivery claimed it no longer bumps the fence. It now returns `:attached`
  instead of raising, and the first delivery keeps its lease and delivers its result.
- `UrlGuard` follows the WHATWG URL rule for numeric hosts. Hostnames such as `123.de`
  or `a1.be` are no longer rejected as ambiguous IP literals, and zero-padded or
  out-of-range dotted quads such as `010.0.0.1` are now rejected.
- `Policy.new(verify_dns: false)` now skips hostname resolution as documented. It was
  previously ignored. Non-boolean values raise `InvalidInput`.
- `Redactor.url` now removes userinfo; `URI#userinfo = nil` had silently kept it. It
  also keeps non-secret query parameters exactly as encoded, so `final_url` matches the
  page that was read, and it redacts secret-named values after `;` separators.
- The `Act` approval resolver accepts symbol-keyed tool call arguments. A host-built
  `RubyLLM::ToolCall` with `approval_id:` was previously denied.
- Match hosts case-insensitively in `UrlGuard#host_allowed?` and require nonempty
  subdomain labels for wildcard entries.
- Test against RubyLLM 2.2.3 in CI. The Act integration
  spec no longer calls `Chat#awaiting_approval?`, which RubyLLM 2.2 removed.

## [0.4.4] - 2026-10-21

### Added

- Pinned local Stagehand SDK feasibility contracts and `bin/check-local-stagehand`.
  The runner starts no Stagehand server and makes no model or provider call.
- Opt-in workbench network canaries for redirects, fetch, images, scripts, frames,
  popups, Worker fetch, and WebSocket upgrade requests. Chrome tests calibrate
  unrestricted and partial-denial controls, retain screenshots and request receipts,
  and run in offline browser CI. They do not qualify deployment isolation.

### Fixed

- Require an explicit local Stagehand executable matching `server_binary_sha256`
  before reporting a binary pin or constructing a local SDK client. Version labels
  alone can select stale cached binaries or trigger downloads in Stagehand 3.21.0.
  Doctor rechecks the executable without starting it; live support remains disabled.
- Set the gem's `documentation_uri` to the hosted documentation site so RubyGems
  displays its documentation link after the next release.

## [0.3.0] - 2026-10-19

### Added

- Opt-in `Rails.result_delivery` receives a sanitized `Result` and its operation
  after execution and cleanup. Hosts own persistence, authorization and recovery.
- `Rails::ResultDeliveryError` reports failed delivery with retained in-process
  operation/result objects. Callback errors do not leak through exception causes.
- A runnable host-owned SQLite result store and separate-process Active Job example,
  with scoped reads, idempotent writes, failure recovery and worker-crash tests.
- Upgrade coverage against the frozen 0.2.0 migration with existing records retained.

### Fixed

- Copy and freeze `Result` identity and error strings so constructor-input mutation
  cannot alter a retained result. Mutating these result attributes raises `FrozenError`.
- Suppress result delivery from cancelled or fenced workers. A delivery failure
  preserves session state; duplicate jobs never repeat browser work or delivery.

## [0.2.0] - 2026-10-19

### Added

- `RubyLLM::Browser.tools(context:, schema:)` builds fresh Inspect and Extract
  instances for `chat.with_tools(*tools)`. It never includes Act or dispatches work.
- Agent validation commands, an offline development workbench, and desktop/mobile
  Chrome workflows with fixture screenshots. Browser libraries are development-only.

### Changed

- Doctor reports `mode: :offline`, `:live`, or `:unconfigured`. FakeBackend checks
  skip Stagehand SDK and provider environment checks. Custom backends no longer
  receive unrelated Stagehand credential warnings. Stagehand remains blocked.

## [0.1.0] - 2026-10-18

### Fixed

- Atomic start claims, actor quota locking, payload-bound idempotency, exact fence/state
  checks, cancellation quota retention, and cleanup after post-start persistence errors.
- Reaper fencing before cleanup and recovery of known sessions without a correlation API.
- Host/operation output ceilings, UTF-8/escaped-JSON bounds, retained byte accounting,
  malformed schema handling, and provider extraction schema validation.
- Defensive policy/approval/schema copies, safer progress/errors/provenance, and suppressed
  Active Job argument logging.
- Real-clock durable timestamp round-trips and effective process budget/result defaults.
- Stagehand response validation, explicit disabled self-healing/CAPTCHA solving/recording,
  environment-drift rejection, remaining-time timeouts, and no guessed final URL.
- Rails install generator namespace, README API errors, shipped documentation/examples,
  and RubyLLM 2.0/2.1 public-API compatibility tests.

### Security

- Require patched CGI, DNS resolver, URI and zlib versions instead of accepting old
  vulnerable default gems on a clean Ruby installation.
- The first-release scope is offline read-only. Stagehand remains unsupported until
  provider egress and confirmed cleanup are qualified; no live calls were made. Full live
  Act is deferred to a later version, while offline Act simulation remains available.
- See `docs/RELEASE_AUDIT.md` for findings, mitigations and residual limits.

The first implementation milestone. Everything below is proven offline against the fake
backend and an in-memory SQLite database; **no live browser provider call has been run**,
and mocked tests never establish remote egress isolation, TTL or billing limits.

### Added

- Plain-Ruby Gem core (`require "ruby_llm/browser"`) with a manual require chain, no Rails
  and no provider credentials loaded on require.
- Read-only `RubyLLM::Browser::Inspect` and `Extract` tools; `Extract` takes a
  host-pinned schema instead of a model-supplied one.
- Simulation-only `RubyLLM::Browser::Act` (never registered by default) with a read-only RubyLLM
  approval resolver and an atomic, digest-bound, single-use approval consumed in `execute`.
- Source policy: URL normalization with userinfo/scheme/port and ambiguous-IP rejection,
  allowlist matching, and fail-closed egress qualification that returns
  `UNSUPPORTED_SECURITY_CAPABILITY` before any session when a backend cannot prove
  browser-side egress isolation.
- Durable operation lifecycle (`reserved → starting → active → closing → closed`, plus
  `unknown` / `cleanup_pending` / `cancelled`), fencing and per-actor concurrency budgets,
  with in-memory and ActiveRecord stores.
- Official Stagehand Ruby SDK adapter (loaded lazily) that passes every client argument
  explicitly, sets `max_retries: 0` on effectful calls, drops `cdp_url`, and reports honest
  capabilities.
- Bounded, sanitized `Result` with provenance, plus a redactor that strips secrets,
  cookies and DevTools URLs.
- Read-only preflight `Doctor`.
- Optional Rails 8 adapter (`require "ruby_llm/browser/rails"`): ActiveRecord operation and
  approval stores, a scoped Active Job with fence/cancel handling, a cleanup reaper, a
  canonical schema module and an install generator with migration.
- Offline examples, documentation and an FR evidence ledger (`docs/WORK.md`).
