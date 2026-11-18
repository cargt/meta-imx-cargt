LICENSE = "CLOSED"
inherit systemd

# Needs the i.MX8MP ISP (isp-imx), which only exists on i.MX8MP machines
COMPATIBLE_MACHINE = "(mx8mp-nxp-bsp)"
PACKAGE_ARCH = "${MACHINE_ARCH}"

DESCRIPTION = "Camera fullscreen display service using GStreamer"
SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "camera-fullscreen.service"

RDEPENDS:${PN} = "bash \
                  gstreamer1.0 \
                  gstreamer1.0-plugins-base \
                  gstreamer1.0-plugins-good \
                  isp-imx \
                  weston \
                  "

S = "${UNPACKDIR}"

SRC_URI:append = " file://camera-fullscreen.service \
                   file://camera-fullscreen.sh \
                   "

FILES:${PN} = "${systemd_unitdir}/system/camera-fullscreen.service \
               ${bindir}/camera-fullscreen.sh \
               "

do_install() {
  install -d ${D}/${systemd_unitdir}/system
  install -m 0644 ${UNPACKDIR}/camera-fullscreen.service ${D}/${systemd_unitdir}/system

  install -d ${D}/${bindir}
  install -m 0755 ${UNPACKDIR}/camera-fullscreen.sh ${D}/${bindir}
}
