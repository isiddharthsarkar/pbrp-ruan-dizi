#!/usr/bin/env bash
#
# Package all PBRP addons into flashable zips.
#
#   bash scripts/package-addons-zips.sh <output_dir>
#
# Each addon directory under device/xiaomi/ruan_dizi/recovery/addons/
# contains an updater-script. This script packages each into a zip:
#
#   <addon_name>-<version>-<build_time>-UNOFFICIAL.zip
#
# SPDX-License-Identifier: Apache-2.0
#
set -uo pipefail

OUTPUT_DIR="${1:-artifacts}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ADDONS_DIR="$ROOT/device/xiaomi/ruan_dizi/recovery/addons"

PBRP_VERSION="${PBRP_VERSION:-4.0}"
PBRP_BUILD_TIME="${PBRP_BUILD_TIME:-$(date +%Y%m%d_%H%M%S)}"
PBRP_BUILD_TYPE="${PBRP_BUILD_TYPE:-UNOFFICIAL}"
PBRP_DEVICE="${PBRP_DEVICE:-RUAN-DIZI}"

mkdir -p "$OUTPUT_DIR"

if [ ! -d "$ADDONS_DIR" ]; then
    echo "W: addons directory not found: $ADDONS_DIR"
    exit 0
fi

for addon_dir in "$ADDONS_DIR"/*/; do
    [ -d "$addon_dir" ] || continue
    addon_name="$(basename "$addon_dir")"

    # Skip README.md (it's a file, not a directory)
    [ -f "$addon_dir/updater-script" ] || {
        echo "W: $addon_name has no updater-script, skipping"
        continue
    }

    # Create META-INF structure for the addon zip
    STAGE="$(mktemp -d)"
    trap 'rm -rf "$STAGE"' EXIT

    META_DIR="$STAGE/META-INF/com/google/android"
    mkdir -p "$META_DIR"

    cp "$addon_dir/updater-script" "$META_DIR/updater-script"

    # Package the addon zip
    ADDON_ZIP="$OUTPUT_DIR/${addon_name}-${PBRP_VERSION}-${PBRP_BUILD_TIME}-${PBRP_BUILD_TYPE}.zip"
    (cd "$STAGE" && zip -r "$ADDON_ZIP" META-INF)

    echo "I: Packaged addon: $ADDON_ZIP"
    ls -la "$ADDON_ZIP"
done

echo "I: All addons packaged in $OUTPUT_DIR"
