LICENSE = "CLOSED"
# r1: the unit skips when no SDIO radio enumerated. Bumped so "apt upgrade"
# replaces the old unit on boards that already have it (e.g. a radio-less
# 00324-00326 upgraded from an image that still installed it), even where
# the feed has no PR server.
PR = "r1"
inherit systemd

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "nxp-bluetooth.service"

S = "${UNPACKDIR}"

SRC_URI:append = " file://nxp-bluetooth.service file://nxp-bluetooth.conf "
# bluetoothctl and bluetoothd power the controller on
RDEPENDS:${PN} = "bluez5"

FILES:${PN} = "${systemd_unitdir}/system/nxp-bluetooth.service ${sysconfdir}/modprobe.d/nxp-bluetooth.conf"

do_install() {
  install -d ${D}/${systemd_unitdir}/system
  install -m 0644 ${UNPACKDIR}/nxp-bluetooth.service ${D}/${systemd_unitdir}/system
  install -d ${D}${sysconfdir}/modprobe.d
  install -m 0644 ${UNPACKDIR}/nxp-bluetooth.conf ${D}${sysconfdir}/modprobe.d
}
