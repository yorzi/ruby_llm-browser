---
layout: default
title: Upgrading
nav_order: 2
description: Upgrade from 0.4.4 to the 0.5 series and review changes to URL policy, Rails jobs, and backend cleanup.
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

- How to try the new version.
- Which URL and provenance behavior changed.
- How duplicate Rails job deliveries now behave.

## Upgrade from 0.4.4

{% if site.docs_unreleased %}To try the unpublished candidate, point your Gemfile at a local checkout of this repository. Adjust the path for your application.

```ruby
gem "ruby_llm-browser", path: "../ruby_llm-browser"
```
{% else %}Update your Gemfile to use this release.

```ruby
gem "ruby_llm-browser", "~> {{ site.version }}"
```
{% endif %}

```sh
bundle update ruby_llm-browser
```

This release adds no runtime dependency or gem-managed database migration. Preserve
all operation, approval, and actor-lock rows. Do not rerun the install generator on
an existing installation.

## Check Host Patterns

`UrlGuard#host_allowed?` now ignores case for exact names and wildcard suffixes. A pattern such as `*.example.org` accepts `A.B.Example.ORG`. It rejects `example.org` and names with empty labels such as `a..example.org`.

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

In 0.4.4, setting `verify_dns: false` on your policy had no effect. It now skips hostname resolution. IP literals are still range-checked. Remove the option unless browser-side egress enforces connection-time address checks. Values other than `true` or `false` now raise `InvalidInput`.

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

Refresh your application's dependency audit before upgrading. The development bundles require `crass` 1.0.10 or later. The isolated installation check exercises Rails 8.1.4.1 and SQLite 2.10.2. These are verification dependencies. The core gem still works without Rails.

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

- Read [What's New in 0.5]({% link _getting_started/whats-new-in-0-5.md %}).
- Review [release history]({% link _reference/release-history.md %}).
