# Build Weston's RDP backend (rdp-backend.so) on every i.MX machine. The
# images already ship the [screen-share] section of weston.ini, whose
# command runs weston --backend=rdp-backend.so, but meta-imx's weston recipe
# leaves PACKAGECONFIG[rdp] off, so screen sharing had no backend. Building
# it everywhere, not only on machines with the rdp MACHINE_FEATURE, keeps
# Weston identical across machines of a SoC family, so they share one build
# from the sstate cache. Whether a machine uses it is up to weston-init
# (MACHINE_FEATURES rdp). Weston 15 builds against the freerdp 2.x server
# libraries in meta-oe.
#
# Size cost: PACKAGECONFIG[rdp] makes weston RDEPEND on freerdp, so every
# image with Weston now ships freerdp, even on machines without the rdp
# feature: about 5.2 MiB for the freerdp and winpr libraries and the xfreerdp
# client, plus 0.13 MiB for rdp-backend.so in libweston-15. An image without
# cups, avahi, libusb, xkbfile and a few X11 libraries gains up to 1.5 MiB more
# for them. The Cargt dev and chrome images on rdp machines already ship
# freerdp, so they grow only by the backend.
PACKAGECONFIG:append = " rdp"

# Build Weston's VNC backend (vnc-backend.so), so a dev image can mirror the
# panel to a VNC viewer with mouse and keyboard (cargt-weston-vnc). Unlike
# RDP, Weston's VNC backend checks a login: the user Weston runs as, through
# PAM. Building it on every machine keeps one Weston per SoC family in the
# sstate cache, like RDP above. Only dev images install it: vnc-backend.so
# and its PAM file are in weston-vnc, which pulls in neatvnc, aml, gnutls and
# nettle. Other images get the same weston and libweston packages, with
# libweston linked to libpam, which every Cargt distro already ships.
PACKAGECONFIG:append = " vnc"
DEPENDS += "aml"

PACKAGES =+ "${PN}-vnc"
SUMMARY:${PN}-vnc = "Weston VNC backend"
FILES:${PN}-vnc = " \
    ${libdir}/libweston-${WESTON_MAJOR_VERSION}/vnc-backend.so \
    ${sysconfdir}/pam.d/weston-remote-access \
"
RDEPENDS:${PN}-vnc += "libweston-${WESTON_MAJOR_VERSION}"

# The stock PAM file includes "login", whose pam_unix nullok_secure refuses
# the dev images' empty root password because Weston gives PAM no tty.
FILESEXTRAPATHS:prepend := "${THISDIR}/weston:"
SRC_URI += "file://weston-remote-access"
do_install:append() {
    install -Dm 0644 ${UNPACKDIR}/weston-remote-access ${D}${sysconfdir}/pam.d/weston-remote-access
}
