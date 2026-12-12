---
name: full-test-suite-cost-and-windows
description: "GitExtensions full suite takes ~15 min, UI.IntegrationTests alone 12 min and it pops windows on Magnus's desktop"
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T17:54:33.911Z
---

The full suite (`dotnet test -c Debug -m:1 --no-build`) took about 15 minutes on the workstation on 2026-12-12.
UI.IntegrationTests took 12 minutes of that and kept opening windows on Magnus's desktop, which annoyed him. The next
slowest were GitCommands.Tests at 2 m 14 s and GitUI.Tests (20,800 tests) at 19 s. Everything else took seconds. A clean
Debug build of the solution takes about 20 s.

**Why:** Magnus called the loop of a 30-minute wait per small change unworkable.

**How to apply:** for a change, run only the affected test project or a `--filter`; for a PR, upstream's CI runs the
rest, see [[pr-branches-start-from-upstream-master]]. Before a full suite, ask machine-manager (its standing policy), and
warn Magnus that UI.IntegrationTests will throw windows at him.
