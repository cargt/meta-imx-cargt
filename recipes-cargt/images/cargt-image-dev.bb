LICENSE = "MIT"

# Also build a debug-symbols root file system (rootfs-dbg, deployed as
# ${IMAGE_LINK_NAME}-dbg.<IMAGE_FSTYPES_DEBUGFS>) for cross gdb and gdbserver.
# Weak default, set before "inherit core-image" so it beats image.bbclass's
# IMAGE_GEN_DEBUGFS ?= "0": IMAGE_GEN_DEBUGFS = "0" in local.conf turns it off.
# Images that require this recipe (cargt-image-rt, cargt-image-demo) set it to
# "0" first, so they don't get one unless local.conf asks for it. The locale
# workaround it needs is in conf/distro/include/cargt-imx-base.inc.
IMAGE_GEN_DEBUGFS ?= "1"

inherit core-image

IMAGE_FEATURES += " \    
    ${@bb.utils.contains('MACHINE_FEATURES', 'squashfs', 'read-only-rootfs','', d)} \
    allow-empty-password \
    allow-root-login \
    post-install-logging \
    tools-profile \
    tools-sdk \
    package-management \
    splash \
    nfs-server \
    tools-debug \
    ssh-server-openssh \
    hwcodecs \
    ${@bb.utils.contains('DISTRO_FEATURES', 'wayland', 'weston','', d)} \
    empty-root-password serial-autologin-root \
"

SDKIMAGE_FEATURES:append = " \
    staticdev-pkgs \
"

CORE_IMAGE_EXTRA_INSTALL += " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'gpu', 'packagegroup-fsl-gstreamer1.0 packagegroup-fsl-gstreamer1.0-full', '', d)} \
"

# Weston VNC (cargt-weston-vnc): mirror the panel to a VNC viewer, with
# mouse and keyboard. Opt-in, because it opens port 5900 on every interface
# and every image built on this one would get it: set CARGT_WESTON_VNC = "1"
# in local.conf, e.g. for test-rack boards. The viewer logs in as root with
# root's password; see CARGT_WESTON_VNC_EMPTY_PASSWORD in its recipe.
CARGT_WESTON_VNC ?= "0"

IMAGE_INSTALL += " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)} \
    ${@'cargt-weston-vnc' if d.getVar('CARGT_WESTON_VNC') == '1' and bb.utils.contains('DISTRO_FEATURES', 'wayland', True, False, d) else ''} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'linux-imx-signature imx-boot-signature u-boot-imx-signature', '','kernel-image kernel-devicetree ', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'lora', 'sx1302-hal lora-packet-forwarder-systemd','', d)} \
    imx-test \
    firmwared \
    cargt-network-config \
    packagegroup-imx-core-tools \
    packagegroup-imx-security \
    curl \
    ${CLINFO} \
    util-linux \
    util-linux-lsblk \
    iperf3 \
    can-utils \
    i2c-tools \
    ppp modemmanager \
    u-boot-fw-utils \
    net-tools \
    mosquitto \
    cargt-python-nm-mqtt \
    libiio-tests \
    tmux \
    mc \
    git \
    ${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'networkmanager networkmanager-nmcli networkmanager-nmtui', '', d)} \
    dtc \
    libiio libiio-tests \
    packagegroup-core-buildessential \
    kernel-modules \
    kernel-module-gud \
    kernel-dev \
    kernel-devsrc \
    libp11 opensc openssl-bin \
    ${@bb.utils.contains('MACHINE_FEATURES', 'morsemicro', 'morsemicro-driver morsemicro-firmware morse-ctrl', bb.utils.contains('MACHINE_FEATURES', 'wifi', 'nxp-wifi-systemd', '', d) + ' ' + bb.utils.contains('MACHINE_FEATURES', 'bluetooth', 'nxp-bluetooth-systemd', '', d), d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'rdp', 'freerdp', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'vnc', 'neatvnc', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'camera', 'gstreamer1.0-plugins-good-video4linux2 gstreamer1.0-plugins-bad-waylandsink gstreamer1.0-plugins-base-videoconvertscale gstreamer1.0-plugins-base-compositor', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'nfc-click', 'libnfc-nci-linux', '', d)} \
    teleport \
    swupdate swupdate-progress swupdate-www \
    grow-data-part \
    ${@bb.utils.contains('WKS_FILE', 'cargt-dev.wks.in', bb.utils.contains('MACHINE_FEATURES', 'optee', 'optee-storage-data', '', d), '', d)} \
    board-version \
    v4l-utils \
    libdrm-tests \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'xrandr', '', d)} \
"

CLINFO              ?= ""
CLINFO:imxgpu        = "clinfo"
CLINFO:mx8mm-nxp-bsp = ""
CLINFO:mx7-nxp-bsp   = ""

DOCKER            ?= ""
DOCKER:mx8-nxp-bsp = "docker"

export IMAGE_BASENAME = "cargt-image-dev"

ROOTFS_POSTPROCESS_COMMAND:append = "nfs_symlink; "
nfs_symlink() {
    ln -fs ${IMAGE_ROOTFS} ${TMPDIR}/../rootfs
}

# GPU/CPU stress and benchmark tools for i.MX 95 bring-up
IMAGE_INSTALL:append:mx95-nxp-bsp = " stress-ng glmark2"
