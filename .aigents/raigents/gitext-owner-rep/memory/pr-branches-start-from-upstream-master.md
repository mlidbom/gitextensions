---
name: pr-branches-start-from-upstream-master
description: Polish PRs to gitextensions/gitextensions branch from upstream/master, one per change; fork-only commits and environment workarounds stay out of them
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T17:56:53.756Z
---

Magnus plans polish changes submitted as pull requests to upstream, `gitextensions/gitextensions` (remote `upstream`,
added 2026-12-12; `origin` is his fork `mlidbom/gitextensions`). The fork's `master` carries commits upstream will
never take, starting with `b3d428609`, the `.aigents` folder. So each PR branch starts from `upstream/master`, one
branch per change, and nothing aigent-only or environment-only goes into it.

Fixes for problems that only show up under Claude Code, such as [[native-build-needs-current-dir-exe-lookup]] and
[[recent-repo-splitter-tests-need-temp-under-profile]], stay local workarounds: Magnus suspected upstream wouldn't
welcome changes to its build process (2026-12-12), and I agreed.

Upstream's rules (CONTRIBUTING.md and the PR template):
- open an issue before the PR unless one already exists;
- sign the Developer Certificate of Origin with the first PR;
- fill in the template, with before and after screenshots at 150% or 200% scaling for UI changes;
- they usually squash-merge.

**Why:** a PR branched from the fork's master would drag the fork-only commits along, and unrelated changes make a PR
harder to review and less likely to be merged.

**How to apply:** `git fetch upstream master`, then branch from `upstream/master`. A haigent given PR work gets
`branched_from: upstream/master` in `start_aigent`, since it would otherwise branch from our master. Now and then, merge
`upstream/master` into our master to keep it current. Test with the build plus the
affected test project; leave UI.IntegrationTests to upstream's CI on the PR, see [[full-test-suite-cost-and-windows]].
