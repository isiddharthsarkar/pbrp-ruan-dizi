#!/usr/bin/env bash
# Shared defaults for local and CI builds. Source this file; do not run it.

CI_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# PBRP manifest branch (android-12.1 is the validated line).
export PBRP_BRANCH="${PBRP_BRANCH:-android-12.1}"

# Where the PBRP source tree lives (synced via repo). repo init runs in the
# workspace root ($CI_ROOT), so the source tree is $CI_ROOT itself (not a
# pbrp/ subdirectory).
export PBRP_ROOT="${PBRP_ROOT:-$CI_ROOT}"
export PBRP_SOURCE="${PBRP_SOURCE:-$PBRP_ROOT}"

# Unified device tree inside the source tree. One product serves ruan+dizi.
export DEVICE_PATH="${DEVICE_PATH:-device/xiaomi/ruan_dizi}"

# Build selection. PRODUCT is the lunch target, DEVICE its codename.
export PRODUCT="${PRODUCT:-pbrp_ruan_dizi}"
export DEVICE="${DEVICE:-${PRODUCT#pbrp_}}"
export BUILD_TARGETS="${BUILD_TARGETS:-recoveryimage adbd}"

# PBRP version (android-12.1 branch = PBRP 4.0).
export PBRP_VERSION="${PBRP_VERSION:-4.0}"
export PBRP_BUILD_TYPE="${PBRP_BUILD_TYPE:-UNOFFICIAL}"

# Build timestamp for unique per-build filenames/tags: YYYYMMDD_HHMMSS
export PBRP_BUILD_TIME="${PBRP_BUILD_TIME:-$(date +%Y%m%d_%H%M%S)}"

# PBRP-style flashable zip name:
#   PBRP-<device>-<version>-<date>-<time>-<OFFICIAL/UNOFFICIAL>.zip
#   e.g. PBRP-RUAN-DIZI-4.0-20261217-143022-UNOFFICIAL.zip
export PBRP_ZIP_NAME="PBRP-${ASSET_DEVICE}-${PBRP_VERSION}-${PBRP_BUILD_TIME}-${PBRP_BUILD_TYPE}.zip"

# Name used in artifact file names. Build identifiers use ruan_dizi; the
# published files are labelled RUAN-DIZI.
export ASSET_DEVICE="${ASSET_DEVICE:-RUAN-DIZI}"

# Build tuning.
export ALLOW_MISSING_DEPENDENCIES=true
# NOTE: ccache is NOT used with Android Soong builds — the build system
# explicitly disallows ccache in the compiler PATH (see
# https://android.googlesource.com/platform/build/+/master/Changes.md#PATH_Tools).
# Do not set USE_CCACHE=1; it will break the build.
NPROC="$(nproc --all 2>/dev/null || echo 4)"
export J_VAL="${J_VAL:--j$NPROC}"

# clang toolchain. PBRP builds with clang by default; force it here and pin
# -j4 as requested for the recovery compile.
export CLANG_TRIPLE="${CLANG_TRIPLE:-aarch64-linux-gnu-}"
export CLANG="${CLANG:-clang}"
export CCC_CLANG="${CCC_CLANG:-clang}"
