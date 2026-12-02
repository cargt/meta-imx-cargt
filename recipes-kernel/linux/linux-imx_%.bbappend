FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"


SRC_URI += "file://0001-Add-device-tree-support-for-00363-and-00365.patch \
            file://0002-Add-support-for-Globaltech-GTG-panels.patch \
            file://0003-Add-support-for-Epson-RX8111-RTC.patch \
            file://0004-Add-device-tree-files-for-00324-00326.patch \
            file://0005-Move-ili9881c-panel-initialization-from-the-prepare-.patch \
            file://0006-Add-device-tree-files-for-00377.patch \
            file://0007-Add-support-for-00359-00406.patch \
            file://0008-Make-device-tree-changes-to-allow-00324-to-boot-with.patch \
            file://0009-Remove-restriction-for-1.8V-only-SD-Card-support-tha.patch \
            file://0010-Correct-the-MDIO-address-of-ethphy2-due-to-changes-o.patch \
            file://0011-Attach-LPUART5-to-the-Bluetooth-driver-for-00363.patch \
            file://0012-Improve-panel-initialization-error-handling-and-rese.patch \
            file://0013-Add-support-for-the-GLT028240320IS1-display-on-the-C.patch \
            file://0019-Add-RTS-CTS-support-for-Bluetooth-UART-on-00363.patch \
            file://0020-Add-FlexCAN-support-and-update-UART-RTS-CTS-configur.patch \
            file://0021-Add-device-tree-support-for-i.MX8MP-00377-OSM-L-SOM-.patch \
            file://0022-Reorganize-device-tree-source-file-for-the-Cargt-i.M.patch \
            file://0023-Add-device-tree-support-for-OS08A20-camera-and-enabl.patch \
            file://0024-Add-HDMI-support-for-Cargt-i.MX8MP-00377-OSM-L-SOM-o.patch \
            file://0025-Limit-the-maximum-frequency-for-the-SD-Card-to-104-M.patch \
            file://0026-Limit-SD-Card-to-3.3V-only-on-00365-for-compatibilit.patch \
            file://0027-arm64-dts-imx91-Add-CARGT-00363-OSM-L-SOM-and-00365-.patch \
            file://0028-arm64-dts-imx91-Update-shared-DMA-pool-configuration.patch \
            file://0029-arm64-dts-imx93-cargt-00363-osm-som-Configure-Blueto.patch \
            file://0030-Add-support-for-second-RS-232-UART-lpuart7-in-device.patch \
            file://0031-Fix-MIPI-DSI-panel-init-ordering-host-clock-timing-a.patch \
            file://0032-Add-00363-00428-board.patch \
            file://0033-arm64-dts-imx8mp-cargt-00377-osm-som-boost-uart1-clo.patch \
            file://0034-arm64-dts-imx93-cargt-00363-osm-som-hog-PMIC_IRQ_B-t.patch \
            file://0035-arm64-dts-imx93-cargt-00324-mux-WDOG_ANY-for-the-wdo.patch \
            file://0036-arm64-dts-imx9-13-cargt-00363-osm-som-mux-WDOG_ANY-f.patch \
            file://0037-Input-ili210x-stop-the-polling-ISR-on-shutdown.patch \
            file://0038-Input-ili210x-bound-each-run-of-the-polling-ISR.patch \
            file://0039-arm64-dts-imx91-cargt-00363-00365-tuned-RGMII-pads-e.patch \
            "

SRC_URI += "file://cargt_common_kernel_config_mods.cfg \
            file://cargt_router_kernel_config_mods.cfg \
            file://cargt_00324_kernel_config_mods.cfg \
            file://cargt_00326_kernel_config_mods.cfg \
            file://cargt_00359_kernel_config_mods.cfg \
            file://cargt_00363_kernel_config_mods.cfg \
            file://cargt_00365_kernel_config_mods.cfg \
            file://cargt_00377_kernel_config_mods.cfg \
            file://cargt_00406_kernel_config_mods.cfg \
            file://cargt_00428_kernel_config_mods.cfg \
            file://cargt_t1l_kernel_config_mods.cfg \
            file://cargt_st7789t3_kernel_config_mods.cfg \
            file://cargt_no_wireless_kernel_config_mods.cfg \
            file://imx93-cargt-00363-no-wireless.dtsi \
            file://imx91-cargt-00363-no-wireless.dtsi \
            "

DELTA_KERNEL_DEFCONFIG += "cargt_common_kernel_config_mods.cfg \
            ${@bb.utils.contains('MACHINE_FEATURES', 'cargt-router', 'cargt_router_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', 'cargt_no_wireless_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00324', 'cargt_00324_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00326', 'cargt_00326_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00359', 'cargt_00359_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00363', 'cargt_00363_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00365', 'cargt_00365_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00377', 'cargt_00377_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00406', 'cargt_00406_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00428', 'cargt_00428_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 't1l', 'cargt_t1l_kernel_config_mods.cfg','', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 'ST7789T3', 'cargt_st7789t3_kernel_config_mods.cfg','', d)} \
            "

# CARGT_WIRELESS = "none" on a SOM whose DT describes its radio: copy the SOM's
# no-wireless DT include (CARGT_NO_WIRELESS_DTSI, conf/machine/include/cargt-wireless.inc)
# into the kernel tree after the patches and include it from every .dts this
# machine builds, so the DTBs keep their file names (U-Boot fdtfile, SWU
# contents and update.sh are unaffected) but leave the radio powered down and
# unprobed. It runs at the start of do_configure, after every do_patch
# (including a product layer's do_patch:append that installs its own .dts).
# The include has a guard, and the grep keeps a re-run from adding the line
# twice.
CARGT_NO_WIRELESS_DTS_INCLUDE = "${@d.getVar('CARGT_NO_WIRELESS_DTSI') if bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', True, False, d) and d.getVar('CARGT_NO_WIRELESS_DTSI') not in ('', 'UNSUPPORTED', None) else ''}"

do_configure:prepend() {
    if [ -n "${CARGT_NO_WIRELESS_DTS_INCLUDE}" ]; then
        [ -f "${WORKDIR}/${CARGT_NO_WIRELESS_DTS_INCLUDE}" ] || \
            bbfatal "CARGT_NO_WIRELESS_DTSI: ${CARGT_NO_WIRELESS_DTS_INCLUDE} not found"
        install -m 0644 "${WORKDIR}/${CARGT_NO_WIRELESS_DTS_INCLUDE}" ${S}/arch/arm64/boot/dts/freescale/
        for dtb in ${KERNEL_DEVICETREE}; do
            # Overlays (.dtbo) apply on top of a base DTB that already
            # includes it.
            case "$dtb" in *.dtb) ;; *) continue ;; esac
            dts="${S}/arch/arm64/boot/dts/${dtb%.dtb}.dts"
            [ -f "$dts" ] || bbfatal "cargt-no-wireless: $dts not found"
            grep -qF "#include \"${CARGT_NO_WIRELESS_DTS_INCLUDE}\"" "$dts" || \
                printf '\n#include "%s"\n' "${CARGT_NO_WIRELESS_DTS_INCLUDE}" >> "$dts"
        done
    fi
}

python () {
    if bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', True, False, d) and \
            d.getVar('CARGT_NO_WIRELESS_DTSI') == 'UNSUPPORTED':
        bb.warn('%s: CARGT_WIRELESS = "none", but this SOM has no no-wireless DT include yet, '
                'so its radio stays enabled in the DT (CARGT_NO_WIRELESS_DTSI, see '
                'conf/machine/include/cargt-wireless.inc)' % d.getVar('MACHINE'))
}
