---
name: upstream-review-lessons
description: What upstream's maintainers (RussKie, mstv) asked of our first PRs, and their standing decisions, such as case-significant paths and the push dialog's filter as the list-filter standard
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-13T23:31:16.735Z
---

Learned from our first upstream PRs, #13523 (merged 2026-12-13) and #13526 (worktrees dialog):

- **Maintainers:** RussKie (Igor Velikorossov) and mstv review and merge. RussKie merges. An approval survives new
  commits. An unresolved review conversation blocks merging.
- **Paths are case-significant, always.** mstv: the file system's case sensitivity can't be known, `IsWslPath` is
  not for that, and opening a repository normalizes its path. Don't add case-insensitive path comparison.
- **A list filter follows the push dialog's branch filter (#13508):** a labelled box above the grid, literal
  substring match ignoring case, focus on open, and its grid styling. RussKie asked #13526 to align with it rather
  than reuse the revision grid's quick search.
- **Tests must not assume Windows silently:** mark Windows-specific ones `[Platform(Include = "Win")]`, or make them
  platform-aware. RussKie asked this of #13523.
- **A `TestAccessor` is a `readonly struct` with a primary constructor,** and its members keep the controls' own names,
  such as `txtWorktreeFilter`. mstv asked this of #13526.
- **Taking code out of a PR means rereading its whole description,** test section included. After #13526's revert it
  still claimed the removed behaviour; Copilot reviewed against that, and mstv had to correct it.
- **Copilot's review comments can be wrong or against policy:** its case-insensitivity suggestion was reverted at
  mstv's word, and its "missing using" claim was false. Check each one; answer the wrong ones with the reason.
- **SonarCloud** flags `Path.GetTempPath()` in tests (publicly writable folder), and swapped arguments (S2234) even
  when deliberate. Its "nullable warnings are disabled here" (S8970) findings are false: nullable is on repo-wide.
- **CLA:** Magnus's sign-off is in upstream's `contributors.txt` since #13523, as `mlidbom`. Whether it covers PRs from
  `mlidbom-bot`, and whether the CLA check passes for them, is unknown.

**How to apply:** check new work against these before opening a PR; see [[pr-branches-start-from-upstream-master]].
