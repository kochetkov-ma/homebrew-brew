---
claude_line: "CLAUDE.md"
doc_type: llm
generated_by: "brewdoc:memory-sync-setup"
last_updated: "2026-12-22"
files_cksum: "writer.md:2068134966 checker.md:3712371119 docs-guide.md:2333789094 memory-guide.md:140935594 agent-audit.md:2171476681 prompting-guide.md:1497128404 hard-sync.md:1296415813 verify.sh:2827807113 SKILL.md:2379782963"
---
# What /memory-sync knows about this project

Documentation: context only
Language: English; other languages only as trigger words in descriptions
Emphasis: none

## Files

The first row that matches a file counts; a file without a row is edited by `general-purpose`.

| Files | Treatment | Owner | Why |
|---|---|---|---|
| `.claude/teams/*/refs/brewdoc-formula.md` | edit | `brewdoc-formula` | detail of this agent's profile, unknown to the scan |

## Facts

| Claim | How to verify |
|---|---|
| Formulae that `AGENTS.md`, the agents and the review name | `ls Formula` |
| The repository has no CI of its own | `git ls-files .github` prints nothing |
| `README.md` names no formula version | `rg -n '[0-9]+\.[0-9]+\.[0-9]+' README.md` finds nothing |
| Number of MCP tools, equal in the formula test and in `README.md` | `rg -n -A2 'expected = ' Formula/brewpage-mcp.rb` and `rg -n 'compact tool names' README.md Formula` |
| Lines that a BrewDoc bump changes against the 0.4.1 template | `git diff -U0 55106e3 -- Formula/brewdoc.rb` shows only `# Source:`, `url`, `sha256` and `version` lines |
| Lines that a plain BrewPage MCP bump changes | `git show -U0 3a72100` |
| The CLI formula runs no npm step | `rg -n 'npm' Formula/brewpage.rb` finds nothing |
| The npm livecheck uses the tarball URL with `/-/` | `rg -n 'registry.npmjs.org' Formula/brewpage-mcp.rb` |
| Offline tests use a closed loopback port and `--anonymous` | `rg -n -e '127.0.0.1' -e '--anonymous' Formula` |
| Commits that the agents and conventions cite exist | `git cat-file -t <hash>` prints `commit` for each |
| The BrewDoc formula is rendered by `render_homebrew` upstream | `gh api -H "Accept: application/vnd.github.raw" repos/kochetkov-ma/brewdoc/contents/.github/workflows/release_guide.py` contains `def render_homebrew` |

## House rules

| What | Rule |
|---|---|
| Public repository | no absolute path of a machine, e-mail address, private project or server in any file |
| Check after an edit of an agent | `claude plugin validate .claude/agents` passes |
