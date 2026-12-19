---
name: our-build-is-magnus-daily-git-extensions
description: Magnus's installed Git Extensions is our fork's build, installed from our own MSI; Update-OurGitExtensions.ps1 builds and installs it; machine-manager OKs each build and publish
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-13T02:24:00.118Z
---

Since 2026-12-13 the Git Extensions installed in `C:\Program Files\GitExtensions` is our build, "Git Extensions
33.33.33.0", installed over 7.2.1 from the MSI the repo builds. Magnus wanted every program that starts Git Extensions,
Cloyt's UI included, to get ours without knowing about the fork. A side copy with an Explorer redirect, tried first on
2026-12-12, couldn't do that and is gone.

`Update-OurGitExtensions.ps1` in the repo root (a `local:` commit) builds the native helpers and the solution in
Release, runs `dotnet publish`, which builds `artifacts\Release\publish\GitExtensions-x64-33.33.33.0-<commit>.msi`, and
installs it with `msiexec /passive`. `-NoBuild` installs the newest MSI there is. The installer allows the same version
over itself (`AllowSameVersionUpgrades`), so every build of ours installs over the last.

**Why:** Magnus doesn't want to start his Git Extensions through a script, nor teach other programs about the fork.

**How to apply:**
- After changes of ours land on master, bundle them rather than installing for each small change.
- Each install needs Magnus: Git Extensions closed, and his approval of the UAC prompt. Tell him on a topic first.
- A build and publish loads the machine: ask machine-manager each time. On 2026-12-13 it asked for
  `-maxCpuCount:4 -lowPriority -nodeReuse:false` during the nightly backup, which the script uses.
- The publish and the native build need `NoDefaultCurrentDirectoryInExePath` unset; the script removes it for its
  own process, see [[native-build-needs-current-dir-exe-lookup]].
- Going back to an official release means uninstalling ours first: 33.33.33 is above every official version.
