---
doc_type: llm
version: "8.6.0"
content_version: "8.6.0"
generated_by: "brewcode:convention-setup"
last_updated: "2026-12-22"
code_read: "2026-12-22"
update_every: 7d
---
# Project architecture

## Where things live

| Surface | Path | Note |
|---|---|---|
| Published recipes | `Formula/` | the repository has no CI: a push to main reaches users unchecked, so run the checks before it |
| User documentation | `README.md` | no formula version in the text (decision 8b53675); a plain version bump leaves it alone |

## Build, generated code, migrations

| What | Path | Trap |
|---|---|---|
| BrewDoc formula | `Formula/brewdoc.rb` | rendered by `render_homebrew` in the public brewdoc repository (release_guide.py) and compared byte for byte by its Homebrew check: no hand edits, change the template there and render again |
| BrewDoc template change | `Formula/brewdoc.rb` | two commits in order, never squashed: the real 0.4.1 rendered again, then the current release (55106e3, daf5724). The upstream check installs the first and upgrades to the second, so the "downgrade" is intended |

## Deliberate deviations

| Path | Why it stays |
|---|---|
| `Formula/brewdoc.rb::url` | archives chosen by a top-level `if OS.mac?`, not inside `on_macos` / `on_linux`: moved out for `brew style` (f14e4a2) |
| `Formula/brewpage-mcp.rb::url` | builds from a source commit with `npm ci`, not from the npm tarball: `README.md` promises checksummed source and locked dependencies |
