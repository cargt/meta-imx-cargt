SUMMARY = "Cargt network configuration for systemd-networkd and NetworkManager"
DESCRIPTION = "Ethernet/bridge/WLAN/CAN/USB-modem .network and .netdev files \
for systemd-networkd, its preset and wait-online drop-in, and NetworkManager \
conf.d drop-ins, chosen by the distro's network manager and the machine's \
features. On NetworkManager distros networkd runs only on machines that need \
it (MACHINE_FEATURES can or morsemicro-ap), limited to those interfaces."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

# The installed files depend on MACHINE_FEATURES (can, morsemicro-ap), so this is
# machine-specific. They used to be installed by systemd_%.bbappend, which made
# systemd (packaged for the shared tune arch) differ between machines: each
# machine overwrote the others' systemd in the feed and rebuilt everything
# signed against it.
PACKAGE_ARCH = "${MACHINE_ARCH}"

# Takes these files over from systemd packages built before the split (they were
# installed by systemd_%.bbappend) on devices being upgraded. Unversioned on
# purpose: upstream systemd ships nothing at these paths, and a version bound
# would have to track systemd's PV and PR-server revision.
RREPLACES:${PN} = "systemd"

S = "${UNPACKDIR}"

SRC_URI += "file://10-bridge.netdev \
            file://20-bridge.network \
            file://50-br0-member-eth0.network \
            file://50-eth0-dhcp.network \
            file://51-eth1-dhcp.network \
            file://51-br0-member-eth1.network \
            file://52-wlan0.network \
            file://52-br0-member-wlan0.network \
            file://81-can1.network \
            file://80-can0.network \
            file://50-cargt-networkmanager-wait-online.conf \
            file://00-cargt-networkd-on.preset \
            file://00-cargt-networkd-off.preset \
            file://79-usb-modem-net.network \
            file://50-cargt-usb-modem-route-metric.conf \
        "

CARGT_NM = "${@bb.utils.contains('DISTRO_FEATURES', 'networkmanager', 'true', 'false', d)}"
CARGT_CAN = "${@bb.utils.contains('MACHINE_FEATURES', 'can', 'true', 'false', d)}"
CARGT_MM_AP = "${@bb.utils.contains('MACHINE_FEATURES', 'morsemicro-ap', 'true', 'false', d)}"
# Interfaces networkd manages on a NetworkManager distro, as a NetworkManager
# device match; NetworkManager is told to leave them alone. Empty: networkd off.
CARGT_NETWORKD_MATCH = "${@';'.join((['interface-name:can*'] if bb.utils.contains('MACHINE_FEATURES', 'can', True, False, d) else []) + (['interface-name:wlan0'] if bb.utils.contains('MACHINE_FEATURES', 'morsemicro-ap', True, False, d) else []))}"

do_install() {

    install -d ${D}${sysconfdir}/systemd/network

    # Configure the Ethernet networks
    # Install bridge mode devices if we are an access point
    if ${@bb.utils.contains('DISTRO_FEATURES', 'cargt-ap', 'true', 'false', d)}; then
        install -Dm 0644 ${UNPACKDIR}/10-bridge.netdev ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/20-bridge.network ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/50-br0-member-eth0.network ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/51-br0-member-eth1.network ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/52-br0-member-wlan0.network ${D}${sysconfdir}/systemd/network/
        # USB cellular modem data ports: DHCP, but never the preferred default route
        install -Dm 0644 ${UNPACKDIR}/79-usb-modem-net.network ${D}${sysconfdir}/systemd/network/
    elif ${CARGT_NM}; then
        # NetworkManager owns every Ethernet interface. oe-core's catch-all
        # 80-wired.network isn't installed on NetworkManager distros
        # (systemd-conf's dhcp-ethernet is off, see cargt-imx-base.inc), so
        # networkd only touches interfaces named in this package's files.
        # Modem data ports only as a fallback default route in NetworkManager
        install -Dm 0644 ${UNPACKDIR}/50-cargt-usb-modem-route-metric.conf \
            ${D}${sysconfdir}/NetworkManager/conf.d/50-cargt-usb-modem-route-metric.conf
        if ${CARGT_MM_AP}; then
            install -Dm 0644 ${UNPACKDIR}/52-wlan0.network ${D}${sysconfdir}/systemd/network/
        fi
    else
        # No NetworkManager in this distro (e.g. fsl-imx-xwayland), so let
        # networkd run DHCP on eth0/eth1 rather than leaving them unmanaged
        install -Dm 0644 ${UNPACKDIR}/50-eth0-dhcp.network ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/51-eth1-dhcp.network ${D}${sysconfdir}/systemd/network/
        # USB cellular modem data ports: DHCP, but never the preferred default route
        install -Dm 0644 ${UNPACKDIR}/79-usb-modem-net.network ${D}${sysconfdir}/systemd/network/
        if ${CARGT_MM_AP}; then
            install -Dm 0644 ${UNPACKDIR}/52-wlan0.network ${D}${sysconfdir}/systemd/network/
        fi
    fi

    # Configure the CAN networks on machines that have CAN (the 00365 carrier)
    if ${CARGT_CAN}; then
        install -Dm 0644 ${UNPACKDIR}/80-can0.network ${D}${sysconfdir}/systemd/network/
        install -Dm 0644 ${UNPACKDIR}/81-can1.network ${D}${sysconfdir}/systemd/network/
    fi

    # On NetworkManager distros systemd doesn't enable networkd itself
    # (SYSTEMD_AUTO_ENABLE in systemd_%.bbappend); this preset decides, per
    # machine, whether it runs. Without anything for it to manage it stays off,
    # so the image has exactly one network manager.
    if ${CARGT_NM}; then
        if [ -n "${CARGT_NETWORKD_MATCH}" ]; then
            install -Dm 0644 ${UNPACKDIR}/00-cargt-networkd-on.preset \
                ${D}${systemd_unitdir}/system-preset/00-cargt-networkd.preset
            install -d ${D}${sysconfdir}/NetworkManager/conf.d
            printf '# systemd-networkd manages these (see /etc/systemd/network), so\n# NetworkManager keeps its hands off them.\n[device-cargt-networkd]\nmatch-device=%s\nmanaged=0\n' "${CARGT_NETWORKD_MATCH}" \
                > ${D}${sysconfdir}/NetworkManager/conf.d/90-cargt-networkd-devices.conf
            chmod 0644 ${D}${sysconfdir}/NetworkManager/conf.d/90-cargt-networkd-devices.conf
        else
            install -Dm 0644 ${UNPACKDIR}/00-cargt-networkd-off.preset \
                ${D}${systemd_unitdir}/system-preset/00-cargt-networkd.preset
        fi
    fi

    # Skip networkd's wait-online when NetworkManager is installed (see the drop-in)
    install -Dm 0644 ${UNPACKDIR}/50-cargt-networkmanager-wait-online.conf \
        ${D}${systemd_system_unitdir}/systemd-networkd-wait-online.service.d/50-cargt-networkmanager-wait-online.conf

}


FILES:${PN} = "${sysconfdir}/systemd/network ${systemd_system_unitdir}/systemd-networkd-wait-online.service.d \
    ${systemd_unitdir}/system-preset ${sysconfdir}/NetworkManager/conf.d"
