# Make RDP screen sharing work with use-g2d=true on rotated outputs. NXP's
# screen-share left the damage in global coordinates for G2D, so on a rotated
# panel the G2D readback failed and the RDP client got a black frame. This
# append is tied to the 15.0.1.imx version so a BSP update has to recheck it.
FILESEXTRAPATHS:prepend := "${THISDIR}/weston:"

# Show the on-screen keyboard (weston-keyboard) on touch-only boards. Weston
# placed the input panel only for a seat with a keyboard, so with just a
# touchscreen a focused text field never brought it up. The keyboard itself
# is restyled to span the display in the Cargt brand colors.
SRC_URI += " \
    file://0001-screen-share-transform-damage-to-output-coordinates-with-G2D.patch \
    file://0002-desktop-shell-show-the-input-panel-on-seats-without-a-keyboard.patch \
    file://0003-clients-keyboard-fit-the-keyboard-to-the-display-and-use-Cargt-colors.patch \
    file://0004-clients-keyboard-ignore-keys-while-no-text-input-is-active.patch \
"

# Remote seats (RDP screen-share, VNC) come and go with each client. Remove
# the wl_seat and zwp_input_method_v1 globals before destroying them, so a
# client binding one mid-disconnect doesn't die on "invalid global".
# VNC backend (below): build it against meta-oe's aml 1.0, let
# it mirror an output composed with G2D, which i.MX 93 and i.MX 95 use, and
# let VNC clients drive the existing seat ([vnc] shared-seat), since
# Chromium ignores a second wl_seat. weston-screenshooter --output captures
# just the panel; it hung waiting on the VNC output while no client was on.
SRC_URI += " \
    file://0005-libweston-remove-the-wl_seat-global-before-destroyin.patch \
    file://0006-text-backend-remove-the-input_method-global-before-d.patch \
    file://0007-backend-vnc-build-against-aml-1.0.patch \
    file://0008-backend-vnc-support-the-G2D-renderer.patch \
    file://0009-backend-vnc-add-a-shared-seat-option.patch \
    file://0010-clients-screenshot-add-output-to-capture-one-output.patch \
"

# The restyled keyboard draws its backspace, tab and arrow labels with DejaVu
# Sans; Liberation Sans (weston's own RRECOMMENDS) lacks those glyphs.
RRECOMMENDS:${PN}:append = " ttf-dejavu-sans"

# Build Weston's VNC backend (vnc-backend.so), so a dev image can mirror the
# panel to a VNC viewer with mouse and keyboard (cargt-weston-vnc). It is
# here, not in weston_%.bbappend, because it needs patch 0007 above: Weston
# 15 asks for aml 0.3, and meta-oe has aml 1.0. Another Weston version
# builds without VNC until its append carries an equivalent patch. Unlike
# RDP, Weston's VNC backend checks a login: the user Weston runs as,
# through PAM. Building it on every machine keeps one Weston per SoC family
# in the sstate cache, like RDP in weston_%.bbappend. Only dev images
# install it: vnc-backend.so is in weston-vnc, which pulls in neatvnc, aml
# and gnutls. Other images get the same weston and
# libweston packages, with libweston linked to libpam, which every Cargt
# distro already ships.
PACKAGECONFIG:append = " vnc"
DEPENDS += "aml"

PACKAGES =+ "${PN}-vnc"
SUMMARY:${PN}-vnc = "Weston VNC backend"
FILES:${PN}-vnc = "${libdir}/libweston-${WESTON_MAJOR_VERSION}/vnc-backend.so"
RDEPENDS:${PN}-vnc += "libweston-${WESTON_MAJOR_VERSION}"

# cargt-weston-vnc ships the PAM file (/etc/pam.d/weston-remote-access),
# with a lockout and with empty passwords refused unless the image opts in.
# Weston's own includes "login", whose nullok_secure fails without a tty.
# Without a PAM file, every VNC login is refused.
do_install:append() {
    rm -f ${D}${sysconfdir}/pam.d/weston-remote-access
    rmdir --ignore-fail-on-non-empty ${D}${sysconfdir}/pam.d ${D}${sysconfdir} 2>/dev/null || true
}
