# Wi-Fi and Bluetooth packages for the Cargt images, taken only from
# MACHINE_FEATURES (set through CARGT_WIRELESS, see
# conf/machine/include/cargt-wireless.inc). Required by cargt-image-core, -dev
# and -chrome after "inherit core-image".

# packagegroup-base instead of core-image's default packagegroup-base-extended.
# -extended adds packagegroup-base-wifi, -bluetooth, -3g and -nfc on every
# machine with pci or usbhost whenever the distro has the feature, even when
# the machine has no radio. packagegroup-base takes them from COMBINED_FEATURES,
# so only a machine with wifi/bluetooth gets wpa-supplicant, iw,
# wireless-regdb-static and bluez5 this way.
#
# USB Wi-Fi or Bluetooth dongles on a radio-less machine: installing
# packagegroup-base-wifi/-bluetooth is not enough, because cargt-no-wireless
# also builds the kernel without the 802.11 and Bluetooth stacks
# (cargt_no_wireless_kernel_config_mods.cfg), so no dongle driver can bind.
# Such a product also sets MACHINE_FEATURES:remove = "cargt-no-wireless" in
# its machine conf, and adds the dongle's driver and firmware.
CORE_IMAGE_BASE_INSTALL = " \
    packagegroup-core-boot \
    packagegroup-base \
    ${CORE_IMAGE_EXTRA_INSTALL} \
"

# NetworkManager's Wi-Fi and Bluetooth plugins, only on machines with the radio.
# (The "networkmanager" meta-package recommends every plugin, so the images list
# the ones they want instead of installing it.) COMBINED_FEATURES, like
# packagegroup-base: NetworkManager only builds these plugins when the distro
# has the feature too (its PACKAGECONFIG).
CARGT_NM_WIFI = "${@bb.utils.contains('COMBINED_FEATURES', 'wifi', 'networkmanager-wifi', '', d)}"
CARGT_NM_BLUETOOTH = "${@bb.utils.contains('COMBINED_FEATURES', 'bluetooth', 'networkmanager-bluetooth', '', d)}"

# Radio bring-up: the HaLow driver and firmware on morsemicro machines;
# otherwise the NXP moal (nxp-wifi.service) and IW612 Bluetooth
# (nxp-bluetooth.service) units, on machines with an NXP SDIO Wi-Fi chip.
CARGT_NXP_SDIO_WIFI = "${@bb.utils.contains_any('MACHINE_FEATURES', 'nxpiw612-sdio nxpwifi-all-sdio', 'true', 'false', d)}"
CARGT_RADIO_INSTALL = "${@ \
    'morsemicro-driver morsemicro-firmware morse-ctrl' \
    if bb.utils.contains('MACHINE_FEATURES', 'morsemicro', True, False, d) else \
    ' '.join( \
        (['nxp-wifi-systemd'] if d.getVar('CARGT_NXP_SDIO_WIFI') == 'true' and bb.utils.contains('MACHINE_FEATURES', 'wifi', True, False, d) else []) + \
        (['nxp-bluetooth-systemd'] if d.getVar('CARGT_NXP_SDIO_WIFI') == 'true' and bb.utils.contains('MACHINE_FEATURES', 'bluetooth', True, False, d) else []))}"
