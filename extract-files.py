#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/lenovo/sm8650-common',
    'hardware/qcom-caf/sm8650',
    'hardware/qcom-caf/wlan',
    'vendor/qcom/opensource/commonsys/display',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/qcom/opensource/dataservices',
]



def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}_{partition}' if partition == 'vendor' else None


# Interface libraries of the stock vendor that the source tree also builds for
# the system side under the same name: the vendor copies get a _vendor suffix.
lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    (
        'com.qualcomm.qti.dpm.api@1.0',
        'vendor.qti.diaghal@1.0',
        'vendor.qti.hardware.dpmaidlservice-V1-ndk',
        'vendor.qti.hardware.dpmservice@1.0',
        'vendor.qti.hardware.qccsyshal@1.0',
        'vendor.qti.hardware.qccsyshal@1.1',
        'vendor.qti.hardware.qccsyshal@1.2',
        'vendor.qti.hardware.wifidisplaysession@1.0',
        'vendor.qti.qccvndhal_aidl-V1-ndk',
    ): lib_fixup_vendor_suffix,
}



def clear_versions(fixup, symbols):
    for symbol in symbols:
        fixup = fixup.clear_symbol_version(symbol)
    return fixup


# Lenovo camera libraries reference OpenCL symbols as OPENCL_x.y, the Adreno
# libOpenCL exports them unversioned.
OPENCL_SYMBOLS = (
    'clBuildProgram', 'clCreateBuffer', 'clCreateCommandQueue',
    'clCreateCommandQueueWithProperties', 'clCreateContext', 'clCreateKernel',
    'clCreateProgramWithBinary', 'clCreateProgramWithSource',
    'clEnqueueCopyBuffer', 'clEnqueueFillBuffer', 'clEnqueueMapBuffer',
    'clEnqueueNDRangeKernel', 'clEnqueueReadBuffer', 'clEnqueueUnmapMemObject',
    'clFinish', 'clGetDeviceIDs', 'clGetDeviceInfo',
    'clGetExtensionFunctionAddressForPlatform', 'clGetPlatformIDs',
    'clGetPlatformInfo', 'clGetProgramBuildInfo', 'clGetProgramInfo',
    'clReleaseCommandQueue', 'clReleaseContext', 'clReleaseKernel',
    'clReleaseMemObject', 'clReleaseProgram', 'clSetKernelArg',
)

# AHardwareBuffer symbols referenced as @LIBNATIVEWINDOW; the vendor
# libnativewindow stub exports them unversioned.
NATIVEWINDOW_SYMBOLS = (
    'AHardwareBuffer_allocate', 'AHardwareBuffer_describe',
    'AHardwareBuffer_lock', 'AHardwareBuffer_lockPlanes',
    'AHardwareBuffer_release', 'AHardwareBuffer_unlock',
)

