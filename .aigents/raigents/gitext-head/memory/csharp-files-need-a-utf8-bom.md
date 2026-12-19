---
name: csharp-files-need-a-utf8-bom
description: GitExtensions' .editorconfig requires utf-8-bom for *.cs; the Write tool writes without a BOM, so new C# files need one added
metadata:
  type: project
  originSessionId: 9af34b88-acc6-4e6b-bd1e-fe8d4ee9c9ae
  modified: 2026-12-12T19:28:18.366Z
---

`.editorconfig` sets `charset = utf-8-bom` for `[*.cs]`, and upstream's files start with the BOM. The Write tool
creates files without one: `FormManageWorktreeTests.cs` went in without it on 2026-12-12 and needed a follow-up commit.

**How to apply:** after creating a C# file, prepend the BOM (`EF BB BF`) before committing, for example with a short
Python script, and check with `head -c3 <file> | od -c`. Edits to existing files keep theirs.
