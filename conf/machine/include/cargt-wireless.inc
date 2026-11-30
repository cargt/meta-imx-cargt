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
#   none    no Wi-Fi or Bluetooth radio: sets cargt-no-wireless (below)
#   iw612   NXP IW612 (Wi-Fi 6 + Bluetooth LE), SDIO + UART
#   mm6108  Morse Micro MM6108 Wi-Fi HaLow (00375 M.2 module), no Bluetooth
#
# Machines must not add wifi, bluetooth or chip flags (nxpiw612-sdio,
# nxpwifi-*, nxp9098-*, ...) themselves; add a value here instead.
# classes/cargt-wireless-check.bbclass enforces this at parse time: an unknown
# value, or "none" next to wifi, bluetooth, morsemicro or an nxp* flag (a
# machine that adds its own flags but never pulls in a SOM include), stops
# the parse with an error.
CARGT_WIRELESS ??= "none"
INHERIT += "cargt-wireless-check"

# cargt-no-wireless: the Cargt images install no Wi-Fi or Bluetooth software,
# linux-imx builds without the Bluetooth and 802.11 stacks
# (cargt_no_wireless_kernel_config_mods.cfg), and on a SOM whose DT describes a
# radio, every DTB the machine builds includes CARGT_NO_WIRELESS_DTSI, so the
# radio is left powered down and never probed (DTB file names don't change).
CARGT_WIRELESS_FEATURES_none = "cargt-no-wireless"
# nxpiw612-sdio is the upstream IW612 flag. meta-freescale's imx-base.inc
# (the one the machines include: it comes before this layer's own
# conf/machine/include/imx-base.inc copy in BBPATH, and that copy has no
# IW612 mapping) adds firmware-nxp-wifi-nxpiw612-sdio to MACHINE_FIRMWARE and
# kernel-module-nxp-wlan (moal) to MACHINE_EXTRA_RRECOMMENDS; the firmware
# package RDEPENDS on -nxp-common (wifi_mod_para.conf) and carries this
# layer's uartuart_n61x_v1.bin.se (firmware-nxp-wifi_%.bbappend). meta-imx-bsp
# adds nxp-wlan-sdk. wifi and bluetooth install nxp-wifi-systemd and
# nxp-bluetooth-systemd in the Cargt images.
CARGT_WIRELESS_FEATURES_iw612 = "wifi bluetooth nxpiw612-sdio"
# morsemicro makes the Cargt images install the HaLow driver and firmware in
# place of the NXP Wi-Fi and Bluetooth services.
CARGT_WIRELESS_FEATURES_mm6108 = "wifi morsemicro"

# A plain nested reference (not a varflag lookup), so bitbake tracks which
# table entry each machine uses and rehashes when one changes. An unknown
# value is caught by cargt-wireless-check.bbclass.
MACHINE_FEATURES:append = " ${CARGT_WIRELESS_FEATURES_${CARGT_WIRELESS}}"

# DT include (in recipes-kernel/linux/linux-imx) that
# leaves this SOM's radio unused, for CARGT_WIRELESS = "none". Set by SOM
# includes whose DT describes a soldered radio. Empty: nothing to disable,
# either because the DT has no radio or because the radio sits in a carrier
# slot (00326 M.2) that is empty unless a product fits a module, so the DT
# nodes for it are left as they are. "UNSUPPORTED": the SOM's DT has a radio
# but no such include exists yet; linux-imx warns and the radio stays enabled
# in the DT.
CARGT_NO_WIRELESS_DTSI ??= ""
