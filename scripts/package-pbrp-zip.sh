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
#   addons/remove_lockscreen_pass.sh            (bundled lockscreen-removal script)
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

# Resolve the output path to an absolute path BEFORE cd'ing into the
# staging directory below. Callers pass a relative path such as
# artifacts/PBRP-....zip; after `cd "$STAGE"` a relative OUTPUT_ZIP would
# point inside the temp staging dir and the finished zip would be deleted
# by the EXIT trap instead of landing in the caller's directory.
case "$OUTPUT_ZIP" in
    /*) ;;
    *) OUTPUT_ZIP="$PWD/$OUTPUT_ZIP" ;;
esac
mkdir -p "$(dirname "$OUTPUT_ZIP")"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV="$ROOT/device/xiaomi/ruan_dizi"
ADDONS_DIR="$DEV/recovery/addons"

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

# Copy addon files referenced by the updater-script.
# The updater-script extracts addons/Magisk.apk unconditionally via
# package_extract_file(), which ABORTS the whole flash if the file is
# missing from the zip -- so a missing Magisk.apk must fail packaging
# here, not silently produce an unflashable zip. (fetch-prebuilts.sh
# stages it and already fails loudly if the download fails.)
if [ ! -f "$ADDONS_DIR/Magisk.apk" ]; then
    echo "E: $ADDONS_DIR/Magisk.apk not found." >&2
    echo "E: Run scripts/fetch-prebuilts.sh first (it downloads Magisk.apk)." >&2
    exit 1
fi
cp "$ADDONS_DIR/Magisk.apk" "$ADDON_STAGE/Magisk.apk"
echo "I: Included Magisk.apk in flashable zip"

# Bundle the lockscreen-removal script from the device tree so the bundled
# updater-script can run it from /tmp regardless of which recovery is used
# to flash the zip (the script does not exist in a stock/other recovery).
LOCKSCREEN_SRC="$DEV/recovery/root/system/bin/remove-lockscreen-pass.sh"
if [ ! -f "$LOCKSCREEN_SRC" ]; then
    echo "E: lockscreen script not found: $LOCKSCREEN_SRC" >&2
    exit 1
fi
cp "$LOCKSCREEN_SRC" "$ADDON_STAGE/remove_lockscreen_pass.sh"
echo "I: Included remove_lockscreen_pass.sh in flashable zip"

# Bundle the Speed Up module payload (by Siddharth_Sarkar) the same way:
# the updater-script extracts addons/clearall.sh unconditionally, so a
# missing payload must fail packaging here, not abort the flash on-device.
SPEEDUP_SRC="$ADDONS_DIR/SpeedUp/Script/clearall.sh"
if [ ! -f "$SPEEDUP_SRC" ]; then
    echo "E: Speed Up payload not found: $SPEEDUP_SRC" >&2
    exit 1
fi
cp "$SPEEDUP_SRC" "$ADDON_STAGE/clearall.sh"
echo "I: Included Speed Up clearall.sh in flashable zip"

# Package the zip (OUTPUT_ZIP was made absolute above, before the cd).
cd "$STAGE"
zip -r "$OUTPUT_ZIP" META-INF recovery.img addons/

echo "I: Packaged flashable zip (with all addons bundled): $OUTPUT_ZIP"
ls -la "$OUTPUT_ZIP"
