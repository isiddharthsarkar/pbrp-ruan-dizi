#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Pitch Black Recovery settings shared by ruan (5G) and dizi (WiFi).

# Standard PBRP/Omni product structure: the product makefile inherits the
# device makefile (which inherits vendor/pb/config/common.mk), then sets
# the product identity below.
$(call inherit-product, device/xiaomi/ruan_dizi/device.mk)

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
