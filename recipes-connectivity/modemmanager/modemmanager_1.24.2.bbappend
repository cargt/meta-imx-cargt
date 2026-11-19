# u-blox plugin: an unknown model (e.g. LEXI-R10401D) stalled modem setup
# because the supported-bands lookup failed without setting an error. Drop
# once upstream ModemManager carries the fix.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += "file://0001-ublox-set-an-error-when-the-model-has-no-supported-b.patch"
