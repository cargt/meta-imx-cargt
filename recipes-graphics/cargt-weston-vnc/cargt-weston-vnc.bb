SUMMARY = "Mirror the Weston desktop to a VNC viewer (opt-in, dev images)"
DESCRIPTION = "Runs Weston's VNC backend next to the DRM backend, mirroring \
the panel to a VNC viewer with mouse and keyboard input. The viewer logs \
in as the user Weston runs as (PAM, with a lockout); the session is \
TLS-encrypted with a per-board self-signed key pair."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit systemd allarch

SRC_URI = " \
    file://cargt-weston-vnc \
    file://cargt-vnc.conf \
    file://cargt-weston-vnc-keys.service \
    file://weston-remote-access \
"

# "1": let the viewer log in when the user Weston runs as (root) has an
# empty password, as on dev images. Only for boards on a closed network,
# such as a test rack: anyone who reaches port 5900 then gets the desktop,
# and any terminal on it. pam_unix doesn't check the typed password for an
# account without one, so any password works and the lockout never triggers.
# Default "0": set a root password (passwd) first.
CARGT_WESTON_VNC_EMPTY_PASSWORD ?= "0"
S = "${UNPACKDIR}"

do_install() {
    install -Dm 0755 ${UNPACKDIR}/cargt-weston-vnc ${D}${libexecdir}/cargt-weston-vnc
    install -Dm 0644 ${UNPACKDIR}/cargt-vnc.conf ${D}${systemd_system_unitdir}/weston.service.d/cargt-vnc.conf
    install -Dm 0644 ${UNPACKDIR}/cargt-weston-vnc-keys.service ${D}${systemd_system_unitdir}/cargt-weston-vnc-keys.service
    install -d ${D}${sysconfdir}/pam.d
    sed -e 's/ @NULLOK@/${@" nullok" if d.getVar("CARGT_WESTON_VNC_EMPTY_PASSWORD") == "1" else ""}/' \
        ${UNPACKDIR}/weston-remote-access > ${D}${sysconfdir}/pam.d/weston-remote-access
    chmod 0644 ${D}${sysconfdir}/pam.d/weston-remote-access
}

SYSTEMD_SERVICE:${PN} = "cargt-weston-vnc-keys.service"

FILES:${PN} = " \
    ${libexecdir}/cargt-weston-vnc \
    ${systemd_system_unitdir}/weston.service.d/cargt-vnc.conf \
    ${systemd_system_unitdir}/cargt-weston-vnc-keys.service \
    ${sysconfdir}/pam.d/weston-remote-access \
"

RDEPENDS:${PN} = "weston-vnc weston-init openssl-bin pam-plugin-unix pam-plugin-faillock"
