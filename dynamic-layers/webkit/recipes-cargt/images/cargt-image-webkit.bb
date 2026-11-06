SUMMARY = "cargt-image-dev with the WPE WebKit browser"
LICENSE = "MIT"

require recipes-cargt/images/cargt-image-dev.bb

export IMAGE_BASENAME = "cargt-image-webkit"

# The i.MX 91 has no display output (no LVDS or MIPI DSI)
COMPATIBLE_MACHINE:mx91-nxp-bsp = "(-)"

IMAGE_INSTALL:append = " cargt-webkit-browser"

ROOTFS_POSTPROCESS_COMMAND:append = "install_webkit_launcher; "

install_webkit_launcher() {
    ini=${IMAGE_ROOTFS}${sysconfdir}/xdg/weston/weston.ini
    [ -f $ini ] || return 0
    grep -q "path=/usr/bin/cargt-webkit-browser" $ini && return 0
    printf "\n[launcher]\nicon=/usr/share/weston/icon/cargt-webkit-browser.png\npath=/usr/bin/cargt-webkit-browser\n" >> $ini
}
