SUMMARY = "Mirror the Weston desktop to a VNC viewer (dev images)"
DESCRIPTION = "Runs Weston's VNC backend next to the DRM backend, mirroring \
the panel to a VNC viewer with mouse and keyboard input. The viewer logs \
in as the user Weston runs as (PAM); the session is TLS-encrypted with a \
per-board self-signed key pair."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit systemd allarch

SRC_URI = " \
    file://cargt-weston-vnc \
    file://cargt-vnc.conf \
    file://cargt-weston-vnc-keys.service \
"
S = "${UNPACKDIR}"

do_install() {
    install -Dm 0755 ${UNPACKDIR}/cargt-weston-vnc ${D}${libexecdir}/cargt-weston-vnc
    install -Dm 0644 ${UNPACKDIR}/cargt-vnc.conf ${D}${systemd_system_unitdir}/weston.service.d/cargt-vnc.conf
    install -Dm 0644 ${UNPACKDIR}/cargt-weston-vnc-keys.service ${D}${systemd_system_unitdir}/cargt-weston-vnc-keys.service
}

SYSTEMD_SERVICE:${PN} = "cargt-weston-vnc-keys.service"

FILES:${PN} = " \
    ${libexecdir}/cargt-weston-vnc \
    ${systemd_system_unitdir}/weston.service.d/cargt-vnc.conf \
    ${systemd_system_unitdir}/cargt-weston-vnc-keys.service \
"

RDEPENDS:${PN} = "weston-vnc weston-init openssl-bin"
