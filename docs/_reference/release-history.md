---
layout: default
title: Release History
nav_order: 9
guide: false
description: Follow release tags and their documentation for RubyLLM::Browser.
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

{% if site.docs_unreleased %}The current source build follows `main`. The latest stable release is `{{ site.stable_version }}`.
{% else %}This documentation describes the `{{ site.version }}` release. Use the tag and
release notes to identify the exact source for this version.
{% endif %}

| Release | Date | Highlights |
| --- | --- | --- |
| [1.0.0.rc.1]({% link _getting_started/whats-new-in-1-0.md %}) | 2026-10-21 | Offline API freeze candidate with audit fixes for job duplicates, numeric hosts, `verify_dns`, and URL provenance; live support remains open |
| [0.4.4]({% link _reference/whats-new-in-0-4.md %}) | 2026-10-21 | Verified local executable identity, pinned SDK contracts, and offline browser network canaries |
| [0.3.0]({% link _reference/whats-new-in-0-3.md %}) | 2026-10-19 | Opt-in Rails result delivery, durable host example, recovery and upgrade verification |
| [0.2.0]({% link _reference/whats-new-in-0-2.md %}) | 2026-10-19 | Read-only tool factory, backend-aware Doctor, and agent development/browser verification |
| [0.1.0](https://github.com/yorzi/ruby_llm-browser/releases/tag/v0.1.0) | 2026-10-18 | Offline read-only Inspect and Extract, Rails adapter, and Act simulation; live Stagehand and live Act are unsupported |

For changes to existing applications, follow [Upgrading]({% link _reference/upgrading.md %}).
