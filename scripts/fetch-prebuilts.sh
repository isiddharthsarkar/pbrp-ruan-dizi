#!/usr/bin/env bash
#
# Stage device prebuilts into device/xiaomi/ruan_dizi/prebuilt/ so BoardConfig.mk
# finds TARGET_PREBUILT_KERNEL and the vendor modules.
#
# The noble6 device/vendor/kernel trees are cloned to a TEMP location (outside
# the PBRP source tree) so their LineageOS *.bp / Android.bp files never enter
# PBRP's Soong build system. Only the prebuilt kernel Image, dtb, vendor
# modules and firmware blobs are copied into device/xiaomi/ruan_dizi/prebuilt/.
#
# Sources:
#   https://github.com/noble6/device_xiaomi_ruan-kernel-6.6   (prebuilt kernel + dtbo) [synced via manifest]
#   https://github.com/noble6/vendor_xiaomi_ruan-6.6          (vendor blobs, cloned on-demand below)
# The noble6 kernel/device source trees are intentionally NOT cloned: they
# are Linux/LineageOS sources with no built Image, so cloning them (tens of
# thousands of files each) only wastes CI time and disk. The prebuilt 6.6
# kernel Image comes from the synced ruan-kernel tree.
#
# Modules are sorted into prebuilt/vendor/lib/modules/<major.minor>/ so a
# 5.10 and a 6.6 set can coexist; recovery loads the set matching the booted
# kernel.
#
# SPDX-License-Identifier: Apache-2.0
#
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEV="$ROOT/device/xiaomi/ruan_dizi"
PREBUILT="$DEV/prebuilt"
TMP="${TMPDIR:-/tmp}/pbrp-prebuilts-$$"

mkdir -p "$PREBUILT/kernel" \
         "$PREBUILT/vendor/firmware" \
         "$PREBUILT/vendor/lib/modules"

cleanup() {
    rm -rf "$TMP"
}
trap cleanup EXIT

# ---------------------------------------------------------------------------
# Clone noble6 repos to temp (outside the source tree) for prebuilt staging.
# ---------------------------------------------------------------------------
clone_if_missing() {
    local url="$1" dir="$2" branch="${3:-main}"
    if [ -d "$dir" ] && [ -d "$dir/.git" ]; then
        echo "I: $dir already present - reusing"
        return 0
    fi
    rm -rf "$dir"
    echo "I: Cloning $url ($branch) -> $dir ..."
    git clone --depth 1 -b "$branch" "$url" "$dir" 2>/dev/null || {
        echo "W: could not clone $url ($branch)"
        rm -rf "$dir"
        return 1
    }
}

# Work under TMP so these trees never enter PBRP's Soong build path.
mkdir -p "$TMP"

# Only the vendor tree is needed on-demand (firmware + module staging).
# Its *.bp files must stay out of the source tree (see header comment).
clone_if_missing "https://github.com/noble6/vendor_xiaomi_ruan-6.6.git" \
    "$TMP/vendor_xiaomi_ruan-6.6" "axion"

# ---------------------------------------------------------------------------
# Kernel: use the prebuilt 6.6 Image/dtb from the ruan-kernel tree (synced
# via the local manifest). The noble6 kernel source trees are not built
# here, so they contain no Image to fall back to and are not cloned.
# ---------------------------------------------------------------------------
KERNEL_SRC=""
for cand in \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/kernel/Image" \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/Image"; do
    if [ -f "$cand" ]; then KERNEL_SRC="$cand"; break; fi
done

if [ -n "$KERNEL_SRC" ]; then
    cp "$KERNEL_SRC" "$PREBUILT/kernel/Image"
    echo "I: staged kernel -> $PREBUILT/kernel/Image (from $KERNEL_SRC)"
else
    echo "W: no prebuilt kernel found - TARGET_PREBUILT_KERNEL will be missing"
fi

# Copy any dtb/dtbo from the ruan-kernel tree.
if [ -d "$ROOT/device/xiaomi/ruan-kernel/prebuilt" ]; then
    cp -r "$ROOT/device/xiaomi/ruan-kernel/prebuilt/." "$PREBUILT/" 2>/dev/null || true
    echo "I: copied ruan-kernel prebuilts"
fi

