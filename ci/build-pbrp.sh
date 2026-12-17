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
echo "PBRP_BRANCH=$PBRP_BRANCH  J_VAL=$J_VAL  CLANG=$CLANG"
echo "PBRP_RELEASE_VERSION=$PBRP_RELEASE_VERSION  PBRP_BUILD_TIME=$PBRP_BUILD_TIME"
free -h || true
nproc --all || true

# Re-source envsetup so `mka`/`lunch` shell functions exist in this process.
set +eu
export FOX_BUILD_DEVICE="${FOX_BUILD_DEVICE:-$DEVICE}"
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

# Tame soong peak RAM (Go analysis) - GOMEMLIMIT + GOGC.
export GOMEMLIMIT="${GOMEMLIMIT:-5GiB}"
export GOGC="${GOGC:-50}"
echo "I: GOMEMLIMIT=$GOMEMLIMIT GOGC=$GOGC"

# Single clang compile invocation. J_VAL defaults to -j4 as requested.
# shellcheck disable=SC2086
mka $BUILD_TARGETS $J_VAL

echo "I: compile complete -> $OUT/recovery.img"
