SUMMARY = "Commit or roll back an A/B trial boot after a SWUpdate update"
DESCRIPTION = "After update.sh (cargt-image-swu) installs a rootfs, U-Boot \
boots it on trial and counts the boots. cargt-ab-commit.service marks the \
trial good once the system is up; cargt-ab-deadline.timer reboots a trial \
boot that never gets there, so U-Boot counts it as failed and falls back to \
the previous slot after bootlimit failures. update.sh only starts a trial \
when the new rootfs has this package."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit systemd allarch

S = "${UNPACKDIR}"

SRC_URI = " \
    file://cargt-ab-boot \
    file://cargt-ab-boot.default \
    file://cargt-ab-commit.service \
    file://cargt-ab-deadline.service \
    file://cargt-ab-deadline.timer \
"

SYSTEMD_AUTO_ENABLE = "enable"
SYSTEMD_SERVICE:${PN} = "cargt-ab-commit.service cargt-ab-deadline.timer"

do_install() {
    install -Dm 0755 ${UNPACKDIR}/cargt-ab-boot ${D}${libexecdir}/cargt-ab-boot
    install -Dm 0644 ${UNPACKDIR}/cargt-ab-boot.default ${D}${sysconfdir}/default/cargt-ab-boot
    install -d ${D}${sysconfdir}/cargt-ab-boot/commit.d
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${UNPACKDIR}/cargt-ab-commit.service ${UNPACKDIR}/cargt-ab-deadline.service \
        ${UNPACKDIR}/cargt-ab-deadline.timer ${D}${systemd_system_unitdir}/
}

# SYSTEMD_SERVICE packages only the units it enables; the timer starts the
# deadline service.
FILES:${PN} += "${libexecdir}/cargt-ab-boot ${sysconfdir}/cargt-ab-boot \
    ${systemd_system_unitdir}/cargt-ab-deadline.service"
CONFFILES:${PN} = "${sysconfdir}/default/cargt-ab-boot"

RDEPENDS:${PN} = "libubootenv-bin util-linux-findfs"
