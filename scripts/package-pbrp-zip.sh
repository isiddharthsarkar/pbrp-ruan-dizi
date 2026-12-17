#!/usr/bin/env bash
#
# Package the PBRP flashable zip with recovery.img + ALL addons bundled.
#
#   bash scripts/package-pbrp-zip.sh <recovery.img> <output.zip>
#
# The zip follows PBRP's official convention:
#   PBRP-<device>-<version>-<date>-<time>-<OFFICIAL/UNOFFICIAL>.zip
#
# Zip contents:
#   META-INF/com/google/android/updater-script  (flashes recovery.img + all addons)
#   recovery.img                                (the recovery image)
#   addons/Magisk.apk                           (Magisk root APK)
#   addons/ndk_tools.tar                        (NDK/recovery tools)
#
# When flashed, the updater-script installs recovery + all addons in one go.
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
ADDONS_DIR="$DEV/recovery/addons"

# PBRP version (android-12.1 branch = PBRP 4.0)
PBRP_VERSION="${PBRP_VERSION:-4.0}"
PBRP_DEVICE="${PBRP_DEVICE:-RUAN-DIZI}"
PBRP_BUILD_TYPE="${PBRP_BUILD_TYPE:-UNOFFICIAL}"
BUILD_TIME="${PBRP_BUILD_TIME:-$(date +%Y%m%d_%H%M%S)}"

# Build temp staging directory
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

META_DIR="$STAGE/META-INF/com/google/android"
ADDON_STAGE="$STAGE/addons"

mkdir -p "$META_DIR" "$ADDON_STAGE"

# Copy updater-script (contains recovery flash + all addon logic)
cp "$ADDONS_DIR/updater-script" "$META_DIR/updater-script"

# Copy recovery image
cp "$RECOVERY_IMG" "$STAGE/recovery.img"

# Copy addon files referenced by the updater-script (only if they exist).
if [ -f "$ADDONS_DIR/Magisk.apk" ]; then
    cp "$ADDONS_DIR/Magisk.apk" "$ADDON_STAGE/Magisk.apk"
    echo "I: Included Magisk.apk in flashable zip"
fi
if [ -f "$ADDONS_DIR/busybox" ]; then
    cp "$ADDONS_DIR/busybox" "$ADDON_STAGE/busybox"
    echo "I: Included busybox in flashable zip"
fi
if [ -f "$ADDONS_DIR/ndk_tools.tar" ]; then
    cp "$ADDONS_DIR/ndk_tools.tar" "$ADDON_STAGE/ndk_tools.tar"
    echo "I: Included ndk_tools.tar in flashable zip"
fi

# Only include addons/ directory if it has files.
if [ -n "$(ls -A "$ADDON_STAGE" 2>/dev/null)" ]; then
    ADDONS_ARG="addons/"
else
    ADDONS_ARG=""
fi

# Package the zip
# shellcheck disable=SC2086
cd "$STAGE"
zip -r "$OUTPUT_ZIP" META-INF recovery.img $ADDONS_ARG

echo "I: Packaged flashable zip (with all addons bundled): $OUTPUT_ZIP"
ls -la "$OUTPUT_ZIP"
