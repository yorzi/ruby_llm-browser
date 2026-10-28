---
layout: default
title: Development and Testing
nav_order: 3
description: Verify changes with offline contracts, installed packages, and a local browser workbench.
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

- How to run the local verification loop.
- How to review browser behavior and retain fixture screenshots.
- What offline, browser, and installed-package checks establish.

## Run the Offline Checks

```sh
bin/setup
bin/check
```

Start a behavior change with a focused failing spec. Implement the smallest public
contract, update its guide, then run `bin/check`. The command runs specs and RuboCop,
the RubyLLM 2.0 and Rails 8.0 alternate bundles, and the plain-Ruby and Rails examples.
Install each alternate bundle first if needed. Database suites run sequentially.
RuboCop uses the writable `tmp/rubocop` cache. Default tests block unmocked HTTP.

The Rails result suite executes serialized jobs in separate processes against temporary
SQLite files. It verifies reads after worker exit, actor/run isolation, conflicting
delivery rejection, persistence failures before and after commit, and the crash gap
between browser execution and host storage. HTTP stays blocked in those subprocesses.
A frozen 0.2.0 migration verifies preservation of existing rows and indexes. These
checks exercise host result delivery without adding a second browser fixture.

Commit each completed change with its docs and checks. Keep the next work item in the
[roadmap]({% link _reference/roadmap.md %}); do not create a second task ledger.

## Review the Offline Workbench

```sh
BUNDLE_GEMFILE=gemfiles/browser.gemfile bundle install
bin/workbench
# Open http://127.0.0.1:4024, then Ctrl-C to stop.
```

The single fixture in `dev/workbench.rb` runs the real Ruby tools with FakeBackend,
a deterministic resolver, and an in-memory operation store. Inspect and Extract show
their returned hashes and fake start/cleanup counts. Enter an unapproved host to
exercise a denial, run offline Doctor, or check that Stagehand remains blocked. The
Stagehand diagnostic uses synthetic fixture credentials and never calls the provider.

The host serves local HTML and CSS, escapes returned content, requires a form token,
and accepts loopback Host values only. It is a development fixture, not a production
controller or a new public gem API. It does not load the requested page or use provider
credentials. The fixture and browser libraries are excluded from the gem.

## Run Browser Tests

```sh
bin/check-browser
# Include the optional loopback network canaries:
bin/check-browser --network
# Include all browser tests after the offline checks:
bin/check --browser
```

Use installed Chrome. `CHROME_BIN` can select its binary; `CHROMEDRIVER` can select an
installed matching driver to avoid Selenium Manager's driver resolution. Screenshots
go into the printed, ignored `tmp/browser/` directory. The runner fails if tests fail
or no screenshot is produced. CI retains fixture screenshots for seven days.

Browser scenarios cover inspect/extract, denial before dispatch, keyboard recovery at
a 390px device viewport, and offline/blocked-Stagehand Doctor output. Capture screenshots before closing the
active session, including on assertion failures. Inspect failure artifacts before
retrying. Screenshots support visual review; assertions establish the expected behavior.

`--network` adds same-origin and cross-origin canaries, partial image denial on mobile,
and independent redirected-URL checks. CI and `bin/check --browser` include this option.
The opt-in `bin/check-local-stagehand` runner also pins the SDK feasibility bundle and
runs its HTTP contracts without starting Stagehand. See
[Local Stagehand feasibility]({% link _advanced/local-stagehand-deployment.md %}) for
request coverage and the remaining deployment gaps. Canary receipts and screenshots
are review evidence; they do not qualify network isolation.

The Puma host and Selenium port probe bind loopback. Browser test HTTP clients allow
loopback only; this is not a Chrome network firewall. No live provider request is part
of this suite. Tests close their driver sessions, and Puma ends with the test process.
Stop manual previews and verify no task-owned service remains after your review.

## Verify a Candidate Package

```sh
bin/check --browser --package
bin/verify-release --candidate
docs/bin/build.sh
```

The package option builds the gem and runs `bin/verify-package --rails --audit`. It
installs into an empty GEM_HOME outside the checkout, resolves dependencies from the
registry, runs shipped examples, tests the generated migration, and audits the activated
runtime. Refresh the advisory database first with `bundle exec bundle-audit check --update`.
Package verification needs registry access; offline test success cannot replace it.

`bin/verify-release --candidate` checks version alignment, the Unreleased changelog,
the unreleased docs flag, and package exclusions. Without `--candidate`, it requires
released docs and a dated changelog; the tag workflow never passes the candidate flag.
The install verifier copies the input artifact before testing and prints that snapshot's
SHA-256. A later build cannot replace the file under verification.

Record the exact artifact hash, dependency versions, checks, and not-run boundaries in
the local candidate validation note under the ignored `drafts/` directory. This note
is optional local material; packaged guides do not depend on it. Keep release-specific
audit logs and one-off reports there as well. Local browser tests prove fixture application wiring.
They do not establish real provider egress, session TTL, cleanup, billing, external
adoption, remote CI success, or publication. Follow the
[release checklist]({% link RELEASING.md %}) before releasing.
