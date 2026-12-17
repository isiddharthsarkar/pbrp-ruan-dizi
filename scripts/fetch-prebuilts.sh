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
# Sources (cloned on-demand, not synced via repo manifest):
#   https://github.com/noble6/device_xiaomi_ruan-6.6          (reference configs)
#   https://github.com/noble6/vendor_xiaomi_ruan-6.6          (vendor blobs)
#   https://github.com/noble6/kernel_xiaomi_ruan-6.6          (Linux 6.6 kernel)
#   https://github.com/noble6/toffee_kernel_xiaomi_ruan       (toffee 6.6 kernel)
#   https://github.com/noble6/device_xiaomi_ruan-kernel-6.6   (prebuilt kernel + dtbo) [synced via manifest]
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

clone_if_missing "https://github.com/noble6/device_xiaomi_ruan-6.6.git" \
    "$TMP/device_xiaomi_ruan-6.6" "axion"
clone_if_missing "https://github.com/noble6/vendor_xiaomi_ruan-6.6.git" \
    "$TMP/vendor_xiaomi_ruan-6.6" "axion"
clone_if_missing "https://github.com/noble6/kernel_xiaomi_ruan-6.6.git" \
    "$TMP/kernel_xiaomi_ruan-6.6" "axion"
clone_if_missing "https://github.com/noble6/toffee_kernel_xiaomi_ruan.git" \
    "$TMP/toffee_kernel_xiaomi_ruan" "main"

# ---------------------------------------------------------------------------
# Kernel: prefer the prebuilt 6.6 Image/dtb from the ruan-kernel tree (synced
# via repo manifest), then fall back to a cloned kernel tree.
# ---------------------------------------------------------------------------
KERNEL_SRC=""
for cand in \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/kernel/Image" \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/Image" \
    "$TMP/kernel_xiaomi_ruan-6.6/out/arch/arm64/boot/Image" \
    "$TMP/kernel_xiaomi_ruan-6.6/arch/arm64/boot/Image" \
    "$TMP/toffee_kernel_xiaomi_ruan/out/arch/arm64/boot/Image" \
    "$TMP/toffee_kernel_xiaomi_ruan/arch/arm64/boot/Image"; do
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
# Stage addon files for the flashable zip (Magisk, BusyBox, NDK tools).
# These are downloaded on-demand and included in the single flashable zip
# so flashing once installs recovery + all addons.
# ---------------------------------------------------------------------------
ADDON_STAGE="$DEV/recovery/addons"
mkdir -p "$ADDON_STAGE"

# Download Magisk.apk (latest stable)
MAGISK_APK="$ADDON_STAGE/Magisk.apk"
if [ ! -f "$MAGISK_APK" ]; then
    echo "I: Downloading Magisk APK..."
    if curl -fsSL -o "$MAGISK_APK" "https://github.com/topjohnwu/Magisk/releases/latest/download/Magisk.apk" 2>/dev/null; then
        echo "I: Magisk APK staged -> $MAGISK_APK"
    else
        echo "W: could not download Magisk APK - addon will be skipped in flashable zip"
        rm -f "$MAGISK_APK"
    fi
fi

# Download BusyBox (static arm64 binary)
BUSYBOX="$ADDON_STAGE/busybox"
if [ ! -f "$BUSYBOX" ]; then
    echo "I: Downloading BusyBox..."
    if curl -fsSL -o "$BUSYBOX" "https://busybox.net/downloads/binaries/1.36.1-defconfig-multiarch-musl/busybox-aarch64" 2>/dev/null; then
        chmod +x "$BUSYBOX"
        echo "I: BusyBox staged -> $BUSYBOX"
    else
        echo "W: could not download BusyBox - some addon steps will be skipped"
        rm -f "$BUSYBOX"
    fi
fi

# Create ndk_tools.tar from available system tools
NDK_TAR="$ADDON_STAGE/ndk_tools.tar"
if [ ! -f "$NDK_TAR" ]; then
    echo "I: Creating ndk_tools.tar..."
    NDK_STAGE="$(mktemp -d)"
    for tool in fstrim buffff e2fsck; do
        if tool_path="$(command -v "$tool" 2>/dev/null)"; then
            cp "$tool_path" "$NDK_STAGE/" 2>/dev/null || true
        fi
    done
    if [ "$(ls -A "$NDK_STAGE" 2>/dev/null)" ]; then
        (cd "$NDK_STAGE" && tar -cf "$NDK_TAR" .)
        echo "I: ndk_tools.tar staged -> $NDK_TAR"
    else
        echo "W: no NDK tools found on host - ndk_tools.tar will be empty"
        tar -cf "$NDK_TAR" -T /dev/null 2>/dev/null || true
    fi
    rm -rf "$NDK_STAGE"
fi

echo "I: addons staged at $ADDON_STAGE"
