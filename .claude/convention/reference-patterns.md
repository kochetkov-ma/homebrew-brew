---
doc_type: llm
version: "8.6.0"
content_version: "8.6.0"
generated_by: "brewcode:convention-setup"
last_updated: "2026-12-22"
code_read: "2026-12-22"
update_every: 7d
---
# Reference patterns

## Formulae

| Work | Copy from | Keep / trap |
|---|---|---|
| Node CLI from a release tarball | `Formula/brewpage.rb::install` | no npm step only because the package has zero runtime dependencies; recheck its package.json on each bump. No `version` line: Homebrew reads it from the tarball name |
| Prebuilt native bundle | `Formula/brewdoc.rb::install` | `Dir.children` also lists Homebrew's hidden `.brew_home`: subtract it; then set libexec itself to 0755. Both were later fixes (bcaf801, 87b5d3d) |
| Livecheck when `url` is a commit archive | `Formula/brewpage-mcp.rb::livecheck` | keep the full npm tarball URL with `/-/`: strategy `:npm` does not match the bare package URL (fixed in e7b53c8) |

## Formula tests

| Work | Copy from | Keep / trap |
|---|---|---|
| Test of a program that talks to BrewPage | `Formula/brewpage.rb::test` | point `BREWPAGE_URL` at a closed loopback port, as both BrewPage formulae do; `README.md` promises offline tests |
| Test of the MCP server | `Formula/brewpage-mcp.rb::test` | keep `--anonymous` (else a stored account is used) and the `nil` that clears `BREWPAGE_MCP_TOOL_SELECTION` (it overrides the catalog) |
| MCP release with another tool list | `Formula/brewpage-mcp.rb::expected` | sorted names; change the list, the count word in its assert message and the count in `README.md` together |
