#
# Copyright 2017 The Android Open Source Project
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Unified recovery for the Redmi Pad Pro (dizi, WiFi) and Redmi Pad Pro 5G
# (ruan). Both are Qualcomm SM7435 ("parrot") hardware with or without a 5G
# modem, so a single recovery image serves all variants. Build targets:
#
#   lunch pbrp_ruan_dizi-eng     # unified build (recommended)
#   lunch pbrp_ruan-eng          # alias for the unified image (ruan identity)
#   lunch pbrp_dizi-eng          # alias for the unified image (dizi identity)
#
# At runtime, recovery/root/system/bin/set-device-codename.sh sets
# ro.product.device / ro.build.product to ruan (5G) or dizi (WiFi) based on
# the installed firmware, so AnyKernel3 and ROM zips flash cleanly on either
# variant from the very same image.

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/pbrp_ruan_dizi.mk \
    $(LOCAL_DIR)/pbrp_ruan.mk \
    $(LOCAL_DIR)/pbrp_dizi.mk

# The menu list contains every valid lunch target for this tree.
COMMON_LUNCH_CHOICES := \
    pbrp_ruan_dizi-eng \
    pbrp_ruan_dizi-userdebug \
    pbrp_ruan_dizi-user \
    pbrp_ruan-eng \
    pbrp_ruan-userdebug \
    pbrp_ruan-user \
    pbrp_dizi-eng \
    pbrp_dizi-userdebug \
    pbrp_dizi-user
