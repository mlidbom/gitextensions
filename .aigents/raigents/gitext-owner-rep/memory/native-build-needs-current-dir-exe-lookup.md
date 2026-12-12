---
name: native-build-needs-current-dir-exe-lookup
description: src\native\build.proj failed with exit 9009 under Claude Code; fixed on our master by a local-only commit, still broken on upstream's
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T18:16:25.982Z
---

Upstream's `src\native\build.proj` (the C++/ATL projects GitExtSshAskPass and GitExtensionsShellEx) runs bare
`vswhere.exe` and `msbuild.exe` with the Exec `WorkingDirectory` set to their folders. Claude Code sets
`NoDefaultCurrentDirectoryInExePath=1` in its process environment, so cmd won't look in the current directory, and the
build fails with `'vswhere.exe' is not recognized` / MSB3073 exit 9009. Magnus's own builds work: the variable isn't
set at User or Machine level.

On our master, commit `47bda15a9` ("local: native build calls vswhere and msbuild by full path", 2026-12-12) fixes it,
verified with the variable set. It is local-only, never sent upstream: see [[pr-branches-start-from-upstream-master]].

**How to apply:** on a checkout without that commit, build with
`env -u NoDefaultCurrentDirectoryInExePath dotnet build src/native/build.proj`. The .NET solution and its tests don't
need the native build at all.
