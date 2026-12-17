#!/usr/bin/env bash
#
# Publish a Pitch Black Recovery GitHub Release from staged artifacts.
#
# Expected env (set by .github/workflows/publish-release.yml):
#   GH_TOKEN, RELEASE_TAG, RELEASE_TITLE, RELEASE_TARGET,
#   PRERELEASE, GENERATE_NOTES, RECREATE, ARTIFACT_DIR
#
# SPDX-License-Identifier: Apache-2.0
#
set -euo pipefail

IMG_DIR="${ARTIFACT_DIR:-dist}"
RELEASE_TAG="${RELEASE_TAG:?RELEASE_TAG is required}"
RELEASE_TITLE="${RELEASE_TITLE:-PitchBlack Release}"
RELEASE_TARGET="${RELEASE_TARGET:-}"
PRERELEASE="${PRERELEASE:-true}"
GENERATE_NOTES="${GENERATE_NOTES:-true}"
RECREATE="${RECREATE:-false}"

IMG="$(ls "$IMG_DIR"/*.img | head -n 1)"
[ -n "$IMG" ] || { echo "E: no .img artifact in $IMG_DIR" >&2; exit 1; }

# Build the gh release create command.
ARGS=(
  release create "$RELEASE_TAG"
  --title "$RELEASE_TITLE"
)
[ "$GENERATE_NOTES" = "true" ] && ARGS+=(--generate-notes)
[ "$PRERELEASE" = "true" ] && ARGS+=(--prerelease)
[ -n "$RELEASE_TARGET" ] && ARGS+=(--target "$RELEASE_TARGET")

# If recreating, delete the existing release/tag first so the latest build
# always replaces the previous one.
if [ "$RECREATE" = "true" ]; then
    echo "I: recreating release $RELEASE_TAG (deleting existing if present)"
    gh release delete "$RELEASE_TAG" --yes 2>/dev/null || true
    git -C "$GITHUB_WORKSPACE" push --delete origin "$RELEASE_TAG" 2>/dev/null || true
fi

echo "I: creating release $RELEASE_TAG"
gh release create "${ARGS[@]}"

echo "I: uploading asset $(basename "$IMG")"
gh release upload "$RELEASE_TAG" "$IMG" --clobber

echo "I: release published:"
gh release view "$RELEASE_TAG" --repo "$GITHUB_REPOSITORY" --json url,tagName,isPrerelease,assets
