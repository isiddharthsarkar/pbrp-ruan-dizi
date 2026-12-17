#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Device-specific paths. Repeated here (BoardConfig.mk sets them too) so this
# file stays usable when included directly.
DEVICE_PATH := device/xiaomi/ruan_dizi

# PBRP builds on top of OmniROM; inherit the PBRP recovery product settings.
$(call inherit-product, vendor/pb/config/common.mk)

TW_DEFAULT_LANGUAGE     := en
TW_USE_TOOLBOX          := true
TW_INCLUDE_NTFS_3G      := true
TW_INCLUDE_REPACKTOOLS  := true
TW_INCLUDE_LIBRESETPROP := true
TW_EXTRA_LANGUAGES      := true
TW_EXCLUDE_APEX         := true
TW_INCLUDE_FASTBOOTD    := true

# Shipping API level for the recovery userspace. Android 14's build system
# hard-errors on manually-set BOARD_API_LEVEL / BOARD_SHIPPING_API_LEVEL and
# derives them from PRODUCT_SHIPPING_API_LEVEL.
PRODUCT_SHIPPING_API_LEVEL  := 31
PRODUCT_TARGET_VNDK_VERSION := 33

# Enable updating of APEXes.
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

# Enable virtual A/B OTA with vendor ramdisk.
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# Clear this so the device-specific recovery/root/ folder is included
# automatically by the build system (requires include, not inherit-product,
# of the common settings above). Point TARGET_RECOVERY_DEVICE_DIRS to our
# device tree so the build system finds device/xiaomi/ruan_dizi/recovery/root/
# for the recovery ramdisk staging (out/target/product/ruan_dizi/root/).
TARGET_RECOVERY_DEVICE_DIRS := device/xiaomi/ruan_dizi

# Copy recovery/root/ ramdisk overlay: common files first, then device files
# (device files win on conflicts).
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(DEVICE_PATH)/recovery/root/,$(TARGET_COPY_OUT_RECOVERY)/root/)

# Device kernel modules, touch firmware and other blobs staged by
# scripts/fetch-prebuilts.sh. Modules are kept per kernel version
# (vendor/lib/modules/<major.minor>) so 5.10 and 6.6 sets can coexist.
# Only added when the staging area is populated, so lunch still works on a
# fresh clone.
RUAN_STAGED_FILES := \
    $(wildcard $(DEVICE_PATH)/prebuilt/vendor/firmware/*) \
    $(wildcard $(DEVICE_PATH)/prebuilt/vendor/lib/modules/*/*.ko)
ifneq ($(strip $(RUAN_STAGED_FILES)),)
PRODUCT_PACKAGES += ruan_modules
endif

# PBRP settings shared by dizi and ruan.
$(call inherit-product, $(DEVICE_PATH)/pbrp_ruan_dizi.mk)
