#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

COMMON_PATH := device/lenovo/sm8650-common

# Add common definitions for Qualcomm
$(call inherit-product, hardware/qcom-caf/common/common.mk)

# A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=ext4 \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_PACKAGES += \
    checkpoint_gc \
    otapreopt_script \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

# Audio
# The audio configuration files (policy xmls, c2audio seccomp policies,
# permissions, manifest_non_qmaa*.xml) are the 082 blobs, byte-identical to
# the ones of hardware/qcom-caf/sm8650/audio/primary-hal.
PRODUCT_PACKAGES += \
    android.hardware.audio@7.1-impl \
    android.hardware.audio.effect@7.0-impl \
    android.hardware.audio.service \
    android.hardware.soundtrigger@2.3-impl \
    audioadsprpcd \
    audio.bluetooth.default \
    audio.r_submix.default \
    audio.usb.default \
    libagm_compress_plugin \
    libagm_mixer_plugin \
    libagm_pcm_plugin \
    libaudiochargerlistener \
    libbatterylistener \
    libcustomva_intf \
    libfmpal \
    libhfp_pal \
    libhotword_intf \
    libqcompostprocbundle \
    libqcomvisualizer \
    libqcomvoiceprocessing \
    libvolumelistener \
    sound_trigger.primary.pineapple

$(call soong_config_set_bool,android_hardware_audio,skip_speaker_layout_channel_mask_field,true)

# Boot control
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti \
    android.hardware.boot-service.qti.recovery

# Display
# Source allocator/mapper/demura and the AIDL client libraries, the stock
# 082 composer with its rc and manifest (blob list). init.qti.display_boot.rc/.sh
# come from hardware/qcom-caf/sm8650/display/init (see the device vendor.prop).
PRODUCT_PACKAGES += \
    android.hardware.graphics.composer3-V2-ndk.vendor \
    android.hardware.graphics.mapper@4.0-impl-qti-display \
    libgpu_tonemapper \
    vendor.qti.hardware.display.allocator-service \
    vendor.qti.hardware.display.composer3-V1-ndk.vendor \
    vendor.qti.hardware.display.config-V2-ndk.vendor \
    vendor.qti.hardware.display.config-V11-ndk.vendor \
    vendor.qti.hardware.display.demura-service \
    vendor.qti.hardware.display.demura-V1-ndk.vendor

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

# Memtrack
PRODUCT_PACKAGES += \
    vendor.qti.hardware.memtrack-service

# QSPA
PRODUCT_PACKAGES += \
    qspa_vendor.rc \
    vendor.qti.qspa-service

# Thermal
PRODUCT_PACKAGES += \
    android.hardware.thermal-service.qti

# USB
PRODUCT_PACKAGES += \
    android.hardware.usb-service.qti \
    android.hardware.usb.gadget-service.qti \
    usb_compositions.conf

# WiFi
PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal-ctrl \
    libwifi-hal-qcom \
    wpa_supplicant \
    wpa_supplicant.conf

# WiFi regulatory database (cfg80211; not in 082)
PRODUCT_COPY_FILES += \
    external/wireless-regdb/regulatory.db:$(TARGET_COPY_OUT_VENDOR)/firmware/regulatory.db \
    external/wireless-regdb/regulatory.db.p7s:$(TARGET_COPY_OUT_VENDOR)/firmware/regulatory.db.p7s

# Bluetooth audio (the A2DP/LE audio codecs of the source audio HAL)
PRODUCT_PACKAGES += \
    android.hardware.bluetooth.audio-impl \
    lib_bt_aptx \
    lib_bt_ble \
    lib_bt_bundle

# DebugFS
PRODUCT_SET_DEBUGFS_RESTRICTIONS := true

# Fastboot (the 082 recovery ramdisk has fastbootd)
PRODUCT_PACKAGES += \
    android.hardware.fastboot-service.example_recovery \
    fastbootd

# Kernel (082 product build.prop: ro.dalvik.vm.enable_uffd_gc=true)
PRODUCT_ENABLE_UFFD_GC := true

# Storage
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Virtualization service (082 ships com.android.virt and pvmfw)
$(call inherit-product, packages/modules/Virtualization/apex/product_packages.mk)

