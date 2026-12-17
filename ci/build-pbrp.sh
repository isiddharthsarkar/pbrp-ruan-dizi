#!/usr/bin/env bash
#
# Build Pitch Black Recovery for the unified ruan/dizi (RUAN-DIZI) target.
#
#   PBRP_BRANCH=android-12.1 PRODUCT=pbrp_ruan_dizi ./ci/build-pbrp.sh
#
# Stages:
#   1. envsetup + lunch
#   2. compile with clang (-j4 by default, overridable via J_VAL)
#   3. package the recovery image
#
# SPDX-License-Identifier: Apache-2.0
#
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=ci/config.sh
source "$ROOT/ci/config.sh"

[ -d "$PBRP_SOURCE" ] || { echo "E: $PBRP_SOURCE not found - repo sync first" >&2; exit 1; }

cd "$PBRP_SOURCE"

echo "=== PBRP build: $PRODUCT ($DEVICE) ==="
echo "PBRP_BRANCH=$PBRP_BRANCH  PBRP_VERSION=$PBRP_VERSION  J_VAL=$J_VAL  CLANG=$CLANG"
echo "PBRP_BUILD_TIME=$PBRP_BUILD_TIME"
free -h || true
nproc --all || true

# Re-source envsetup so `mka`/`lunch` shell functions exist in this process.
set +eu
# shellcheck disable=SC1091
source build/envsetup.sh

# Lunch the unified product (pbrp_ruan, pbrp_dizi and pbrp_ruan_dizi all
# build the same single image; the runtime codename is detected by
# recovery/root/system/bin/set-device-codename.sh).
lunch "${PRODUCT}-eng" || { echo "E: lunch $PRODUCT-eng failed" >&2; exit 1; }
set -e

if [ "${TARGET_PRODUCT:-}" != "$PRODUCT" ]; then
    echo "E: lunch did not select $PRODUCT (TARGET_PRODUCT=${TARGET_PRODUCT:-unset})" >&2
    exit 1
fi

# PBRP's vendor/pb/config/common.mk does not create the ramdisk staging
# directory out/target/product/<device>/root/ that the recovery-image
# packaging step rsyncs FROM. Without it the build reaches ~99% and then
# fails with: rsync: link_stat ".../root" failed: No such file or directory.
# Create it empty up front (the packaging step copies the device
# recovery/root/ overlay into it afterwards), so recovery.img is built
# properly by mkbootimg instead of relying on the fallback below.
mkdir -p "$OUT/root"

# Tame soong peak RAM (Go analysis) - GOMEMLIMIT + GOGC.
export GOMEMLIMIT="${GOMEMLIMIT:-5GiB}"
export GOGC="${GOGC:-50}"
echo "I: GOMEMLIMIT=$GOMEMLIMIT GOGC=$GOGC"

# Single clang compile invocation. J_VAL defaults to -j4 as requested.
# shellcheck disable=SC2086
set +e
mka $BUILD_TARGETS $J_VAL
BUILD_STATUS=$?
set -e

# Fallback only: if mka still failed at the final packaging step but
# produced ramdisk.img, copy it to recovery.img so packaging can proceed.
# NOTE: a raw ramdisk is NOT a boot image -- verify the ANDROID! magic
# below and fail loudly rather than ship an unbootable recovery.img.
# With the $OUT/root staging directory created above, the normal
# mkbootimg path should succeed and this fallback should never trigger.
if [ $BUILD_STATUS -ne 0 ]; then
    echo "W: mka failed with status $BUILD_STATUS"
    if [ ! -f "$OUT/recovery.img" ] && [ -f "$OUT/recovery.image" ]; then
        echo "I: Copying recovery.image to recovery.img"
        cp "$OUT/recovery.image" "$OUT/recovery.img"
    elif [ ! -f "$OUT/recovery.img" ] && [ -f "$OUT/ramdisk.img" ]; then
        echo "I: Copying ramdisk.img to recovery.img"
        cp "$OUT/ramdisk.img" "$OUT/recovery.img"
    elif [ ! -f "$OUT/recovery.img" ]; then
        echo "E: Neither recovery.img, recovery.image nor ramdisk.img found" >&2
        exit 1
    fi
fi

# Verify the result is a real Android boot image (mkbootimg output starts
# with the "ANDROID!" magic). A raw ramdisk copied by the fallback above
# does not, and flashing it to the recovery partition would not boot.
if [ "$(head -c 8 "$OUT/recovery.img" 2>/dev/null)" != "ANDROID!" ]; then
    echo "E: $OUT/recovery.img is not a valid Android boot image (bad magic)." >&2
    echo "E: Refusing to package an unbootable recovery image." >&2
    exit 1
fi

echo "I: compile complete -> $OUT/recovery.img"
