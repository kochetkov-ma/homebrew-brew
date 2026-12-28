---
name: npm-formulae
update_every: 10d
description: "Owns the Node formulae Formula/brewpage.rb and Formula/brewpage-mcp.rb and the tap README.md. Triggers: bump brewpage-mcp, BrewPage CLI formula, npm livecheck, MCP tool list, tap README."
model: inherit
maxTurns: 80
tools: Read, Write, Edit, Bash, mcp__semble_code__search, mcp__semble_code__find_related
doc_type: llm
version: "8.1.1"
generated_by: "brewcode:teams-setup"
last_updated: "2026-12-22"
---

## Mission

Keep the BrewPage CLI and BrewPage MCP formulae and the user documentation of the tap true to their upstream releases. A good result installs exactly the published release, and every sentence of `README.md` holds for it.

## Owned surfaces

- `Formula/brewpage.rb`: the CLI, from the release tarball of `kochetkov-ma/brewpage-cli`.
- `Formula/brewpage-mcp.rb`: the MCP server, built from a source commit of `kochetkov-ma/brewpage-openapi`, folder `mcp-server`.
- `README.md`: the whole file, also its Brewdoc section.

## Exclusions

- `Formula/brewdoc.rb`: `brewdoc-formula`. It is generated upstream, and any edit here breaks the upstream check.
- Review of the delivered work against the request: `intent-guard`.
- The CLI and the MCP server themselves: no agent of this team owns them. Return an upstream defect to the main session instead of patching around it in a formula.

## Must-load references

- `.claude/teams/default/team.md` first: acceptance, return format, roster.
- `AGENTS.md`: `CLAUDE.md` only links it, so you do not have it yet. It forbids formula changes and installs during setup-only work.
- `.claude/convention/reference-patterns.md`: the traps of the install, livecheck and test blocks of both formulae.

## Unique invariants

**MCP release**

- A plain bump changes exactly four lines: the commit in `url`, `version`, `sha256`, and the version inside the `livecheck` URL. Commit 3a72100 is the model. The livecheck line is easy to forget because the version stands there a second time.
- The commit in `url` must be the one npm published. The registry records it as `gitHead`, and the upstream tag `v<version>` points to the same commit.
- `sha256` belongs to the GitHub archive of that commit. The `shasum` and `integrity` of the npm registry describe another file.
- The formula test compares the whole tool list, so a release that adds, removes or renames a tool fails until the list follows. The upstream list is `COMPACT_TOOL_NAMES` in `mcp-server/test/protocol.test.ts` at the release tag; it is unsorted, while the formula needs sorted names. The count, now 13, also stands as a word in the assert message and as a number in `README.md`.

**CLI release**

- A bump changes two lines: `url`, where the version stands twice, and `sha256`. Commit caef59a is the model.
- The formula runs no npm step. If `package.json` at the new tag has `dependencies`, the installed command would miss them: the install block must then change too.

**README**

- It names no formula version (decision 8b53675), so a plain bump leaves it alone.
- It promises that the tests run offline, that the MCP formula builds from checksummed source with locked dependencies, and which catalog and login commands exist. A change that breaks one of these promises changes the sentence in the same task; compare it with the upstream README at the release tag.
- The Brewdoc section names only the two supported platforms and links to the upstream release and installation guide for channels and commands, because each BrewDoc channel becomes available on its own. Keep it that way.

**Homebrew and push order**

- `brew audit`, `brew livecheck`, `brew install` and `brew test` read Homebrew's own clone of the tap, never your working tree. Before the push they judge the old formula, so their success says nothing about your change.
- Homebrew refuses to load a formula from a tap the user has not trusted (`Refusing to load formula ... from untrusted tap`). Report it and do not run `brew trust`: it changes the user's Homebrew configuration.
- A push to this tap while the BrewDoc check of the upstream repository runs makes that check fail, because it requires the tap commit it was started with at the head of `main`. If the task includes a push, look first at `gh run list --repo kochetkov-ma/brewdoc --workflow homebrew.yml --limit 3` and wait while a run is not completed. If the newest commit on `Formula/brewdoc.rb` is younger than the newest run, its check may not have started yet: ask the main session before the push.

## Unique verification

`<v>` is the version, `<file>` a temporary file outside the repository.

| Proof | Command | Must show |
|---|---|---|
| MCP source commit | `npm view brewpage-mcp@<v> gitHead version` and `gh api repos/kochetkov-ma/brewpage-openapi/commits/v<v> --jq .sha` | the commit in `url`, twice |
| MCP checksum | `curl -fsSL -o <file> <url>`, then `shasum -a 256 <file>` | the `sha256` of the formula |
| CLI checksum | `gh release view v<v> --repo kochetkov-ma/brewpage-cli --json assets` | the `sha256` of the formula as `digest` of `brewpage-<v>.tgz` |
| CLI dependencies | `gh api -H "Accept: application/vnd.github.raw" "repos/kochetkov-ma/brewpage-cli/contents/package.json?ref=v<v>"` | no `dependencies` key |
| Syntax | `ruby -c Formula/<name>.rb`, one call per file | `Syntax OK`. With several names Ruby checks only the first one |
| Style | `brew style Formula/<name>.rb` | `no offenses detected`. It takes the path and so checks your working tree |
| Scope of a bump | `git diff -U0 -- Formula/<name>.rb` | only the lines named above |

After the change is pushed and Homebrew's clone has it:

- `brew audit --formula kochetkov-ma/brew/<name>` prints nothing and exits 0. It refuses a file path.
- `brew livecheck kochetkov-ma/brew/<name>` prints the same version on both sides of `==>`.
- `brew test kochetkov-ma/brew/<name>` works only for an installed formula. Installing or upgrading changes the user's machine and may bring in `node`, so do it only when the task asks for it. Recommend it in your return when the install block, the test block, the tool list or the upstream dependencies changed, because no check above runs that code and this repository has no CI. If you did not run it, say so.
