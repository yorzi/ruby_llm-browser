---
layout: default
title: What's New in 0.5
redirect_from:
  - /whats-new/
nav_order: 4
description: Check how host matching, URL provenance, duplicate Rails jobs, and cleanup change in the offline 0.5 series.
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

- Which hosts a wildcard accepts.
- What to check in stored URLs and custom backends.
- How duplicate jobs affect result delivery.

## Check Host Matching

Try your allowlist without making a network request.

```ruby
require "ruby_llm/browser"

guard = RubyLLM::Browser::UrlGuard.new(allowed_hosts: [ "*.example.org" ])
guard.host_allowed?("A.B.Example.ORG") # => true
guard.host_allowed?("example.org")     # => false
guard.host_allowed?("a..example.org")  # => false
```

Matching ignores case and requires a nonempty label at each level. This check compares names only. Use [source policy]({% link _core_features/source-policy.md %}) to authorize a destination before navigation.

Names such as `123.de` now work as ordinary hostnames. Write IPv4 addresses in canonical dotted decimal. Keep DNS verification enabled unless you enforce address checks when the browser connects. The gem now honors `verify_dns: false`.

## Compare Stored URLs

The gem removes user information from provenance URLs. It preserves the original encoding of ordinary query parameters and redacts sensitive values after both `&` and `;` separators. Review any comparisons that rely on the previous encoding of `final_url`.

## Handle Duplicate Jobs

When two workers read the same reserved operation, only one can claim it. The other returns `:attached` without interrupting the first worker's result delivery. A duplicate does not retry a failed [delivery]({% link _advanced/result-delivery.md %}).

## Confirm Session Cleanup

Return the literal `true` from your backend's `end_session` only after you confirm closure. The engine and Rails reaper keep quota reserved for an acknowledgement or any other unconfirmed response. Session fields are frozen copies. Use `session.with_url(next_url)` to represent navigation.

## Check RubyLLM Compatibility

The offline `Act` resolver reads both string and symbol keys for `approval_id`. The CI matrix includes RubyLLM 2.2.3 alongside 2.0.0 and 2.1.1. `FakeBackend` remains the only supported backend for operations. Live Stagehand and live Act remain disabled.

## Next Steps

- Follow [Upgrading]({% link _reference/upgrading.md %}) from 0.4.4. No database migration is required.
- Review the [roadmap]({% link _reference/roadmap.md %}) for the remaining 1.0 requirements.
