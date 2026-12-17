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

# Build variant selection. FOX_BUILD_DEVICE is honoured by CI so a single
# unified image can be tagged/released as ruan or dizi.
export FOX_BUILD_DEVICE="${FOX_BUILD_DEVICE:-ruan_dizi}"

# Virtual A/B device with a real recovery partition (Redmi Pad Pro firmware).
export FOX_VIRTUAL_AB_DEVICE=1
export FOX_AB_DEVICE=1

# The stock firmware uses KeyMint (Android 14) but still exposes Keymaster 4.1.
export OF_DEFAULT_KEYMASTER_VERSION=4.1

export FOX_VANILLA_BUILD=1
export FOX_ENABLE_APP_MANAGER=1
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"

# Shell / userland tools.
export FOX_USE_BASH_SHELL=1
export FOX_ASH_IS_BASH=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_LZ4_BINARY=1
export FOX_USE_SED_BINARY=1
export FOX_USE_XZ_UTILS=1
export FOX_USE_ZSTD_BINARY=1
export FOX_USE_DATE_BINARY=1
export FOX_USE_BUSYBOX_BINARY=1
export FOX_DELETE_AROMAFM=1
export FOX_USE_UPDATED_MAGISKBOOT=1
export FOX_MOVE_MAGISK_INSTALLER_TO_RAMDISK=1

# Keep settings and logs on /data, misc files on /sdcard.
export FOX_SETTINGS_ROOT_DIRECTORY=/data/recovery
export FOX_MISCELLANEOUS_ROOT_DIRECTORY=/sdcard

# KernelSU / SukiSU support.
export FOX_ENABLE_KERNELSU_SUPPORT=1
export FOX_ENABLE_KERNELSU_NEXT_SUPPORT=1
export FOX_ENABLE_SUKISU_SUPPORT=1

# Always return success; a non-zero status would abort the build under set -e.
true
