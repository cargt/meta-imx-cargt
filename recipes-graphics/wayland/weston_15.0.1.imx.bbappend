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

# The restyled keyboard draws its backspace, tab and arrow labels with DejaVu
# Sans; Liberation Sans (weston's own RRECOMMENDS) lacks those glyphs.
RRECOMMENDS:${PN}:append = " ttf-dejavu-sans"
