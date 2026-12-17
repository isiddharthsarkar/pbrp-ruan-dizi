#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Pitch Black Recovery settings shared by ruan (5G) and dizi (WiFi).

# ---------------------------------------------------------------------------
# Screen
# ---------------------------------------------------------------------------
# The NT36532 panel is natively 1600x2560 (portrait). The tablet UI is rotated
# 90 deg to 2560x1600 landscape (see BoardConfig.mk TW_ROTATION).
OF_SCREEN_H := 1728

OF_STATUS_H := 72
OF_HIDE_NOTCH := 0
OF_STATUS_INDENT_LEFT := 24
OF_STATUS_INDENT_RIGHT := 24
OF_ALLOW_DISABLE_NAVBAR := 0
OF_USE_GREEN_LED := 0

# ---------------------------------------------------------------------------
# General
# ---------------------------------------------------------------------------
OF_QUICK_BACKUP_LIST := /boot;/data;
OF_ENABLE_LPTOOLS := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_OPTIONS_LIST_NUM := 9

# A/B device that still has a real recovery partition.
OF_AB_DEVICE_WITH_RECOVERY_PARTITION := 1

# ---------------------------------------------------------------------------
# Data / storage
# ---------------------------------------------------------------------------
OF_UNBIND_SDCARD_F2FS := 1
OF_WIPE_METADATA_AFTER_DATAFORMAT := 1
OF_LOOP_DEVICE_ERRORS_TO_LOG := 1
OF_FORCE_CASEFOLDING := 1

# ---------------------------------------------------------------------------
# Image / tools
# ---------------------------------------------------------------------------
OF_USE_LZ4_COMPRESSION := 1
OF_ENABLE_ALL_PARTITION_TOOLS := 1
OF_ENABLE_USB_STORAGE := 1
OF_ENABLE_FRP_ADDON := 1
OF_USE_DMCTL := 1
OF_BLOCK_OPERATIONS_AFTER_ROM_FLASH := 1

# ---------------------------------------------------------------------------
# Maintainer / about page
# ---------------------------------------------------------------------------
OF_MAINTAINER := PitchBlack Recovery Project

# ---------------------------------------------------------------------------
# Product identity (unified ruan_dizi product; overridden by the ruan/dizi
# alias products below)
# ---------------------------------------------------------------------------
PRODUCT_PLATFORM := parrot
PRODUCT_RELEASE_NAME := ruan_dizi
PRODUCT_DEVICE := ruan_dizi
PRODUCT_NAME := pbrp_ruan_dizi
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Pad Pro / POCO Pad
PRODUCT_MANUFACTURER := Xiaomi
