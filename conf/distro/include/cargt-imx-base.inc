require conf/distro/poky.conf

DISTRO = "imx-cargt"
DISTRO_NAME = "Cargt i.MX Release Distro"
DISTRO_VERSION = "6.18-wrynose"
DISTROOVERRIDES = "fsl"

MAINTAINER = "Cargt <tim.carney@cargt.com>"

POKY_DEFAULT_DISTRO_FEATURES:remove = "${POKY_DEFAULT_DISTRO_FEATURES_IMX_REMOVE}"
POKY_DEFAULT_DISTRO_FEATURES_IMX_REMOVE             ?= "wayland"
POKY_DEFAULT_DISTRO_FEATURES_IMX_REMOVE:mx6-nxp-bsp ?= "wayland vulkan"
POKY_DEFAULT_DISTRO_FEATURES_IMX_REMOVE:mx7-nxp-bsp ?= "wayland vulkan"
DISTRO_FEATURES:remove = "pulseaudio"
# No oFono: ModemManager (with NetworkManager) is the cellular stack, and
# oFono ran beside it and probed the same modems. oe-core's default "3g"
# feature pulls it in through packagegroup-base-3g and, on
# cargt-imx-xwayland-connman, through ConnMan's 3g PACKAGECONFIG, which follows
# the same distro feature; removing "3g" drops both.
DISTRO_FEATURES:remove = "3g"
DISTRO_FEATURES:append = " opencl"

POKY_DEFAULT_DISTRO_FEATURES:append = " ${POKY_DEFAULT_DISTRO_FEATURES_IMX_APPEND}"
POKY_DEFAULT_DISTRO_FEATURES_IMX_APPEND             ?= "jailhouse xen"
POKY_DEFAULT_DISTRO_FEATURES_IMX_APPEND:mx6-nxp-bsp ?= ""
POKY_DEFAULT_DISTRO_FEATURES_IMX_APPEND:mx7-nxp-bsp ?= ""

DISTRO_FEATURES:append:mx8-nxp-bsp = " virtualization"
SKIP_META_VIRT_SANITY_CHECK = "1"

SKIP_META_SECURITY_SANITY_CHECK = "1"
SKIP_META_TPM_SANITY_CHECK = "1"

# Set a more generic tuning for code reuse across parts
DEFAULTTUNE:mx8-nxp-bsp    ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8m-nxp-bsp   ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8qm-nxp-bsp  ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8x-nxp-bsp   ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8ulp-nxp-bsp ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx9-nxp-bsp    ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx91-nxp-bsp  ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx93-nxp-bsp   ?= "armv8a-crc-crypto"
# imx-base.inc sets DEFAULTTUNE:mx95-generic-bsp ?= "cortexa55", which comes
# after mx9-nxp-bsp in OVERRIDES and would otherwise win.
DEFAULTTUNE:mx95-nxp-bsp   ?= "armv8a-crc-crypto"

PACKAGECONFIG:append:pn-gstreamer1.0-plugins-ugly = " x264"

PACKAGECONFIG:append:pn-perf = " jevents"

PACKAGECONFIG:append:pn-pulseaudio = " autospawn-for-root"

PACKAGECONFIG:append:mx93-nxp-bsp:pn-qtbase = " gles2"
PACKAGECONFIG:remove:mx93-nxp-bsp:pn-qtbase = "no-opengl linuxfb"

# meta-swupdate's recipes-graphics/lvgl/lvgl_%.bbappend unconditionally does
# `PACKAGECONFIG += "fbdev gridnav"`. That's meant for the upstream meta-oe
# lvgl_9.4.0 recipe (which defines those PACKAGECONFIG flags), but the
# wildcard also matches our own, unrelated lvgl_9.2.1.bb here, which defines
# neither -- failing do_configure's invalid-packageconfig QA check.
PACKAGECONFIG:remove:pn-lvgl = "fbdev gridnav"

# i.MX 91 has no GPU, so vulkan is always stripped, and x11 along with it
# since weston-xwayland requires opengl. Most i.MX 91 boards are also headless,
# so wayland/opengl are stripped too -- except imx91-cargt-00363-00365, which
# supports the 00379 MikroBus SPI display via tinydrm/DRM-KMS. Weston itself is
# unconditionally gated on the opengl DISTRO_FEATURE upstream (it always
# DEPENDS on virtual/egl, even when actually rendering via pixman at runtime),
# so opengl stays enabled there too -- satisfied by Mesa's llvmpipe software
# rasterizer, not real GPU hardware (there still isn't any on this SoC).
DISTRO_FEATURES:remove:mx91-nxp-bsp = "${@bb.utils.contains('MACHINE', 'imx91-cargt-00363-00365', 'vulkan x11', 'wayland opengl vulkan x11', d)}"
PACKAGECONFIG:remove:mx91-nxp-bsp:pn-qtbase = "gles2"
PACKAGECONFIG:append:mx91-nxp-bsp:pn-qtbase = " no-opengl linuxfb"

PACKAGECONFIG:append:pn-networkmanager = " modemmanager ppp"
# NetworkManager owns Ethernet on NetworkManager distros, so drop oe-core's
# catch-all 80-wired.network (DHCP on every Ethernet link, default route
# metric 10). systemd-networkd still runs on machines with CAN, and with this
# file it ran DHCP on every Ethernet port besides eth0/eth1 alongside
# NetworkManager and took the default route (on a USB modem's ECM port, the
# board's traffic went over the SIM). systemd-conf is machine-specific, so this
# doesn't touch the shared feed.
PACKAGECONFIG:remove:pn-systemd-conf = "${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'dhcp-ethernet', '', d)}"
# systemd is packaged for the shared tune arch and must build identically for
# every machine. It only recommends the machine-specific cargt-network-config,
# which does not change its contents, so keep that dependency out of its
# signature (as meta-freescale does for imx-gpu-viv->kernel-module-imx-gpu-viv).
SIGGEN_EXCLUDE_SAFE_RECIPE_DEPS:append = " systemd->cargt-network-config"
