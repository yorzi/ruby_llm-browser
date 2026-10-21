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

Pin the candidate in your Gemfile and bundle:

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
