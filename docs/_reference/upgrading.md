---
layout: default
title: Upgrading
nav_order: 2
description: Upgrade from 0.4.4 to the 1.0.0.rc.1 release candidate and review the behavior that changed.
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

- How to install the release candidate.
- Which URL and provenance behavior changed.
- How duplicate Rails job deliveries now behave.

## Upgrade from 0.4.4

The candidate is not published yet. Test a local checkout before changing an application.
After publication, pin the candidate in your Gemfile and bundle:

```ruby
gem "ruby_llm-browser", "1.0.0.rc.1"
```

```sh
bundle update ruby_llm-browser
```

This release adds no runtime dependency or gem-managed database migration. Preserve
all operation, approval, and actor-lock rows. Do not rerun the install generator on
an existing installation.

## Check Numeric Hosts

A browser reads a host whose last label is a number as an IPv4 address.
`UrlGuard` now applies the same rule:

```ruby
policy.authorize_destination!("https://123.de/")     # allowed if listed
policy.authorize_destination!("http://010.0.0.1/")   # raises InvalidInput
```

Hostnames such as `123.de` and `a1.be` were refused in 0.4.4. They are now ordinary
hostnames. Zero-padded or out-of-range dotted quads now raise `INVALID_INPUT`. Write
IP allowlist entries in canonical dotted decimal. The internal `NUMERIC_HOST` and
`HEXY_HOST` constants are removed.

## Review verify_dns

`Policy.new(verify_dns: false)` had no effect in 0.4.4. It now skips hostname
resolution. IP literals are still range-checked. Remove the option unless browser-side
egress enforces connection-time address checks. Values other than `true` or `false`
now raise `INVALID_INPUT`.

## Compare final_url Values

`Result#final_url` and locator URLs now keep non-secret query parameters exactly as
encoded. In 0.4.4, `?q=a%20b` became `?q=a+b` and `;` separators were percent-encoded.
Secret-named values are still replaced with `%5BREDACTED%5D`, now also after `;`.
Userinfo is removed. If you stored 0.4.4 provenance URLs, normalize before comparing.

## Expect Attached Duplicate Jobs

`Rails::OperationJob` no longer bumps the operation fence when a delivery starts.
The engine's atomic reserved-to-starting claim decides which delivery runs. A
duplicate that loses the claim returns `:attached` instead of raising `InvalidInput`,
and the running delivery keeps its result. Cancellation and the reaper still fence
workers. Operation summaries no longer show a fence increment for a normal run.

## Confirm Cleanup Explicitly

If you implement a custom backend, return the literal `true` from `end_session` only
after confirming termination of that session. A truthy SDK response or an
acknowledgement such as `{ success: true }` now leaves the operation `cleanup_pending`
and retains its quota. The Engine and Rails reaper enforce the same rule. Returning
`false` or `nil` continues to mean unconfirmed cleanup.

Session ID, URL and start time are now copied and frozen. Replace mutations such as
`session.url.replace(next_url)` with `session.with_url(next_url)`. Session serialization
does not modify the original timestamp or its timezone.

## Audit Rails Host Dependencies

If your host uses Rails sanitization, update `crass` to at least 1.0.8 and refresh its
dependency audit. The upstream [security advisory](https://github.com/rgrove/crass/security/advisories/GHSA-pq4g-8rxf-4g29)
describes the affected CSS tokenization. The development bundles require the patched
version. This optional Rails dependency is not added to the gem's core runtime.

Also audit the ERB version actually loaded by your Rails host. An older Ruby can
satisfy dependencies with its vulnerable default ERB even when the development
lockfile is clean. Use a patched version from the
[Ruby ERB advisory](https://www.ruby-lang.org/en/news/2026/04/21/erb-cve-2026-41316/).
The isolated Rails package verifier installs ERB 6.0.7 explicitly and audits the
activated Rails inventory, as well as the core inventory.

## Earlier Versions

For upgrades from 0.3.0, first read the
[0.4.4 upgrading guide](https://github.com/yorzi/ruby_llm-browser/blob/v0.4.4/docs/_reference/upgrading.md)
for local executable identity. For older versions, follow the
[0.3.0](https://github.com/yorzi/ruby_llm-browser/blob/v0.3.0/docs/_reference/upgrading.md) and
[0.2.0](https://github.com/yorzi/ruby_llm-browser/blob/v0.2.0/docs/_reference/upgrading.md)
guides in order. Preserve operation data and use additive migrations where required.

## Next Steps

- Read [What's New in 1.0]({% link _getting_started/whats-new-in-1-0.md %}).
- Review [release history]({% link _reference/release-history.md %}).
