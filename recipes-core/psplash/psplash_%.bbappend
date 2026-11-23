# Don't start a boot splash on a USB display's framebuffer (GUD adapters on
# cargt-image-dev); see files/zz-cargt-skip-usb.conf.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI += "file://zz-cargt-skip-usb.conf"

do_install:append() {
    if ${@bb.utils.contains('DISTRO_FEATURES', 'systemd', 'true', 'false', d)}; then
        install -Dm 0644 ${UNPACKDIR}/zz-cargt-skip-usb.conf \
            ${D}${systemd_system_unitdir}/psplash-start@.service.d/zz-cargt-skip-usb.conf
    fi
}

FILES:${PN} += "${systemd_system_unitdir}/psplash-start@.service.d"
