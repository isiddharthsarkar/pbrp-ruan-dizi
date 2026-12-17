#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Lunch target: pbrp_dizi[-eng/-userdebug/-user]
# Builds the same unified ruan_dizi image but reports the dizi (WiFi) device
# identity at runtime via set-device-codename.sh.

$(call inherit-product, device/xiaomi/ruan_dizi/pbrp_ruan_dizi.mk)

PRODUCT_DEVICE := dizi
PRODUCT_NAME := pbrp_dizi
PRODUCT_RELEASE_NAME := dizi
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Pad Pro / POCO Pad
PRODUCT_MANUFACTURER := Xiaomi
