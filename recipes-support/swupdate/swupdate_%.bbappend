LICENSE = "CLOSED"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://cargt-swupdate-mods.cfg \
            "

FILESEXTRAPATHS:prepend := "${THISDIR}/swupdate:" 
SRC_URI += " file://swupdate.cfg \
            "

SW_VER_STRING ?= "undefined"

do_install:append() {
    mkdir -p ${D}/etc
    cp -f ${WORKDIR}/swupdate.cfg ${D}/etc/swupdate.cfg         
}

# update.sh starts a trial boot with rollback only for a rootfs with
# cargt-ab-boot, which marks the trial good; every image with SWUpdate has it.
RDEPENDS:${PN} += "lua tar zstd cargt-ab-boot"
DEPENDS += "kern-tools-native systemd"


