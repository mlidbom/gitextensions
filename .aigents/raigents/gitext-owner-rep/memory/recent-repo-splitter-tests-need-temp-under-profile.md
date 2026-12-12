---
name: recent-repo-splitter-tests-need-temp-under-profile
description: Two RecentRepoSplitterTests fail under Claude Code because they assume TEMP is under %USERPROFILE%\AppData
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T17:54:30.110Z
---

`GitCommands.Tests` `RecentRepoSplitterTests.SplitRecentRepos_Should_not_shorten_but_handle_user_folder_as_caption` and
`..._Should_display_middle_dots_in_caption` build their repo path from `Path.GetTempPath()` and expect the caption to
start with `~\AppData`. Claude Code points TEMP at `C:\Dev\AgentTMP\<id>`, so both tests fail in an aigent's run. This
is not a regression.

**Why:** seen in the first full suite run on 2026-12-12. With `TEMP`/`TMP` set to `%LOCALAPPDATA%\Temp`, all 28 tests
in the fixture pass.

**How to apply:** when only these two fail, they're environmental. Rerun with TEMP and TMP under `%LOCALAPPDATA%\Temp`
to confirm. Making the tests independent of TEMP would be a fair upstream PR of its own, but only if Magnus wants it;
see [[pr-branches-start-from-upstream-master]].
