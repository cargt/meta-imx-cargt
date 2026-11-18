# Bring the on-screen keyboard back after Weston deactivates text input
# (for example when weston-keyboard restarts): cog kept the old input
# method context, so focusing a text field never activated text input again.
FILESEXTRAPATHS:prepend := "${THISDIR}/cog:"

SRC_URI += "file://0001-wl-reactivate-text-input-v1-after-the-compositor-deactivates-it.patch"
