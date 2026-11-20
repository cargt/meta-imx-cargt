# Cargt networkd configuration is machine-specific, so it lives in its own
# MACHINE_ARCH package; systemd itself stays identical for every machine.
RRECOMMENDS:${PN}:append:class-target = " cargt-network-config"

# On NetworkManager distros systemd must not enable systemd-networkd itself:
# since Yocto 6.0 networkd is its own package with an explicit SYSTEMD_SERVICE,
# and an explicit enable at rootfs time can't be undone by a preset.
# cargt-network-config's preset decides per machine (on with CAN, off without).
SYSTEMD_AUTO_ENABLE:${PN}-networkd = "${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'disable', 'enable', d)}"
