LICENSE = "CLOSED"
inherit systemd

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "nodejs.service"

S = "${UNPACKDIR}"

SRC_URI:append = " file://nodejs.service \
                   file://main.js \
                   "

FILES:${PN} += "${systemd_unitdir}/system/nodejs.service \
                ${libdir}/node/main.js \
                "

do_install() {
  install -d ${D}/${systemd_unitdir}/system
  install -m 0644 ${UNPACKDIR}/nodejs.service ${D}/${systemd_unitdir}/system
  install -d ${D}/${libdir}/node
  install -m 0644 ${UNPACKDIR}/main.js ${D}/${libdir}/node
}

