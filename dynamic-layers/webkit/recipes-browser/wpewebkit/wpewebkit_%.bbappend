# WebKit features a Cargt image doesn't need, left out to save flash (speech
# synthesis alone pulls in 27 MB of flite). Video, audio and Media Source
# stay. To build them back in, set CARGT_WEBKIT_TRIM = "" in local.conf; that
# also drops reduce-size. webdriver has no PACKAGECONFIG in the 2.52 recipe,
# but meta-webkit turns it on by default from 2.54.
CARGT_WEBKIT_TRIM ?= "accessibility avif gamepad jpegxl libbacktrace mediastream remote-inspector speech-synthesis spellcheck sysprof webdriver"
PACKAGECONFIG:remove = "${CARGT_WEBKIT_TRIM}"
PACKAGECONFIG:append = "${@' reduce-size' if d.getVar('CARGT_WEBKIT_TRIM') else ''}"

# Video needs GStreamer's mpegts library (plugins-bad) from 2.54 on, but the
# recipe only depends on plugins-bad through mediastream.
DEPENDS:append = " gstreamer1.0-plugins-bad"

# i.MX 95: mali-imx.inc sets RPROVIDES:${PN}-libgles2 from an anonymous
# function, after bitbake expands keys, so wpewebkit's explicit "libgles2"
# RDEPENDS can't be resolved. shlibdeps still pulls in mali-imx-libgles2.
RDEPENDS:${PN}:remove:mx95-nxp-bsp = "libgles2"
# cog's Wayland platform can't run on the Mali driver (no
# eglCreateWaylandBufferFromImageWL); MiniBrowser on WPEPlatform can.
PACKAGECONFIG:append:mx95-nxp-bsp = " wpe-platform minibrowser"

# Vivante GPUs: paint on the CPU for every way WebKit can be started, not just
# the cargt-webkit-browser launcher (galcore MMU-fault hang).
RDEPENDS:${PN}:append:imxviv = " wpewebkit-vivante-cpu-painting"
