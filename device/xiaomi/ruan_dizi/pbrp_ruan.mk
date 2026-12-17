#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Lunch target: pbrp_ruan[-eng/-userdebug/-user]
# Builds the same unified ruan_dizi image but reports the ruan (5G) device
# identity at runtime via set-device-codename.sh.

$(call inherit-product, device/xiaomi/ruan_dizi/pbrp_ruan_dizi.mk)

PRODUCT_DEVICE := ruan
PRODUCT_NAME := pbrp_ruan
PRODUCT_RELEASE_NAME := ruan
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Pad Pro 5G
PRODUCT_MANUFACTURER := Xiaomi
