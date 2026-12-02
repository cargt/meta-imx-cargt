LICENSE = "MIT"

inherit core-image
require recipes-cargt/images/cargt-image-wireless.inc

IMAGE_FEATURES += " \    
    ${@bb.utils.contains('MACHINE_FEATURES', 'squashfs', 'read-only-rootfs','', d)} \
    debug-tweaks \
    tools-profile \
    tools-sdk \
    package-management \
    splash \
    nfs-client \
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

IMAGE_INSTALL += " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)} \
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
    mosquitto \
    cargt-python-nm-mqtt \
    libiio-tests \
    tmux \
    mc \
    git \
    ${@bb.utils.contains('DISTRO_FEATURES', 'connman', 'connman-tools connman-tests connman-client', '', d)} \
    ${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'networkmanager-daemon networkmanager-nmcli networkmanager-ppp networkmanager-wwan ${CARGT_NM_WIFI} ${CARGT_NM_BLUETOOTH}', '', d)} \
    dtc \
    libiio libiio-tests \
    packagegroup-core-buildessential \
    kernel-modules \
    kernel-dev \
    kernel-devsrc \
    libp11 opensc openssl-bin \
    ${CARGT_RADIO_INSTALL} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'rdp', 'freerdp', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'vnc', 'neatvnc', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'nfc-click', 'libnfc-nci-linux', '', d)} \
    teleport \
    swupdate swupdate-progress swupdate-www \
    grow-data-part \
    board-version \
    v4l-utils \
    libdrm-tests xrandr \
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




