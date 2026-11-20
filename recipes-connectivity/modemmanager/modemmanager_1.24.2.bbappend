# u-blox plugin fixes for the LEXI-R10401D. Drop each patch once upstream
# ModemManager carries an equivalent fix.
# 0001: an unknown model stalled modem setup because the supported-bands
#       lookup failed without setting an error.
# 0002: the module rejects ATZ (+CME ERROR: 100), which made every enable fail.
# 0003: the module rejects +GCAP/+WS46=?/+URAT=?, so it was taken for a
#       GSM/UMTS-only modem; +CEREG was never used and connecting timed out.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI += " \
    file://0001-ublox-set-an-error-when-the-model-has-no-supported-b.patch \
    file://0002-ublox-don-t-fail-enabling-when-the-module-rejects-AT.patch \
    file://0003-ublox-detect-LTE-through-CEREG-when-GCAP-and-WS46-ar.patch \
"
