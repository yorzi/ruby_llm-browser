---
layout: default
title: What's New in 1.0
redirect_from:
  - /whats-new/
nav_order: 4
description: Review the stable public API frozen by the 1.0.0.rc.1 release candidate and its fixes.
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

- Which APIs the 1.0 series keeps stable.
- Which behavior changed since 0.4.4.
- What still separates this candidate from 1.0.0.

## Try the Release Candidate

This candidate is under development and is not published yet. Test the source checkout
or the locally built gem. After publication, pin the exact candidate. Bundler does
not select a prerelease from an ordinary version range:

```ruby
gem "ruby_llm-browser", "1.0.0.rc.1"
```

The candidate supports the same offline workflow as 0.4.4. `FakeBackend` is the only
supported backend for operations. The Stagehand adapter still refuses live calls, and
`Act` remains an offline simulation.

## Rely on the Stable API

Version 1.0.0.rc.1 proposes the public API freeze. The compatibility commitment below
applies when 1.0.0 is released. A later candidate may revise a contract with migration
instructions if live qualification reveals a gap. The intended stable surface is:

- `RubyLLM::Browser.tools(context:, schema:)`, `Inspect.new(context:)`, and
  `Extract.new(context:, schema:)`, with the model-facing names `browser_inspect` and
  `browser_extract` and their `url`, `instruction`, and `max_bytes` arguments.
- `Context`, `Policy`, and `Budget` keywords, `Configuration` settings, and their defaults.
- `Result#to_h` keys, the five statuses, and the nine safe error codes.
- The `Backend`, `OperationStore`, and `ApprovalStore` method contracts, `Capabilities`,
  `Operation` states, and `Doctor#report` keys.
- The Rails tables, `Rails::OperationJob.enqueue`, `Rails::Reaper#sweep`,
  `Rails.context_factory`, and `Rails.result_delivery` with
  `Rails::ResultDeliveryError` (`RESULT_DELIVERY_FAILED`).

Two parts stay experimental and may change in a minor release: `StagehandBackend`,
which is unsupported for live use, and `Act`, which is an offline simulation.
Configuration's reserved `backend` slot has no behavior. See
[API and configuration]({% link _reference/api-and-configuration.md %}) for every
keyword.

## Review the Fixes

The candidate fixes defects found during the 1.0 audit:

- Cleanup accepts only the literal `true` as confirmation. A response object or
  acknowledgement hash no longer releases quota in the Engine or Rails reaper.
- Session identity, URL and timestamps are copied and frozen. `with_url` returns a
  new handle, and serialization preserves the original timezone.
- Package verification rejects an archive with the wrong name or version before
  installation and checks the version activated in the clean environment.
- A duplicate Rails job delivery could fence the delivery that started the browser
  session. That delivery then skipped result delivery. Duplicates now return
  `:attached` and leave the running delivery alone.
- `Policy.new(verify_dns: false)` was ignored. It now skips hostname resolution.
- Hostnames such as `123.de` were refused as ambiguous IP addresses, while
  zero-padded quads such as `010.0.0.1` were accepted. Hosts now follow the
  browser's numeric-host rule.
- URL provenance kept userinfo and re-encoded query strings. `final_url` now drops
  userinfo and keeps non-secret parameters exactly as the page used them.
- The `Act` approval resolver denied symbol-keyed tool call arguments.

Read [Upgrading]({% link _reference/upgrading.md %}) before you update. No migration
or new runtime dependency is required.

## Know What Remains Before 1.0.0

This development candidate proposes the offline API freeze. A supported live
read-only deployment and the two pilot workflows must pass before RC acceptance,
as the [roadmap]({% link _reference/roadmap.md %}) describes. If live
qualification needs an API change, it ships in a later release candidate.

## Next Steps

- Follow [Upgrading]({% link _reference/upgrading.md %}) from 0.4.4.
- Review [the roadmap]({% link _reference/roadmap.md %}) for the remaining 1.0.0 criteria.
