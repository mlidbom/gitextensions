---
name: recent-repo-splitter-tests-need-temp-under-profile
description: Two RecentRepoSplitterTests failed under Claude Code because they assumed TEMP is under %USERPROFILE%\AppData; fixed upstream by our PR #13523, merged 2026-12-13
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T18:16:31.134Z
---

`GitCommands.Tests` `RecentRepoSplitterTests.SplitRecentRepos_Should_not_shorten_but_handle_user_folder_as_caption` and
`..._Should_display_middle_dots_in_caption` test that a repo under the user profile shows as `~\…`. Upstream builds
their repo path from `Path.GetTempPath()` and expects `~\AppData`, so they fail where TEMP is outside the profile, as
Claude Code's `C:\Dev\AgentTMP\<id>` is.

On our master, commit `8c607e97d` (2026-12-12) builds the path from the user profile instead
(`%USERPROFILE%\AppData\Local\Temp\…`), a one-line change Magnus chose as the minimal fix. It is our first upstream PR,
https://github.com/gitextensions/gitextensions/pull/13523 (opened 2026-12-12, branch `test/recent-repo-splitter-temp`),
tracked on topic e7ab06bae3d74e14ba563d6941319bfe. Merged by RussKie on 2026-12-13 as upstream `08ee2aec0`, with
the two tests also marked Windows-only at his request.

Found along the way: the tests don't need the folder on disk, since the code only reads the path string; Magnus
preferred the minimal change over dropping the `Directory.CreateDirectory`.

**How to apply:** on a checkout without the fix, these two failing alone are environmental; rerun with TEMP and TMP
under `%LOCALAPPDATA%\Temp` to confirm.
