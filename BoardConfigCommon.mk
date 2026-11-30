#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

COMMON_PATH := device/lenovo/sm8650-common

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := kryo300

# Filesystem (stock 082 vendor AIDs and fs_config_files, gen_fsconfig.py)
TARGET_FS_CONFIG_GEN := $(COMMON_PATH)/config.fs

# A/B
# Slotted partitions of the stock 082 GPT and super. The firmware ones (pvmfw
# included) come from the vendor repository of the device
# (proprietary-firmware.txt).
AB_OTA_UPDATER := true

AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    init_boot \
    odm \
    product \
    recovery \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vendor \
    vendor_boot \
    vendor_dlkm

# Audio
AUDIO_FEATURE_ENABLED_AGM_HIDL := true
AUDIO_FEATURE_ENABLED_DLKM := true
AUDIO_FEATURE_ENABLED_EXTENDED_COMPRESS_FORMAT := true
AUDIO_FEATURE_ENABLED_GEF_SUPPORT := true
AUDIO_FEATURE_ENABLED_GKI := true
AUDIO_FEATURE_ENABLED_INSTANCE_ID := true
AUDIO_FEATURE_ENABLED_PAL_HIDL := true
AUDIO_FEATURE_ENABLED_PROXY_DEVICE := true
AUDIO_FEATURE_ENABLED_SSR := true
AUDIO_FEATURE_ENABLED_SVA_MULTI_STAGE := true
BOARD_SUPPORTS_OPENSOURCE_STHAL := true
BOARD_SUPPORTS_SOUND_TRIGGER := true
BOARD_USES_ALSA_AUDIO := true
TARGET_PROVIDES_AUDIO_HAL := true
TARGET_PROVIDES_LIBAGM := true
TARGET_PROVIDES_LIBAR_PAL := true

# WiFi
# kiwi_v2 (QCA6750-class) with the qcwcn driver: 082 vendor/firmware/wlan/
# qca_cld/kiwi_v2 and vendor/etc/wifi/kiwi_v2/WCNSS_qcom_cfg.ini
BOARD_WLAN_DEVICE := qcwcn
BOARD_HOSTAPD_DRIVER := NL80211
BOARD_HOSTAPD_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_WPA_SUPPLICANT_DRIVER := $(BOARD_HOSTAPD_DRIVER)
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := $(BOARD_HOSTAPD_PRIVATE_LIB)
BOARD_WPA_SUPPLICANT_PRIVATE_LIB_EVENT := "ON"
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wlan"
WIFI_DRIVER_STATE_OFF := "OFF"
WIFI_DRIVER_STATE_ON := "ON"
WIFI_FEATURE_HOSTAPD_11AX := true
WIFI_HIDL_FEATURE_AWARE := true
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WPA_SUPPLICANT_VERSION := VER_0_8_X

# Boot images
# Header versions, offsets, page size, command line and bootconfig are the
# stock 082 values (BoardConfig082.mk of the device tree). The stock
# init_boot and vendor_boot ramdisks are LZ4, the stock recovery image has no
# kernel (kernel_size 0) and the kernel is Google's GKI Image.
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)
BOARD_RAMDISK_USE_LZ4 := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_USES_GENERIC_KERNEL_IMAGE := true
TARGET_NO_BOOTLOADER := true

# Kernel source (headers only): the device uses the prebuilt 082 GKI kernel
# (TARGET_FORCE_PREBUILT_KERNEL in the device tree); kernel/lenovo/sm8650 is
# the same GKI android14-6.1 tree with the Qualcomm UAPI headers, which the
# QTI source modules compile against (lapis 6757a2b).
TARGET_KERNEL_CONFIG := gki_defconfig
TARGET_KERNEL_CLANG_VERSION := r547379
TARGET_KERNEL_ADDITIONAL_FLAGS := BRANCH=android14-6.1 KMI_GENERATION=11
TARGET_KERNEL_SOURCE := kernel/lenovo/sm8650

# Partitions
# Sizes, super layout and file systems: BoardConfig082.mk of the device tree.
BOARD_PRODUCTIMAGE_MINIMAL_PARTITION_RESERVED_SIZE := false
-include vendor/lineage/config/BoardConfigReservedSize.mk
BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Platform (SEPolicy.mk below picks the qcom vendor policy by this, so set it here)
BOARD_USES_QCOM_HARDWARE := true
TARGET_BOARD_PLATFORM := pineapple

# Recovery
TARGET_RECOVERY_FSTAB := $(COMMON_PATH)/init/fstab.qcom

# SEPolicy
include device/qcom/sepolicy_vndr/SEPolicy.mk

# Verified Boot
# Layout of the stock 082 vbmeta (BoardConfig082.mk: recovery chained at
# location 1, vbmeta_system at 2, boot at 3, the rest hashed in vbmeta).
# Keys: AOSP testkey_rsa4096, which the bootloader of this device trusts
# (the installed firmware was re-signed with it by LTBox), so
# the bootloader stays locked. Rollback indexes: the security patch date,
# never below what the device has stored (1793491200 after the first PixelOS
# boots); recovery 1 like the TWRP image on recovery_a.
BOARD_AVB_ENABLE := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true

BOARD_AVB_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA4096
BOARD_AVB_BOOT_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)

BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1

BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)

# Include the proprietary files BoardConfig.
include vendor/lenovo/sm8650-common/BoardConfigVendor.mk
