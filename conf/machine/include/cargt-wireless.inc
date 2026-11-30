# Cargt Wi-Fi / Bluetooth radio selection, shared by every Cargt i.MX machine.
#
# CARGT_WIRELESS names the radio fitted to the board, and this file turns it
# into MACHINE_FEATURES. Set it where the radio is soldered:
#   - SOM include (conf/machine/include/<soc>-cargt-<som>.inc), when the radio
#     is on the SOM (00363, 00377, 00359);
#   - machine .conf, when the radio is on the carrier or in a carrier slot
#     (00326 M.2).
# Use "?=" there, so a product machine conf or local.conf can override it with
# a plain "=", for example CARGT_WIRELESS = "none" for a SOM built without its
# radio. SOMs without a radio (00324, 00414) leave it unset.
#
# Values:
#   none   no Wi-Fi or Bluetooth radio
#   iw612  NXP IW612 (Wi-Fi 6 + Bluetooth LE), SDIO + UART
#
# Machines must not add wifi, bluetooth or chip flags (nxpiw612-sdio,
# nxpwifi-*, nxp9098-*, ...) themselves; add a value here instead.
CARGT_WIRELESS ??= "none"

CARGT_WIRELESS_FEATURES[none] = ""
# nxpiw612-sdio is the upstream (meta-freescale imx-base.inc) IW612 flag: it
# installs firmware-nxp-wifi-nxpiw612-sdio (plus -nxp-common, which carries
# wifi_mod_para.conf) and kernel-module-nxp-wlan. wifi and bluetooth install
# nxp-wifi-systemd and nxp-bluetooth-systemd in the Cargt images.
CARGT_WIRELESS_FEATURES[iw612] = "wifi bluetooth nxpiw612-sdio"

MACHINE_FEATURES:append = " ${@(lambda f: f if f is not None else bb.fatal('CARGT_WIRELESS = \"%s\" is not a known radio, see conf/machine/include/cargt-wireless.inc' % d.getVar('CARGT_WIRELESS')))(d.getVarFlag('CARGT_WIRELESS_FEATURES', d.getVar('CARGT_WIRELESS')))}"

# meta-imx-bsp adds nxpaw693-sdio to every i.MX 93 machine (for the NXP EVK's
# AW693 module), which installs AW693 firmware and the NXP Wi-Fi driver. No
# Cargt board has an AW693, so drop it through meta-imx's own removal list.
MACHINE_FEATURES_IMX_REMOVALS:append = " nxpaw693-sdio"
