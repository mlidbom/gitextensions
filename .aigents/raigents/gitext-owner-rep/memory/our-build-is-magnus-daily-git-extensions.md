---
name: our-build-is-magnus-daily-git-extensions
description: Magnus uses our fork's build as his everyday Git Extensions; Update-OurGitExtensions.ps1 deploys it and points Explorer at it; redeploy after changes land on master
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T18:37:36.576Z
---

Since 2026-12-12 Magnus runs our build as his everyday Git Extensions, started like any app, with Explorer's context
menu starting it instead of the installed 7.2.1. He doesn't want to start it through a script, nor to install it.

`Update-OurGitExtensions.ps1` in the repo root (a `local:` commit) builds Release, deploys each build to its own
folder under `%LOCALAPPDATA%\Programs\GitExtensions-ours\<time>-<commit>`, sets `HKCU\SOFTWARE\GitExtensions\InstallDir`
to it, and retargets the Start menu shortcut "Git Extensions (ours)" and any taskbar pin to it. `-RestoreInstalled`
undoes it, from the folder saved in `InstallDir-before-our-build.txt`. His settings were backed up once to
`%APPDATA%\GitExtensions-backup-before-our-build`.

How it works: the installed 7.2.1 shell extension reads InstallDir from HKCU at each click and starts
`GitExtensions.exe` from there. The installer is not used: local builds are version `33.33.33`, which would sit above
every official release.

**How to apply:** after a change of ours lands on master, run `.\Update-OurGitExtensions.ps1` so his next start gets
it; it never touches a running copy. `gitex` on PATH still starts 7.2.1, from `C:\Program Files\GitExtensions`. Not
done yet, if he asks: our own shell extension registration (needs elevation), and uninstalling 7.2.1.
