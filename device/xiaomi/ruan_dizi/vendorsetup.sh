#!/usr/bin/env bash
#
# vendorsetup.sh for the Pitch Black Recovery unified tree (ruan + dizi).
# Sourced by envsetup.sh before lunch. Exports the PBRP build variables and
# lets CI/manual builds select ruan, dizi or the unified ruan_dizi target.
#
# SPDX-License-Identifier: Apache-2.0
#

# Products supported by this unified tree. ruan/dizi/ruan_dizi are all
# accepted so a legacy lunch target or an installed ROM identity matches.
FDEVICES="ruan_dizi ruan dizi"

# PBRP manifest branch (android-12.1 is the validated line; override via
# PBRP_BRANCH=android-13.0 etc. before sourcing).
PBRP_BRANCH="${PBRP_BRANCH:-android-12.1}"
export PBRP_BRANCH

# Always return success; a non-zero status would abort the build under set -e.
true