# ---------------------------------------------------------------------------
# Vendor modules: copy staged modules (if present) into per-version dirs.
# Check the cloned vendor tree and the ruan-kernel prebuilt tree.
# ---------------------------------------------------------------------------
for modroot in \
    "$TMP/vendor_xiaomi_ruan-6.6/vendor/lib/modules" \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/vendor/lib/modules"; do
    if [ -d "$modroot" ]; then
        for moddir in "$modroot/"*; do
            [ -d "$moddir" ] || continue
            ver="$(basename "$moddir")"
            mkdir -p "$PREBUILT/vendor/lib/modules/$ver"
            cp -r "$moddir/." "$PREBUILT/vendor/lib/modules/$ver/" 2>/dev/null || true
            echo "I: staged modules for $ver (from $moddir)"
        done
    fi
done

# ---------------------------------------------------------------------------
# Firmware blobs from the vendor tree.
# ---------------------------------------------------------------------------
if [ -d "$TMP/vendor_xiaomi_ruan-6.6/proprietary/etc/firmware" ]; then
    cp -r "$TMP/vendor_xiaomi_ruan-6.6/proprietary/etc/firmware/." \
        "$PREBUILT/vendor/firmware/" 2>/dev/null || true
    echo "I: staged vendor firmware"
fi

# Also copy firmware from device/xiaomi/ruan-kernel prebuilt if present.
if [ -d "$ROOT/device/xiaomi/ruan-kernel/prebuilt/vendor/firmware" ]; then
    cp -r "$ROOT/device/xiaomi/ruan-kernel/prebuilt/vendor/firmware/." \
        "$PREBUILT/vendor/firmware/" 2>/dev/null || true
    echo "I: staged kernel-tree firmware"
fi

echo "I: prebuilts staged at $PREBUILT"

# ---------------------------------------------------------------------------
# Stage addon files bundled into the single flashable zip.
# Only Magisk.apk is downloaded: the updater-script already uses the
# recovery's own toybox/busybox/fstrim binaries, so no external BusyBox
# binary (busybox.net publishes no aarch64 build at the old URL) and no
# host-arch "NDK tools" tarball (host binaries are x86_64 and cannot run
# on the arm64 device) are staged anymore.
# ---------------------------------------------------------------------------
ADDON_STAGE="$DEV/recovery/addons"
mkdir -p "$ADDON_STAGE"

# Download Magisk.apk (latest stable release asset, e.g. Magisk-v31.1.apk).
# NOTE: ".../releases/latest/download/Magisk.apk" is a 404 -- the asset is
# named Magisk-v<version>.apk, so resolve the real URL via the GitHub API.
# The bundled updater-script extracts addons/Magisk.apk unconditionally
# (package_extract_file aborts the flash if the file is missing from the
# zip), so fail loudly here instead of shipping a zip that cannot flash.
MAGISK_APK="$ADDON_STAGE/Magisk.apk"
magisk_ok=0
if curl -fsSL "https://api.github.com/repos/topjohnwu/Magisk/releases/latest" -o "$TMP/magisk-release.json" 2>/dev/null; then
    MAGISK_URL="$(python3 -c '
import json, sys
with open(sys.argv[1]) as f:
    rel = json.load(f)
for asset in rel.get("assets", []):
    name = asset.get("name", "")
    if name.startswith("Magisk-") and name.endswith(".apk"):
        print(asset["browser_download_url"])
        break
' "$TMP/magisk-release.json" 2>/dev/null || true)"
    if [ -n "${MAGISK_URL:-}" ] \
        && curl -fsSL -o "$MAGISK_APK.tmp" "$MAGISK_URL" 2>/dev/null \
        && [ "$(stat -c%s "$MAGISK_APK.tmp" 2>/dev/null || echo 0)" -gt 1000000 ] \
        && [ "$(head -c 2 "$MAGISK_APK.tmp" 2>/dev/null)" = "PK" ]; then
        mv "$MAGISK_APK.tmp" "$MAGISK_APK"
        magisk_ok=1
        echo "I: Magisk APK staged -> $MAGISK_APK"
    fi
fi
rm -f "$MAGISK_APK.tmp"
if [ "$magisk_ok" != 1 ]; then
    echo "E: could not stage a valid Magisk APK (see above)." >&2
    echo "E: The flashable zip references addons/Magisk.apk unconditionally," >&2
    echo "E: so aborting here rather than wasting a full compile on a broken zip." >&2
    exit 1
fi

echo "I: addons staged at $ADDON_STAGE"
