---
last_updated: "2026-12-24"
update_every: 10d
---

# Brew tools Homebrew tap

Maintain installation recipes, not upstream application code. See the [README](README.md) for BrewPage install commands and upstream links, including the Brewdoc installation guide. Read only the relevant formula: [Brewdoc](Formula/brewdoc.rb), [BrewPage CLI](Formula/brewpage.rb) or [BrewPage MCP](Formula/brewpage-mcp.rb).

- Verify syntax with `for f in Formula/*.rb; do ruby -c "$f" || exit 1; done`. For installed formulae, run the matching offline test, e.g. `brew test kochetkov-ma/brew/brewpage-mcp`.
- For formula updates, verify source, version, checksum and supported platforms against the upstream release. For BrewPage MCP, verify that the pinned source commit and npm livecheck version match the same release.
- Do not change formulae, install software or publish content during setup-only work.
- Before creating or editing an agent, skill, rule, instruction file or file with `update_every`, read `.claude/freshness.md` once per session and follow it.
