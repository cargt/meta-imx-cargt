require conf/distro/poky.conf

DISTRO = "imx-cargt"
DISTRO_NAME = "Cargt i.MX Release Distro"
DISTRO_VERSION = "6.6-scarthgap"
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
# i.MX8M builds with "virtualization" in DISTRO_FEATURES (added for mx8 above,
# as in meta-imx), which changes recipes such as systemd (meta-virtualization
# turns on its openssl PACKAGECONFIG). It must not share the armv8a package
# arch with i.MX93, or the machines overwrite each other's packages in the
# shared feed. cortexa53-crypto matches meta-freescale's mx8m default. The
# mx8m-nxp-bsp override is what wins: it comes after mx8-nxp-bsp (above) and
# imx-base.inc's DEFAULTTUNE:mx8m-generic-bsp in OVERRIDES.
DEFAULTTUNE:mx8m-nxp-bsp = "cortexa53-crypto"
DEFAULTTUNE:mx8qm-nxp-bsp  ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8x-nxp-bsp   ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx8ulp-nxp-bsp ?= "armv8a-crc-crypto"
DEFAULTTUNE:mx9-nxp-bsp    ?= "armv8a-crc-crypto"
# i.MX91 builds with different DISTRO_FEATURES than i.MX93 (no wayland/opengl/
# vulkan, see below), so it must not share the armv8a package arch with i.MX93:
# the two machines would overwrite/delete each other's packages in the shared
# feed. cortexa55 matches meta-freescale's mx91 default. The mx91-nxp-bsp
# override is what wins: it comes after mx9-nxp-bsp (above) in OVERRIDES.
DEFAULTTUNE:mx91-nxp-bsp = "cortexa55"
DEFAULTTUNE:mx93-nxp-bsp   ?= "armv8a-crc-crypto"

PACKAGECONFIG:append:pn-gstreamer1.0-plugins-ugly = " x264"

PACKAGECONFIG:append:pn-perf = " jevents"

PACKAGECONFIG:append:pn-pulseaudio = " autospawn-for-root"

PACKAGECONFIG:append:class-target:pn-qtquick3d     = " examples"
PACKAGECONFIG:append:class-target:pn-qtwebengine   = " examples"

PACKAGECONFIG:append:pn-systemd = " unmanaged-network"

PACKAGECONFIG:append:mx93-nxp-bsp:pn-qtbase = " gles2"
PACKAGECONFIG:remove:mx93-nxp-bsp:pn-qtbase = "no-opengl linuxfb"

# i.MX 91 has no GPU or display — strip wayland/opengl/vulkan from this headless SoC
DISTRO_FEATURES:remove:mx91-nxp-bsp = "wayland opengl vulkan"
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
# Recipes packaged for a shared (tune/SoC) arch must build identically for every
# machine sharing it, or the machines overwrite each other's packages in the feed.
# These only recommend a machine-specific package, which doesn't change their
# contents, so keep that dependency out of their signatures (as meta-freescale
# does for imx-gpu-viv->kernel-module-imx-gpu-viv).
SIGGEN_EXCLUDE_SAFE_RECIPE_DEPS:append = " \
    openssl->cryptodev-module \
    alsa-utils->alsa-state \
    systemd->cargt-network-config \
"
# smw is built against the machine's OP-TEE TA dev kit, so it is machine-specific,
# and so are the EdgeLock 2GO apps linked against it.
PACKAGE_ARCH:pn-smw = "${MACHINE_ARCH}"
PACKAGE_ARCH:pn-el2go-agent = "${MACHINE_ARCH}"
PACKAGE_ARCH:pn-oem-prov-app = "${MACHINE_ARCH}"
