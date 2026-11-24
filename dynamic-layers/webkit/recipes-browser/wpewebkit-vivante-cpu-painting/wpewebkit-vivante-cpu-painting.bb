SUMMARY = "Make WPE WebKit paint on the CPU on Vivante GPUs"
DESCRIPTION = "Sets WEBKIT_SKIA_ENABLE_CPU_RENDERING=1 for every process: \
systemd services (Weston and anything it starts, kiosk units), systemd user \
services, SSH sessions and login shells. On Vivante GPUs, WebKit's Skia GPU \
painting makes the GPU hit an MMU fault that galcore 6.4.11 never recovers \
from, and the whole display freezes. Compositing still uses the GPU."
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = " \
    file://50-cargt-webkit-cpu-painting.conf \
    file://50-cargt-webkit-cpu-painting-sshd.conf \
    file://cargt-webkit-cpu-painting.sh \
"

S = "${UNPACKDIR}"

# Only Vivante (galcore) GPUs need it; wpewebkit pulls it in on imxviv.
COMPATIBLE_MACHINE = "(imxviv)"
PACKAGE_ARCH = "${MACHINE_ARCH}"

do_install() {
    install -Dm 0644 ${S}/50-cargt-webkit-cpu-painting.conf \
        ${D}${systemd_unitdir}/system.conf.d/50-cargt-webkit-cpu-painting.conf
    install -Dm 0644 ${S}/50-cargt-webkit-cpu-painting.conf \
        ${D}${systemd_unitdir}/user.conf.d/50-cargt-webkit-cpu-painting.conf
    install -Dm 0644 ${S}/50-cargt-webkit-cpu-painting-sshd.conf \
        ${D}${sysconfdir}/ssh/sshd_config.d/50-cargt-webkit-cpu-painting.conf
    install -Dm 0644 ${S}/cargt-webkit-cpu-painting.sh \
        ${D}${sysconfdir}/profile.d/cargt-webkit-cpu-painting.sh
}

FILES:${PN} = " \
    ${systemd_unitdir}/system.conf.d \
    ${systemd_unitdir}/user.conf.d \
    ${sysconfdir}/ssh/sshd_config.d \
    ${sysconfdir}/profile.d \
"
