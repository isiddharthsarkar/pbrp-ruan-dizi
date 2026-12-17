#!/usr/bin/env bash
#
# Package the PBRP flashable zip from the built recovery.img.
#
#   bash scripts/package-pbrp-zip.sh <recovery.img> <output.zip>
#
# The zip follows PBRP's official convention:
#   PBRP-<device>-<version>-<date>-<time>-<OFFICIAL/UNOFFICIAL>.zip
#
# Zip contents:
#   META-INF/com/google/android/updater-script  (flashes recovery.img)
#   recovery.img                                (the recovery image)
#
# SPDX-License-Identifier: Apache-2.0
#
set -uo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: $0 <recovery.img> <output.zip>" >&2
    exit 1
fi

RECOVERY_IMG="$1"
OUTPUT_ZIP="$2"

if [ ! -f "$RECOVERY_IMG" ]; then
    echo "E: recovery image not found: $RECOVERY_IMG" >&2
    exit 1
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV="$ROOT/device/xiaomi/ruan_dizi"

# PBRP version (android-12.1 branch = PBRP 4.0)
PBRP_VERSION="${PBRP_VERSION:-4.0}"
PBRP_DEVICE="${PBRP_DEVICE:-RUAN-DIZI}"
PBRP_BUILD_TYPE="${PBRP_BUILD_TYPE:-UNOFFICIAL}"
BUILD_TIME="${PBRP_BUILD_TIME:-$(date +%Y%m%d_%H%M%S)}"

# Build temp staging directory
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

META_DIR="$STAGE/META-INF/com/google/android"
mkdir -p "$META_DIR"

# Copy updater-script
cp "$DEV/recovery/addons/updater-script" "$META_DIR/updater-script"

# Copy recovery.img
cp "$RECOVERY_IMG" "$STAGE/recovery.img"

# Package the zip
cd "$STAGE"
zip -r "$OUTPUT_ZIP" META-INF recovery.img

echo "I: Packaged flashable zip: $OUTPUT_ZIP"
ls -la "$OUTPUT_ZIP"
