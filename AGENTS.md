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
| `origin` | `git@tangled.org:promptping.ai/jj` (SSH via the 1Password agent, bookmark `ssh://git@tangled.org`) | Canonical public fork on Tangled. Create it in the Tangled website first (a local remote does not create it) — as a **fork of `https://github.com/jj-vcs/jj`** so the record keeps the GitHub original as its `source`; an empty repo also accepts pushes. |
| `github` | `https://github.com/doozMen/jj.git` | HTTPS mirror of our fork, retained because upstream jj-vcs only takes PRs on GitHub. Not the home of the fork. |
| `upstream` | `https://github.com/jj-vcs/jj.git` | The original, which stays on GitHub. Fetch only: its push URL is `/dev/null`, so a push fails fast. Never push colony changes here. |

Note: `tangled-cli repo fork <owner>/<name>` in the vendored CLI forks a repo that
already lives on Tangled; forking *from GitHub* is the Tangled website flow. The
vendored CLI also calls the retired `sh.tangled.*` XRPC namespace — the deployed
knot answers `org.tangled.*` — so its `repo create`/`fork` 404 until it is updated;
the website or a patched CLI is the way in.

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

## Releasing a public artifact on Tangled (spindle)

`.tangled/workflows/release-jj.yml` runs on `v*`/`jj-*` tag pushes on a macOS
Namespace machine: it builds `jj`, assembles the same SE-0305
`jj-<version>.artifactbundle.zip` that colony-release publishes to ant-archive
(`jj.artifactbundle/info.json` + `jj-<version>-macos-arm64/jj`), and attaches
the zip, its `.sha256`, and a ready-made `Package.swift.snippet` to the tag as
`org.tangled.repo.artifact` records. The zip is publicly downloadable from the
knot: `https://<knot>/xrpc/com.atproto.sync.getBlob?did=<repoDid>&cid=<blobCid>`.

The root `Package.swift` is the public consumer manifest: a `.binaryTarget` for
`jj` pointing at that getBlob URL + checksum (placeholders until the first tag;
each tag carries the filled-in snippet). Anyone can then consume jj in a
sandboxed app exactly like leporello does — pin url+checksum, copy the binary
into the app bundle, inherit-sign it.

One-time setup, all on the website/CLI (the vendored tangled-cli cannot do these
against the deployed knot — it speaks the retired `sh.tangled.*` namespace):

1. Create the repo on tangled.org (`promptping.ai/jj`, fork of `jj-vcs/jj`).
2. Repo Settings → Pipelines: enable the Tangled spindle; add secrets
   `RELEASE_HANDLE` + `RELEASE_APP_PASSWORD` (a PDS app password for that account).
3. Namespace workspace: `nsc auth trust-relationships add` trusting the spindle's
   OIDC issuer (docs: Spindles → Engines → Namespace); provide a macOS machine and
   set `namespace.workspace` in the workflow.
4. Tag a release on colony `main` (`jj-0.48.0`) and push the tag:
   `jj git push --remote origin --tag jj-0.48.0` — the push validates the workflow
   file, then the run attaches the artifacts to the tag.
