---
name: native-build-needs-current-dir-exe-lookup
description: src\native\build.proj fails with exit 9009 under Claude Code unless NoDefaultCurrentDirectoryInExePath is unset
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T17:54:26.108Z
---

`dotnet build src\native\build.proj` (the C++/ATL projects GitExtSshAskPass and GitExtensionsShellEx) fails under
Claude Code with `'vswhere.exe' is not recognized` / MSB3073 exit 9009. The project runs bare `vswhere.exe` and
`msbuild.exe` with the Exec `WorkingDirectory` set to their folders. Claude Code sets
`NoDefaultCurrentDirectoryInExePath=1` in its process environment, so cmd won't look in the current directory. The
variable isn't set at User or Machine level, so Magnus's own builds work.

**Why:** found on 2026-12-12 while verifying the dev environment. The native build then passed in 15 s with VS 2026
Community's C++ and ATL components.

**How to apply:** build it with `env -u NoDefaultCurrentDirectoryInExePath dotnet build src/native/build.proj`. Its
output stays in `artifacts/`, so it needs building only after a clean; the .NET solution builds without it. Don't
change build.proj for this: see [[pr-branches-start-from-upstream-master]].