# Enforce generic ramdisk allow list (GKI init_boot)
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Init (stock 082 files, init/Android.bp)
include $(COMMON_PATH)/init/packages.mk
# First stage mount: fstab.qcom also in the vendor ramdisk (082 vendor_boot
# first_stage_ramdisk/fstab.qcom)
PRODUCT_PACKAGES += \
    fstab.qcom.vendor_ramdisk

# Keymint (the 082 feature xml left with the source-provided files)
PRODUCT_PACKAGES += \
    android.hardware.hardware_keystore_V3.xml

# Media (Codec2 vendor libraries of the source tree)
PRODUCT_PACKAGES += \
    libcodec2_hidl@1.0.vendor \
    libcodec2_vndk.vendor

# Vendor service manager (base_vendor.mk adds it only for shipping API <= 29)
PRODUCT_PACKAGES += \
    vndservicemanager

# Power: the 082 QTI power HAL answers isBoostSupported() false for every
# boost (stock ZUI boosts through the system BoostFramework instead), so the
# framework never sends INTERACTION. The open source QTI HAL asks the 082 perf
# HAL for VENDOR_HINT_SCROLL_BOOST (0x1080, defined for pineapple/soc 696).
PRODUCT_PACKAGES += \
    android.hardware.power-service-qti

# Perf: the 082 perfconfigstore.xml with the CLO features that exclude the
# power HAL's hints turned off (ro.vendor.perf.ss/ssv2 drop
# VENDOR_HINT_SCROLL_BOOST, lal/lgl drop the launch boost) and the learning
# module that runs SilkyScrolls/LightningLaunch disabled, as LineageOS does for
# sm8650 (android_device_oneplus_sm8650-common a71aa32c).
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/perf/perfconfigstore.xml:$(TARGET_COPY_OUT_VENDOR)/etc/perf/perfconfigstore.xml

# HIDL service manager (base_system_ext.mk adds it only for shipping API <= 34;
# the stock 082 has it and init.target.rc late-fs waits for hwservicemanager.ready)
PRODUCT_PACKAGES += \
    hwservicemanager

# HIDL memory (base_system_ext.mk/base_vendor.mk add them only for shipping
# API <= 34): the HIDL audio effects (EffectBufferHalHidl) and the Dolby DMS
# HAL need the ashmem allocator. lapis gets them from its API level 34.
PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service \
    android.hidl.memory@1.0-impl \
    android.hidl.memory@1.0-impl.vendor

# Partitions
# Mount point directories of the stock 082 vendor partition (empty there):
# firmware_mnt, dsp, bt_firmware (hardware/qcom-caf/common mkdir modules)
PRODUCT_PACKAGES += \
    vendor_bt_firmware_mountpoint \
    vendor_dsp_mountpoint \
    vendor_firmware_mnt_mountpoint

PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Recovery: the dual-DSI panel is wider than one SDE pipe; the QTI DRM
# backend of minui sets up the split topology (TWRP needed the same)
$(call soong_config_set_bool,recovery,target_recovery_uses_qti_drm,true)

# Recovery (stock 082 recovery ramdisk files)
PRODUCT_COPY_FILES += \
    $(COMMON_PATH)/recovery/root/init.recovery.qcom.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.qcom.rc \
    $(COMMON_PATH)/recovery/root/vendor/etc/charger_fw_fstab.qti:$(TARGET_COPY_OUT_RECOVERY)/root/vendor/etc/charger_fw_fstab.qti

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(COMMON_PATH)

# Symlinks of the stock 082 vendor partition (symlinks/Android.bp)
include $(COMMON_PATH)/symlinks.mk

# VINTF (stock 082 vendor manifest and device compatibility matrix)
DEVICE_MANIFEST_FILE := $(COMMON_PATH)/vintf/manifest.xml
DEVICE_MATRIX_FILE := $(COMMON_PATH)/vintf/compatibility_matrix.xml
DEVICE_FRAMEWORK_MANIFEST_FILE += $(COMMON_PATH)/vintf/framework_manifest.xml
# QTI vendor HALs that the AOSP framework matrix does not list
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    hardware/qcom-caf/common/vendor_framework_compatibility_matrix.xml

# Inherit from the proprietary files makefile.
$(call inherit-product, vendor/lenovo/sm8650-common/sm8650-common-vendor.mk)
