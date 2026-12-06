# 0002: In-app updates through Sparkle

- Status: Accepted
- Date: 2026-12-06

## Context

Apple Say ships outside the Mac App Store as a Developer ID signed, notarized
app, installed from the Homebrew tap or the DMG. Updating meant leaving the
app to run `brew upgrade --cask apple-say` or download a new DMG.

macOS gives non-App Store apps no update API. Sparkle 2 is the de facto
updater for Developer ID apps: EdDSA-signed archives, a signed feed,
privileged installation through its own helper, and the standard update
alert. This mirrors the decision Sukiru made in its ADR 0015; the analysis
of alternatives (Homebrew/DMG only, first-party updater, Sparkle 2) is the
same and Sparkle 2 wins for the same reasons.

## Decision

Embed Sparkle 2.10.0 (`exact:`) in the app target only.

- The App menu has **Check for Apple Say Updates…**, and Settings mirrors
  Sparkle's automatic-check preference. Sparkle's standard alert is the only
  update UI. Debug builds never start the updater.
- The feed is a single `appcast.xml` on the latest GitHub release. Both the
  archive and the feed are EdDSA-signed (`SURequireSignedFeed`); the private
  key lives in the `SPARKLE_PRIVATE_KEY` release secret, backed up in
  Bitwarden Secrets Manager as `APPLE_SAY_SPARKLE_PRIVATE_KEY`.
- `CFBundleVersion` equals the marketing version so Sparkle can order
  releases.
- The release build removes Sparkle's XPC services, which only sandboxed
  apps need, and signs the remaining Sparkle executables with the Developer
  ID identity innermost first before the app is signed and notarized.
- The Homebrew cask does **not** declare `auto_updates true` yet: before
  users have had time to reach an updater-enabled release, the stanza would
  make `brew upgrade` skip installs that have no updater.

## Consequences

- Bumping Sparkle means changing the exact version in `Package.swift`.
- Losing the EdDSA key strands users on their current version.
- Users on releases before this ADR update once through Homebrew or the DMG.
- The first release with the updater cannot be tested end to end; the
  second one can, when the first offers and installs it.
