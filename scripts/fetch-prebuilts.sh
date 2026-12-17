#!/usr/bin/env bash
#
# Stage device prebuilts into device/xiaomi/ruan_dizi/prebuilt/ so BoardConfig.mk
# finds TARGET_PREBUILT_KERNEL and the vendor modules.
#
# Sources (synced by repo via .repo/local_manifests/pbrp-ruan-dizi.xml):
#   kernel/xiaomi/ruan-6.6        -> kernel Image (Linux 6.6)
#   device/xiaomi/ruan-kernel     -> prebuilt 6.6 Image + dtb fallback
#   vendor/xiaomi/ruan            -> vendor blobs / firmware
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

mkdir -p "$PREBUILT/kernel" \
         "$PREBUILT/vendor/firmware" \
         "$PREBUILT/vendor/lib/modules"

# ---------------------------------------------------------------------------
# Kernel: prefer the prebuilt 6.6 Image/dtb from the ruan-kernel tree, then
# fall back to the kernel tree's arch/arm64/boot/Image.
# ---------------------------------------------------------------------------
KERNEL_SRC=""
for cand in \
    "$ROOT/device/xiaomi/ruan-kernel/prebuilt/kernel/Image" \
    "$ROOT/kernel/xiaomi/ruan-6.6/out/arch/arm64/boot/Image" \
    "$ROOT/kernel/xiaomi/ruan-6.6/arch/arm64/boot/Image"; do
    if [ -f "$cand" ]; then KERNEL_SRC="$cand"; break; fi
done

if [ -n "$KERNEL_SRC" ]; then
    cp "$KERNEL_SRC" "$PREBUILT/kernel/Image"
    echo "I: staged kernel -> $PREBUILT/kernel/Image (from $KERNEL_SRC)"
else
    echo "W: no prebuilt kernel found - TARGET_PREBUILT_KERNEL will be missing"
fi

# Copy any dtb from the ruan-kernel tree.
if [ -d "$ROOT/device/xiaomi/ruan-kernel/prebuilt" ]; then
    cp -r "$ROOT/device/xiaomi/ruan-kernel/prebuilt/." "$PREBUILT/" 2>/dev/null || true
    echo "I: copied ruan-kernel prebuilts"
fi

# ---------------------------------------------------------------------------
# Vendor modules: copy staged modules (if present) into per-version dirs.
# ---------------------------------------------------------------------------
if [ -d "$ROOT/vendor/xiaomi/ruan/vendor/lib/modules" ]; then
    for moddir in "$ROOT/vendor/xiaomi/ruan/vendor/lib/modules/"*; do
        [ -d "$moddir" ] || continue
        ver="$(basename "$moddir")"
        mkdir -p "$PREBUILT/vendor/lib/modules/$ver"
        cp -r "$moddir/." "$PREBUILT/vendor/lib/modules/$ver/" 2>/dev/null || true
        echo "I: staged modules for $ver"
    done
fi

# ---------------------------------------------------------------------------
# Firmware blobs from the vendor tree.
# ---------------------------------------------------------------------------
if [ -d "$ROOT/vendor/xiaomi/ruan/proprietary/etc/firmware" ]; then
    cp -r "$ROOT/vendor/xiaomi/ruan/proprietary/etc/firmware/." \
        "$PREBUILT/vendor/firmware/" 2>/dev/null || true
    echo "I: staged vendor firmware"
fi

echo "I: prebuilts staged at $PREBUILT"