blob_fixups: blob_fixups_user_type = {
    # Built against the libbinder of the Android 14 vendor, which still
    # exported the atrace helpers (hardware/lineage/compat libbinder_shim).
    (
        'vendor/bin/qcc-vendor',
        'vendor/lib64/libqcc_sdk.so',
    ): blob_fixup()
        .add_needed('libbinder_shim.so'),
    # The A17 bionic calls lseek, which the stock 082 minijail policies
    # don't allow; both services died on it (lapis sm8650-common 6757a2b).
    (
        'vendor/etc/seccomp_policy/qesdksec.policy',
        'vendor/etc/seccomp_policy/qsap_qapeservice.policy',
    ): blob_fixup()
        .add_line_if_missing('lseek: 1'),
    # Codec2 symbols of the Android 14 libcodec2_vndk (libcodec2_shim).
    'vendor/lib64/libqcodec2_core.so': blob_fixup()
        .add_needed('libcodec2_shim.so'),
    # libtinyxml2 of the Android 14 VNDK (hardware/lineage/compat
    # libtinyxml2-v34); the source one has another ABI.
    (
        'vendor/bin/hw/vendor.qti.hardware.display.composer-service',
        'vendor/lib64/libaodoptfeature.so',
        'vendor/lib64/libapengine.so',
        'vendor/lib64/libdpps.so',
        'vendor/lib64/libgamepoweroptfeature.so',
        'vendor/lib64/liblearningmodule.so',
        'vendor/lib64/liboffscreenpoweroptfeature.so',
        'vendor/lib64/libpowercore.so',
        'vendor/lib64/libpsmoptfeature.so',
        'vendor/lib64/libsnapdragoncolor-manager.so',
        'vendor/lib64/libstandbyfeature.so',
        'vendor/lib64/libvideooptfeature.so',
    ): blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2-v34.so'),
    # The stock TensorFlow Lite C library, renamed next to the source one
    # (proprietary-files.txt).
    (
        'vendor/lib64/libVoiceSdk.so',
        'vendor/lib64/libcapiv2uvvendor.so',
        'vendor/lib64/liblistensoundmodel2vendor.so',
    ): blob_fixup()
        .replace_needed('libtensorflowlite_c.so', 'libtensorflowlite_c_vendor.so'),
    (
        'vendor/lib64/libpandora.algorithm.arcsoft.superportraitvideo.1.so',
        'vendor/lib64/libpandora.algorithm.arcsoft.tablethdrchecker.1.so',
        'vendor/lib64/libpandora.algorithm.arcsoft.tabletnormalhdr.1.so',
        'vendor/lib64/libpandora.algorithm.arcsoft.tabletportraithdr.1.so',
        'vendor/lib64/libpandora.algorithm.bst.filter.1.so',
        'vendor/lib64/libpandora.algorithm.bst.tabletaicapture.1.so',
        'vendor/lib64/libpandora.algorithm.bst.tabletsinglebokehcapture.1.so',
        'vendor/lib64/libpandora.algorithm.camera.AlgorithmsDev.1.so',
        'vendor/lib64/libpandora.algorithm.fotonation.facebeauty.1.so',
        'vendor/lib64/libpandora.algorithm.lenovo.Watermark.1.so',
        'vendor/lib64/libpandora.algorithm.morpho.tabletdccapture.1.so',
        'vendor/lib64/libpandora.algorithm.morpho.tabletdcvideo.1.so',
        'vendor/lib64/libpandora.algorithm.morpho.tabletdenoise.1.so',
        'vendor/lib64/libpandora.algorithm.morpho.tabletsr.1.so',
        'vendor/lib64/libpandora.algorithm.niklas.BmpWatermark.0.so',
        'vendor/lib64/libpandora.algorithm.niklas.YUVRotator.0.so',
        'vendor/lib64/libpandora.algorithm.niklas.YUVScaler.0.so',
        'vendor/lib64/libpandora.so',
    ): clear_versions(blob_fixup(), OPENCL_SYMBOLS),
    (
        'vendor/lib64/libFNVfbEngineHAL.so',
        'vendor/lib64/libarcsoft_video_superportrait.so',
    ): clear_versions(blob_fixup(), NATIVEWINDOW_SYMBOLS),
    # The Google software codecs come from the media swcodec apex of this
    # release; the vendor list must not include the old Google xml files.
    (
        'vendor/etc/media_codecs_cliffs_v0.xml',
        'vendor/etc/media_codecs_cliffs_v1.xml',
    ): blob_fixup()
        .regex_replace('.*media_codecs_(google_audio|google_c2|google_telephony|google_video|vendor_audio).*\n', ''),
    # Do not expose the FM input as a permanently connected recording device:
    # the recorder otherwise prefers it over the built-in microphones.
    (
        'vendor/etc/audio/sku_pineapple/audio_policy_configuration.xml',
        'vendor/etc/audio/sku_pineapple_qssi/audio_policy_configuration.xml',
    ): blob_fixup()
        .regex_replace(r'(?m)^[ \t]*<item>FM Tuner</item>\r?\n', ''),
    # The 082 (Android 16) HIDL QCC HAL links the unversioned libprotobuf-cpp-full
    # of its system: ship that one as libprotobuf-cpp-full-v34.
    'system_ext/lib64/vendor.qti.hardware.qccsyshal@1.2-halimpl.so': blob_fixup()
        .replace_needed('libprotobuf-cpp-full.so', 'libprotobuf-cpp-full-v34.so'),
    'system_ext/lib64/libprotobuf-cpp-full-v34.so': blob_fixup()
        .fix_soname(),
}  # fmt: skip

module = ExtractUtilsModule(
    'sm8650-common',
    'lenovo',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
