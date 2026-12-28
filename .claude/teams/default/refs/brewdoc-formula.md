---
doc_type: llm
version: "8.1.1"
generated_by: "brewcode:teams-setup"
last_updated: "2026-12-22"
update_every: 7d
---
# brewdoc-formula: template change and two-host check

Read this when a line besides the six release values changes, or when a published formula has to pass the upstream check.

## Why the tap needs a 0.4.1 commit

The upstream workflow `homebrew.yml` installs the real 0.4.1 from one tap commit, upgrades to the current release from a second one, and compares both formulae with the output of the current `render_homebrew`. Section "Homebrew delivery" of `RELEASING.md` in `kochetkov-ma/brewdoc` prescribes this order. As long as the template stays the same, the 0.4.1 commit 55106e3 serves every later release and a bump needs one commit.

## When the template changed

1. The template change must be on `main` of `kochetkov-ma/brewdoc` first. The check renders with the `release_guide.py` of the commit it is dispatched from, so render both versions with that file, not with the older one of a release tag.
2. Render 0.4.1 with the steps of your profile: assets, source and acceptance file of v0.4.1, but the script with the new template. `--checkout` stays the v0.4.1 source, because the script reads the version from there. This was tested on 2026-12-22 with the script of v0.11.1 and gave exactly the file of 55106e3.
3. The acceptance file of v0.4.1 (run 38473155833) expires on 2027-01-11. After that, put the six values of `git show 55106e3:Formula/brewdoc.rb` into the new template text; the release itself does not change, so the values stay valid.
4. Deliver two commits in this order: the 0.4.1 formula, then the current release. 55106e3 and daf5724 are the model. Never squash or reorder them: the check needs two different commits, and the first must be an ancestor of the second. The version going down in the first commit is intended.
5. Report the new 0.4.1 commit to the main session. It replaces 55106e3 in your profile, in this file and in `.claude/convention/project-architecture.md`.

## The two-host check

Dispatching it starts a workflow in another repository, so do it only when the task says so. It takes four values, all full 40-character commits except the tag:

| Input | Value |
|---|---|
| `tag` | `v<version>` of the current release |
| `source_sha` | the commit of that tag, equal to `# Source:` in the formula |
| `bootstrap_tap_sha` | the 0.4.1 commit of this tap, now 55106e3edbc6216453284dc1a302644f3a72d43c |
| `tap_sha` | the commit of this tap with the current release; it must be the head of `main`; a later commit on another formula qualifies too, as long as `Formula/brewdoc.rb` in it is the exact render |

Dispatch: `gh workflow run homebrew.yml --repo kochetkov-ma/brewdoc --ref <ref> -f tag=<tag> -f source_sha=<sha> -f bootstrap_tap_sha=<sha> -f tap_sha=<sha>`. The check renders with the template of `<ref>`: the release tag normally, `main` if the template changed after that tag.

`gh run view <run-id> --repo kochetkov-ma/brewdoc --json jobs --jq ".jobs[]|[.name,.conclusion]|@tsv"` must show `success` for both `Homebrew (macos-arm64)` and `Homebrew (linux-x64)`.

| Message of a failed check | Cause |
|---|---|
| `Published Homebrew formula differs from admitted native facts` | the file is not the exact render, or one of the two commits uses another template |
| `Published Homebrew tap head differs` | `tap_sha` is not the newest commit of `main`; dispatch again with the new head as `tap_sha` |
| `Homebrew dispatch identities differ` | a commit is shortened, both tap commits are the same, the tag is not `v` plus the version in the checked-out source, or 0.4.1 was given as the current release |
| `Homebrew checkout source differs` | `source_sha` is not the commit of the tag |
