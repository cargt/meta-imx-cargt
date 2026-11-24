# SPDX-License-Identifier: MIT

HOMEPAGE = "https://lvgl.io/"
DESCRIPTION = "LVGL 9.2.1 configured for NXP GUI Guider applications (Wayland, fixed lv_conf.h)"
SUMMARY = "Light and Versatile Graphics Library, GUI Guider build"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=bf1198c89ae87f043108cea62460b03a"

# This is the LVGL that GUI Guider projects are generated against: LVGL 9.2.1 with GUI Guider's own lv_conf.h
# (Wayland only, several widgets off). It used to be called "lvgl", which shadowed meta-oe's general-purpose
# lvgl (9.4.0) for everything else, e.g. meta-swupdate's LVGL rescue GUIs. It installs into lvgl-guider/
# subdirectories so it never clashes with meta-oe's lvgl in a sysroot, SDK or package feed:
#   headers  ${includedir}/lvgl-guider/lvgl/   (lvgl.h, lv_conf.h, lv_conf_ext.h, src/...)
#   library  ${libdir}/lvgl-guider/liblvgl.a   (static only)
# Users add -I${STAGING_INCDIR}/lvgl-guider/lvgl and -L${STAGING_LIBDIR}/lvgl-guider, see the gui-guider recipes.

include lvgl-guider.inc

SRC_URI = "file://lvgl.zip;subdir=${BP} \
    file://lv_conf.h;subdir=${BP} \
    file://lv_conf_ext.h;subdir=${BP} \
"

DEPENDS = "libxkbcommon wayland libdrm wayland-native"

REQUIRED_DISTRO_FEATURES = "wayland"

inherit cmake
inherit features_check
inherit pkgconfig

EXTRA_OECMAKE = "\
    -DLIB_INSTALL_DIR=${BASELIB} \
    -DLV_CONF_BUILD_DISABLE_EXAMPLES=1 \
    -DLV_CONF_BUILD_DISABLE_DEMOS=1 \
    -DLV_CONF_BUILD_DISABLE_THORVG_INTERNAL=1 \
"

TARGET_CFLAGS += "-I${S}/wl_protocols -I${RECIPE_SYSROOT}/${includedir}/drm"

do_generate_protocols() {
    cd ${S}/wl_protocols
    cmake .
    make
}
addtask generate_protocols before do_configure after do_patch do_prepare_recipe_sysroot

do_install:append() {
    install -m 0644 ${S}/lv_conf_ext.h ${D}${includedir}/lvgl/

    # Move out of meta-oe lvgl's paths (see above). lvgl.pc would point at the old paths and nothing uses it.
    install -d ${D}${includedir}/lvgl-guider ${D}${libdir}/lvgl-guider
    mv ${D}${includedir}/lvgl ${D}${includedir}/lvgl-guider/lvgl
    mv ${D}${libdir}/liblvgl*.a ${D}${libdir}/lvgl-guider/
    rm -rf ${D}${libdir}/pkgconfig
}

FILES:${PN}-dev += "${includedir}/lvgl-guider/"
FILES:${PN}-staticdev += "${libdir}/lvgl-guider/*.a"
