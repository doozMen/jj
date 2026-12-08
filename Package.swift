// swift-tools-version:6.0
//
// Public SwiftPM manifest for the jj binary built from this fork.
//
// Consume the prebuilt, checksummed jj binary without building Rust yourself:
// either add this package as a dependency and use the `jj` binaryTarget, or copy
// the `.binaryTarget` stanza below straight into your own Package.swift.
//
// The url/checksum below point at the `org.tangled.repo.artifact` attached to the
// release tag on Tangled (served from the knot via com.atproto.sync.getBlob).
// The release workflow (.tangled/workflows/release-jj.yml) attaches a ready-made
// `Package.swift.snippet` with both values filled in to every `v*`/`jj-*` tag —
// prefer that snippet over editing this file by hand.
//
// The colony's internal authority for which jj ships remains leporello's private
// Madamina/Package.swift pin (artifacts.antping.dev); this manifest mirrors the
// same artifact in public, tag-attached form.

import PackageDescription

let package = Package(
  name: "jj",
  targets: [
    .binaryTarget(
      name: "jj",
      // https://<knot>/xrpc/com.atproto.sync.getBlob?did=<repoDid>&cid=<blobCid of jj-<version>.artifactbundle.zip on the tag>
      url: "https://knot1.tangled.sh/xrpc/com.atproto.sync.getBlob?did=REPLACE_REPO_DID&cid=REPLACE_BLOB_CID",
      // sha256 of jj-<version>.artifactbundle.zip (see the tag's .sha256 artifact)
      checksum: "REPLACE_SHA256")
  ]
)
