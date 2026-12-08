# jj-tool — the colony fork of jj (jj-vcs/jj)

This checkout is the source of the `jj` binary that jjant embeds
(`Contents/MacOS/jj` beside `Contents/MacOS/jjant`) and drives every MCP tool and
`jjant <verb>` call through. It is a separate repository, not a tracked directory
of jjant. Which jj actually ships is always the `jj` binaryTarget pin in leporello's
`Madamina/Package.swift` — never this checkout and never `jj-tool/.artifacts/`.

## What this fork may contain

Additions and removals only, on top of an upstream revision:

- The **colony delta** is the set of commits `main ~ ::main@upstream` — currently
  only the onboarding docs commits. `jjant-kit/scripts/update-jj.sh` rebases that
  delta onto the new target and never drops it.
- A `release: X.Y.Z` commit when tracking upstream `main` between tags (per
  upstream's `docs/releasing.md`). When tracking a tag (e.g. `v0.48.0`), no release
  commit is needed.

## Remotes

| Remote | URL | Role |
|---|---|---|
| `origin` | `git@tangled.org:promptping.ai/jj` (SSH via the 1Password agent, bookmark `ssh://git@tangled.org`) | Canonical public fork on Tangled. Create the empty repo in the Tangled website first; a local remote does not create it. |
| `github` | `https://github.com/doozMen/jj.git` | HTTPS mirror for upstream collaboration. |
| `upstream` | `https://github.com/jj-vcs/jj.git` | Fetch only. Its push URL is `/dev/null`, so a push fails fast. Never push colony changes here. |

List them with `jj git remote list` (jj ≥ 0.48 removed the bare `jj remote`
subcommand). Manage the checkout with jj (`jj -R jj-tool ...` or the jjant MCP
tools), never raw `git`.

## Keeping the remotes in sync

1. `jj git fetch --remote upstream` (read-only), then move `main` — use
   `jjant-kit/scripts/update-jj.sh`, which rebases the colony delta, builds,
   publishes the immutable artifactbundle and re-pins Madamina.
2. Push `main` to `origin` and then `github`:
   `jj git push --bookmark main --remote origin` (then `--remote github`).
   jj pushes with force-with-lease semantics: the remote moves only if it is where
   jj last fetched it. The two pushes are sequential, not atomic — if the second
   fails, retry that push; do not rebuild or republish the immutable artifact.
3. Track the remote bookmark (`jj bookmark track main@origin` after the first
   fetch) and keep `revset-aliases."trunk()"` pointed at `main@origin` once it
   exists, so pushed history is immutable.

Note: GitHub rejects pushes that would publish a private email (GH007), so colony
commits pushed to `github` use the account's `users.noreply.github.com` identity
for author and committer.
