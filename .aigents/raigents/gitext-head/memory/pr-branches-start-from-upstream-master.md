---
name: pr-branches-start-from-upstream-master
description: Work happens on our master in Magnus's checkout; upstream-bound commits are copied with git replay onto PR branches from upstream/master; local-only commits stay
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T20:06:48.510Z
---

Magnus plans polish changes submitted as pull requests to upstream, `gitextensions/gitextensions` (remote `upstream`,
added 2026-12-12; `origin` is his fork `mlidbom/gitextensions`). Decided with him on 2026-12-12:

- **All work happens on our `master`, in the main checkout `C:\Dev\gitextensions`,** which his IDE has open. No
  worktree per change: he wants to see changes there.
- **Each change is its own commit.** Upstream-bound commits use upstream's conventional style (`test: …`, `fix: …`)
  and must not depend on local-only commits. Local-only commits start with `local:` and are never sent upstream, such
  as the native build fix for [[native-build-needs-current-dir-exe-lookup]].
- **A PR branch is made without any checkout:** `git fetch upstream master`, then
  `git replay --onto upstream/master --ref refs/heads/<pr-branch> <commit>~1..<commit>`, pushed to `origin`, the PR
  opened from there. Review fixes: a new commit on master, replayed onto the PR branch the same way.
- **Now and then, merge `upstream/master` into our master.** Changes upstream has merged arrive as the same edits and
  merge cleanly. A `local:` commit can conflict where upstream changed the same lines.

Screenshots for a PR description live on the fork's images-only branch `pr-assets` (one folder per PR), linked as
`https://raw.githubusercontent.com/mlidbom/gitextensions/pr-assets/<folder>/<file>.png`; `gh` can't upload images.
Keep the branch, or the images in merged PRs break. Add to it without a checkout: `git hash-object -w --no-filters`,
`git mktree`, `git commit-tree -p pr-assets`, `git update-ref`, push. Crop screenshots to the dialog first, so nothing
of the windows behind it shows.

The main checkout must not switch to a PR branch: `.aigents`, this memory included, exists only on our master.

Upstream's rules (CONTRIBUTING.md and the PR template), and what Magnus decided about them:
- open an issue before the PR unless one already exists; skipped for a small test-only PR, as upstream's #13431 was,
  with Magnus's go;
- sign the Developer Certificate of Origin with the first PR: Magnus's line in `contributors.txt` went with PR #13523
  (2026-12-12), signed as `mlidbom`. Our commits and PRs come from `mlidbom-bot` since 2026-12-28, and only upstream's
  maintainers can say whether his signature covers those. Bring that question to Magnus before the next PR;
- fill in the template, with before and after screenshots at 150% or 200% scaling for UI changes;
- they usually squash-merge.

**Why:** Magnus asked whether every tiny change really needs a new worktree away from his IDE, and wanted local things
working sanely without constant workarounds, with only what we choose transplanted onto PR branches.

**How to apply:** a haigent given PR work works on master too, or gets `branched_from: upstream/master` only when
Magnus wants it kept off our master. Test with the build plus the affected test project; leave UI.IntegrationTests to
upstream's CI on the PR, see [[full-test-suite-cost-and-windows]].
