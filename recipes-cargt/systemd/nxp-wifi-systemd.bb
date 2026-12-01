LICENSE = "CLOSED"
# r1: the unit skips when no SDIO radio enumerated. Bumped so "apt upgrade"
# replaces the old unit on boards that already have it (e.g. a radio-less
# 00324-00326 upgraded from an image that still installed it), even where
# the feed has no PR server.
PR = "r1"
inherit systemd

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "nxp-wifi.service"

S = "${UNPACKDIR}"

SRC_URI:append = " file://nxp-wifi.service "
FILES:${PN} = "${systemd_unitdir}/system/nxp-wifi.service"

do_install() {
  install -d ${D}/${systemd_unitdir}/system
  install -m 0644 ${UNPACKDIR}/nxp-wifi.service ${D}/${systemd_unitdir}/system
}



# iw loads the regulatory database and checks the country, and `iw reg reload`
# needs regulatory.db, from wireless-regdb-static (see nxp-wifi.service).
RDEPENDS:${PN} += "iw wireless-regdb-static"
