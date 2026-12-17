#
# Copyright (C) 2025 The Pitch Black Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Unified board config for the Redmi Pad Pro (dizi, WiFi) and Redmi Pad Pro 5G
# (ruan), Qualcomm SM7435 (parrot). One board config serves both variants.

DEVICE_PATH := device/xiaomi/ruan_dizi

# ---------------------------------------------------------------------------
# Hardware / platform
# ---------------------------------------------------------------------------
BOARD_USES_QCOM_HARDWARE := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_KERNEL_BASE := 0x00000000
TARGET_BOARD_PLATFORM := parrot
TARGET_BOOTLOADER_BOARD_NAME := parrot
BOARD_VENDOR := xiaomi

# libblkid (bootable/recovery/libblkid) uses C constructs that trigger
# -Werror under the strict Android compiler flags. Disable the common
# culprits so recovery compiles cleanly with clang.
BOARD_GLOBAL_CFLAGS += -Wno-int-conversion -Wno-int-in-bool-context \
    -Wno-int-to-pointer-cast -Wno-pointer-to-int-cast -Wno-implicit-function-declaration

# ---------------------------------------------------------------------------
# Architecture
# ---------------------------------------------------------------------------
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := kryo300

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a75

# parrot is a 64-bit arm64 device; PBRP's common.mk defaults to
# 32-bit-app-only which triggers board_config.mk on 64-bit devices.
TARGET_SUPPORTS_64_BIT_APPS := true

# ---------------------------------------------------------------------------
# Device identity
# ---------------------------------------------------------------------------
TARGET_OTA_ASSERT_DEVICE := ruan,dizi,ruan_dizi,Redmi Pad Pro,Redmi Pad Pro 5G,POCO Pad,POCO Pad 5G

# ---------------------------------------------------------------------------
# Display (NT36532 panel: native 1600x2560 portrait; rotated 90 deg to
# 2560x1600 landscape for the tablet UI)
# ---------------------------------------------------------------------------
TARGET_SCREEN_WIDTH := 1600
TARGET_SCREEN_HEIGHT := 2560
TARGET_SCREEN_DENSITY := 320
TW_ROTATION := 90
RECOVERY_TOUCHSCREEN_SWAP_XY := true
RECOVERY_TOUCHSCREEN_FLIP_Y := true

TW_THEME := portrait_hdpi
TW_FRAMERATE := 120
TW_BRIGHTNESS_PATH := /sys/devices/platform/soc/ae00000.qcom,mdss_mdp/backlight/panel0-backlight/brightness
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 1023
TW_NO_SCREEN_BLANK := true

# ---------------------------------------------------------------------------
# Recovery
# ---------------------------------------------------------------------------
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_QCOM_RTC_FIX := true
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USES_MKE2FS := true

# CPU thermal zone linked to /tmp/cpu_temp at boot by cpu-temp.sh.
TW_CUSTOM_CPU_TEMP_PATH := /tmp/cpu_temp

BOARD_USES_METADATA_PARTITION := true
BOARD_USES_QCOM_FBE_DECRYPTION := true

TW_INCLUDE_CRYPTO := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
# Stock fstab uses FBE v2 (fileencryption=...:v2 + wrapped keys).
TW_USE_FSCRYPT_POLICY := 2

TW_INCLUDE_FASTBOOTD := true
TW_INCLUDE_NTFS_3G := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_FB2PNG := true
TW_INCLUDE_ZSTD := true
TW_EXCLUDE_APEX := true
TW_EXTRA_LANGUAGES := true
TW_USE_TOOLBOX := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
TW_HAS_EDL_MODE := true
TW_DEVICE_VERSION := Ruan-Dizi-$(or $(PBRP_RELEASE_VERSION),v1.0.0)

# Internal storage is /data/media (emulated), like the stock ROM.
RECOVERY_SDCARD_ON_DATA := true

# The tablet has no vibration motor.
TW_NO_HAPTICS := true
TW_SUPPORT_INPUT_AIDL_HAPTICS := false

# ---------------------------------------------------------------------------
# Kernel / ramdisk
# ---------------------------------------------------------------------------
# Recovery is ramdisk-only: the bootloader boots the kernel from the boot
# partition and the recovery ramdisk from the recovery partition. A prebuilt
# kernel is staged into device/xiaomi/ruan_dizi/prebuilt/kernel by
# scripts/fetch-prebuilts.sh (from the noble6 6.6 kernel/device trees).
BOARD_BOOT_HEADER_VERSION := 4
BOARD_MKBOOTIMG_ARGS := --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_PAGESIZE := 4096
BOARD_RAMDISK_USE_LZ4 := true
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel/Image

ifeq ($(wildcard $(TARGET_PREBUILT_KERNEL)),)
$(warning **********************************************************************)
$(warning prebuilt kernel is missing: $(TARGET_PREBUILT_KERNEL))
$(warning Run scripts/fetch-prebuilts.sh before building.)
$(warning **********************************************************************)
endif

# ---------------------------------------------------------------------------
# Partitions (Redmi Pad Pro firmware layout)
# ---------------------------------------------------------------------------
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 104857600
BOARD_DTBOIMG_PARTITION_SIZE := 25165824
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296

# ---------------------------------------------------------------------------
# Kernel modules loaded by recovery
# ---------------------------------------------------------------------------
# Union of the 5.10 and 6.6 module names for this platform. The loader skips
# names the running kernel does not provide. Modules staged in
# prebuilt/vendor/lib/modules/<major.minor>/ are taken from the matching
# directory; the rest come from the installed ROM's vendor_boot/vendor_dlkm.
TW_LOAD_VENDOR_MODULES := \
msm_drm.ko msm_kgsl.ko \
nt36532_spi.ko nt36xxx-spi.ko nt36xxx-i2c.ko xiaomi_touch.ko lct_tp.ko \
focaltech_touch.ko focaltech_fts.ko \
qseecom-mod.ko qseecom_dlkm.ko smcinvoke_mod.ko \
dwc3-msm.ko phy-msm-ssusb-qmp.ko phy-msm-snps-hs.ko usb_bam.ko \
usb_f_gsi.ko usb_f_diag.ko usb_f_cdev.ko usb_f_qdss.ko \
altmode-glink.ko ucsi_glink.ko pmic_glink.ko fsa4480-i2c.ko \
qti_battery_charger_main.ko \
cnss2.ko cnss_prealloc.ko cnss_utils.ko cnss_nl.ko mi_cnss_statistic.ko \
cnss_plat_ipc_qmi_svc.ko wlan_firmware_service.ko qca_cld3_qca6750.ko
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true

# WiFi is handled by the installed ROM, not by this recovery build.
OF_ENABLE_WLAN :=
OF_WLAN_AP :=

# libexpat is needed by the recovery's key handling on this platform.
TARGET_RECOVERY_DEVICE_MODULES += libexpat
RECOVERY_LIBRARY_SOURCE_FILES += $(TARGET_OUT_SHARED_LIBRARIES)/libexpat.so

# Device properties.
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/vendor.prop
