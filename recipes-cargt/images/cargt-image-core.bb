LICENSE = "MIT"

inherit core-image

IMAGE_FEATURES += " \    
    ${@bb.utils.contains('MACHINE_FEATURES', 'squashfs', 'read-only-rootfs','', d)} \
    allow-empty-password \
    allow-root-login \
    post-install-logging \
    tools-profile \
    tools-sdk \
    package-management \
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

IMAGE_INSTALL += " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11 wayland', 'weston-xwayland xterm', '', d)} \
    imx-test \
    firmwared \
    cargt-network-config \
    packagegroup-imx-core-tools \
    packagegroup-imx-security \
    curl \
    ${CLINFO} \
    kernel-image \
	kernel-devicetree \
    util-linux \
    util-linux-lsblk \
    iperf3 \
    can-utils \
    i2c-tools \
    ${@bb.utils.contains('MACHINE_FEATURES', 'morsemicro', 'morsemicro-driver morsemicro-firmware morse-ctrl', bb.utils.contains('MACHINE_FEATURES', 'wifi', 'nxp-wifi-systemd', '', d) + ' ' + bb.utils.contains('MACHINE_FEATURES', 'bluetooth', 'nxp-bluetooth-systemd', '', d), d)} \
    u-boot-fw-utils \
    net-tools \
    mosquitto \
    libiio-tests \
    ${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'networkmanager-daemon networkmanager-wifi networkmanager-nmcli', '', d)} \
    swupdate swupdate-progress swupdate-www \
    grow-data-part \
    ${@bb.utils.contains('WKS_FILE', 'cargt-dev.wks.in', bb.utils.contains('MACHINE_FEATURES', 'optee', 'optee-storage-data', '', d), '', d)} \
    board-version \
"

# No cellular/dial-up stack in core, by design: cargt-image-dev and -chrome
# carry ppp and ModemManager. Core installs NetworkManager's daemon, Wi-Fi
# plugin and nmcli rather than the "networkmanager" meta-package, which
# recommends every plugin: Bluetooth needs WWAN, WWAN needs modemmanager, and
# PPP needs ppp. (BAD_RECOMMENDATIONS would be neater, but package_deb ignores
# it.) So core has no cellular data (e.g. a LEXI-R10) and no NetworkManager
# Bluetooth PAN/DUN. A product on core that needs them adds
# "modemmanager networkmanager-wwan" (plus "ppp" for dial-up modems, and
# "networkmanager-bluetooth" for Bluetooth tethering) to its IMAGE_INSTALL.

CLINFO              ?= ""
CLINFO:imxgpu        = "clinfo"
CLINFO:mx8mm-nxp-bsp = ""
CLINFO:mx7-nxp-bsp   = ""

DOCKER            ?= ""
DOCKER:mx8-nxp-bsp = "docker"

export IMAGE_BASENAME = "cargt-image-core"

ROOTFS_POSTPROCESS_COMMAND:append = "nfs_symlink; "
nfs_symlink() {
    ln -fs ${IMAGE_ROOTFS} ${TMPDIR}/../rootfs
}




