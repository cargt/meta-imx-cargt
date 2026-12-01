FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}/files:"
FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

# linux-imx sets LOCALVERSION ("-2.0.0") but not KERNEL_LOCALVERSION, which
# kernel.bbclass saves for make-mod-scripts. Without this, make-mod-scripts
# regenerates kernel.release without the suffix and every external module
# gets a vermagic the kernel rejects.
KERNEL_LOCALVERSION = "${LOCALVERSION}"

# Keep kernel.release to <version>${LOCALVERSION} (e.g. 6.18.37-2.1.0), with no
# "-g<hash>-dirty". meta-freescale's fsl-kernel-localversion defaults
# SCMVERSION to "y", which turns on CONFIG_LOCALVERSION_AUTO, and the kernel's
# setlocalversion then appends the HEAD hash of the patched work tree. That
# hash is not part of any task signature: it depends on the dates git gives the
# patch commits, and the do_patch:append edits always make it "-dirty". With
# the shared sstate and hash-equivalence server one build could then package
# the kernel as one version while make-mod-scripts regenerated kernel.release
# as another, and out-of-tree modules depended on a kernel-<version> package
# that didn't exist.
# The kernel's Kconfig defaults LOCALVERSION_AUTO to y, so
# cargt_common_kernel_config_mods.cfg turns it off too. LINUX_VERSION_EXTENSION
# would otherwise become ${LOCALVERSION} with SCMVERSION off and give
# "-2.1.0-2.1.0", since KERNEL_LOCALVERSION above already adds it.
SCMVERSION = "n"
LINUX_VERSION_EXTENSION = ""

# Standalone device tree source files, extracted out of the numbered patches
# below so they get real git history/diffs instead of being buried in patch
# hunks. Installed into the kernel source tree after all patches have applied
# (do_patch:append, below) -- see recipes-kernel/linux/linux-imx/files/dts/.
SRC_URI += " \
            file://dts/freescale/imx93-cargt-00363-no-wireless.dtsi \
            file://dts/freescale/imx91-cargt-00363-no-wireless.dtsi \
            file://dts/freescale/imx93-cargt-00359-00406.dts \
            file://dts/freescale/imx93-cargt-00359.dts \
            file://dts/freescale/imx93-cargt-00324-00326.dts \
            file://dts/freescale/imx93-cargt-00324-00326-00375.dts \
            file://dts/freescale/imx93-cargt-00324-00326-glt0701024600is2.dts \
            file://dts/freescale/imx93-cargt-00324-00326-glt0701024600is2.dtsi \
            file://dts/freescale/imx93-cargt-00324-00326-glt1011280800is1.dts \
            file://dts/freescale/imx93-cargt-00324-00326-glt1011280800is1.dtsi \
            file://dts/freescale/imx93-cargt-00324-00326-glt028240320is1.dts \
            file://dts/freescale/imx93-cargt-00324-00326-glt028240320is1.dtsi \
            file://dts/freescale/imx93-cargt-00324.dtsi \
            file://dts/freescale/imx91-cargt-00363-00365.dts \
            file://dts/freescale/imx91-cargt-00363-00365-glt028240320is1.dts \
            file://dts/freescale/imx91-cargt-00363-00365-glt028240320is1.dtsi \
            file://dts/freescale/imx91-cargt-00363-00428.dts \
            file://dts/freescale/imx91-cargt-00363-00428-glt028240320is1.dts \
            file://dts/freescale/imx91-cargt-00363-00428-glt028240320is1.dtsi \
            file://dts/freescale/imx91-cargt-00363-osm-som.dts \
            file://dts/freescale/imx93-cargt-00363-00365.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt0557201280is1.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt0557201280is1.dtsi \
            file://dts/freescale/imx93-cargt-00363-00365-glt1011280800is1.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt1011280800is1.dtsi \
            file://dts/freescale/imx93-cargt-00363-00365-vl53l9cx.dts \
            file://dts/freescale/imx93-cargt-00363-osm-som.dts \
            file://dts/freescale/imx93-cargt-00363-00428.dts \
            file://dts/freescale/imx93-cargt-00363-00428-glt028240320is1.dts \
            file://dts/freescale/imx93-cargt-00363-00428-glt028240320is1.dtsi \
            file://dts/freescale/imx93-cargt-00363-00428-glt0557201280is1.dts \
            file://dts/freescale/imx93-cargt-00363-00428-glt0557201280is1.dtsi \
            file://dts/freescale/imx93-cargt-00363-rpmsg.dtsi \
            file://dts/freescale/imx93-cargt-00363-00365-rpmsg.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt0557201280is1-rpmsg.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt1011280800is1-rpmsg.dts \
            file://dts/freescale/imx93-cargt-00363-npu.dtsi \
            file://dts/freescale/imx93-cargt-00363-00365-npu.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt0557201280is1-npu.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt1011280800is1-npu.dts \
            file://dts/freescale/imx93-cargt-00363-00428-rpmsg.dts \
            file://dts/freescale/imx93-cargt-00363-00428-glt0557201280is1-rpmsg.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365.dtsi \
            file://dts/freescale/imx8mp-cargt-00377-00365-glt0557201280is1.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365-glt0557201280is1.dtsi \
            file://dts/freescale/imx8mp-cargt-00377-00365-glt1011280800is1.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365-glt1011280800is1.dtsi \
            file://dts/freescale/imx8mp-cargt-00377-00365-glt1011280800is1-hdmi.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365-hdmi.dts \
            file://dts/freescale/imx8mp-cargt-00377-00365-hdmi.dtsi \
            file://dts/freescale/imx8mp-cargt-00377-00365-os08a20.dtsi \
            file://dts/freescale/imx8mp-cargt-00377-osm-som.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt028240320is1.dts \
            file://dts/freescale/imx93-cargt-00363-00365-glt028240320is1.dtsi \
            file://dts/freescale/imx95-cargt-00414-osm-som.dts \
            file://dts/freescale/imx95-cargt-00414-00365.dts \
            file://dts/freescale/imx95-cargt-00414-00365-cam-pwr.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-common.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi-a.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi-b.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi1.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi1.dts \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi2.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi2.dts \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi-dual.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-os08a20-csi-dual.dts \
            file://dts/freescale/imx95-cargt-00414-00365-headless.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-headless.dts \
            file://dts/freescale/imx95-cargt-00414-00365-headless-os08a20-csi1.dts \
            file://dts/freescale/imx95-cargt-00414-00365-headless-os08a20-csi2.dts \
            file://dts/freescale/imx95-cargt-00414-00365-headless-os08a20-csi-dual.dts \
            file://dts/freescale/imx95-cargt-00414-00365-vl53l9cx-common.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-vl53l9cx-csi-a.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-vl53l9cx-csi-b.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-vl53l9cx-csi1.dts \
            file://dts/freescale/imx95-cargt-00414-00365-vl53l9cx-csi2.dts \
            file://dts/freescale/imx95-cargt-00414-00365-headless-vl53l9cx-csi2.dts \
            file://dts/freescale/imx95-cargt-00414-00365-glt0557201280is1.dts \
            file://dts/freescale/imx95-cargt-00414-00365-glt0557201280is1.dtsi \
            file://dts/freescale/imx95-cargt-00414-00365-glt1011280800is1.dts \
            file://dts/freescale/imx95-cargt-00414-00365-glt1011280800is1.dtsi \
            file://dts/freescale/imx95-cargt-00414-00428.dts \
            "

do_patch:append() {
    if [ -d "${UNPACKDIR}/dts/freescale" ]; then
        cp -a ${UNPACKDIR}/dts/freescale/. ${S}/arch/arm64/boot/dts/freescale/
    fi

    # Boards added after the 0001 dtb-y patch register themselves here with a
    # standalone appended line rather than growing that patch.
    for dtb in imx91-cargt-00363-00428.dtb imx91-cargt-00363-00428-glt028240320is1.dtb \
               imx93-cargt-00363-00365-rpmsg.dtb imx93-cargt-00363-00365-glt0557201280is1-rpmsg.dtb \
               imx93-cargt-00363-00365-glt1011280800is1-rpmsg.dtb \
               imx93-cargt-00363-00365-npu.dtb imx93-cargt-00363-00365-glt0557201280is1-npu.dtb \
               imx93-cargt-00363-00365-glt1011280800is1-npu.dtb \
               imx93-cargt-00363-00428-rpmsg.dtb imx93-cargt-00363-00428-glt0557201280is1-rpmsg.dtb \
               imx93-cargt-00363-00365-vl53l9cx.dtb \
               imx95-cargt-00414-osm-som.dtb imx95-cargt-00414-00365.dtb \
               imx95-cargt-00414-00365-glt0557201280is1.dtb \
               imx95-cargt-00414-00365-glt1011280800is1.dtb \
               imx95-cargt-00414-00365-os08a20-csi1.dtb \
               imx95-cargt-00414-00365-os08a20-csi2.dtb \
               imx95-cargt-00414-00365-os08a20-csi-dual.dtb \
               imx95-cargt-00414-00365-headless.dtb \
               imx95-cargt-00414-00365-headless-os08a20-csi1.dtb \
               imx95-cargt-00414-00365-headless-os08a20-csi2.dtb \
               imx95-cargt-00414-00365-headless-os08a20-csi-dual.dtb \
               imx95-cargt-00414-00365-vl53l9cx-csi1.dtb \
               imx95-cargt-00414-00365-vl53l9cx-csi2.dtb \
               imx95-cargt-00414-00365-headless-vl53l9cx-csi2.dtb \
               imx95-cargt-00414-00428.dtb; do
        grep -qxF "dtb-\$(CONFIG_ARCH_MXC) += $dtb" ${S}/arch/arm64/boot/dts/freescale/Makefile || \
            echo "dtb-\$(CONFIG_ARCH_MXC) += $dtb" >> ${S}/arch/arm64/boot/dts/freescale/Makefile
    done
}

# CARGT_WIRELESS = "none" on a SOM whose DT describes its radio: every .dts
# this machine builds includes the SOM's no-wireless DT include, so the DTBs
# keep their file names (U-Boot fdtfile, SWU contents and update.sh are
# unaffected) but leave the radio powered down and unprobed. This runs at the
# start of do_configure, after every do_patch (including a product layer's
# do_patch:append that installs its own .dts), and appends the include only
# once per file, so a re-run of do_configure doesn't add it twice.
do_configure:prepend() {
    if [ -n "${CARGT_NO_WIRELESS_DTS_INCLUDE}" ]; then
        [ -f "${S}/arch/arm64/boot/dts/freescale/${CARGT_NO_WIRELESS_DTS_INCLUDE}" ] || \
            bbfatal "CARGT_NO_WIRELESS_DTSI: ${CARGT_NO_WIRELESS_DTS_INCLUDE} not found"
        for dtb in ${KERNEL_DEVICETREE}; do
            # Overlays (.dtbo) apply on top of a base DTB that already
            # includes it.
            case "$dtb" in *.dtb) ;; *) continue ;; esac
            dts="${S}/arch/arm64/boot/dts/${dtb%.dtb}.dts"
            [ -f "$dts" ] || bbfatal "cargt-no-wireless: $dts not found"
            grep -qxF '#include "${CARGT_NO_WIRELESS_DTS_INCLUDE}"' "$dts" || \
                printf '\n#include "%s"\n' "${CARGT_NO_WIRELESS_DTS_INCLUDE}" >> "$dts"
        done
    fi
}

# The DT include from CARGT_NO_WIRELESS_DTSI (conf/machine/include/cargt-wireless.inc),
# when the machine has cargt-no-wireless and its SOM has one.
CARGT_NO_WIRELESS_DTS_INCLUDE = "${@d.getVar('CARGT_NO_WIRELESS_DTSI') if bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', True, False, d) and d.getVar('CARGT_NO_WIRELESS_DTSI') not in ('', 'UNSUPPORTED', None) else ''}"

python () {
    if bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', True, False, d) and \
            d.getVar('CARGT_NO_WIRELESS_DTSI') == 'UNSUPPORTED':
        bb.warn('%s: CARGT_WIRELESS = "none", but this SOM has no no-wireless DT include yet, '
                'so its radio stays enabled in the DT (CARGT_NO_WIRELESS_DTSI, see '
                'conf/machine/include/cargt-wireless.inc)' % d.getVar('MACHINE'))
}

SRC_URI += "file://0001-arm64-dts-freescale-register-Cargt-board-dtb-y-entri.patch \
            file://0002-Add-support-for-Globaltech-GTG-panels.patch \
            file://0003-Move-ili9881c-panel-initialization-from-the-prepare-.patch \
            file://0004-Improve-panel-initialization-error-handling-and-rese.patch \
            file://0005-drm-tiny-Add-Sitronix-ST7789T3-panel-driver.patch \
            file://0006-serial-imx-fall-back-to-PIO-RX-if-DMA-prep-fails.patch \
            file://0007-dma-imx-sdma-restore-runtime-PM-wake-before-per-op-c.patch \
            file://0008-serial-imx-revert-TXTL_DEFAULT-to-2-test.patch \
            file://0009-drm-bridge-sec-dsim-config-esc-byte-clock-before-pa.patch \
            file://0010-clk-imx93-drop-CLK_SET_RATE_PARENT-from-media_disp_p.patch \
            file://0011-drm-imx-dw_mipi_dsi-imx-round-pixel-clock-through-th.patch \
            file://0012-drm-bridge-imx95-mipi-dsi-round-htotal-to-whole-lane.patch \
            file://0013-firmware-arm_scmi-imx-add-MISC-control-ext-get-set.patch \
            file://0014-i2c-busses-add-Cargt-i.MX-95-SOM-EEPROM-adapter-thro.patch \
            file://0015-i2c-cargt-sm-eeprom-also-forward-the-RX8111-RTC.patch \
            file://0016-Input-ili210x-stop-the-polling-ISR-on-shutdown.patch \
            file://0017-Input-ili210x-bound-each-run-of-the-polling-ISR.patch \
            file://0018-remoteproc-imx_rproc-enable-the-other-clocks-of-the-.patch \
            file://0019-media-dwc-mipi-csi2-use-16-bit-IPI-color-mode-for-8-.patch \
            "

# Re-audited 2026-07-16 while diagnosing "bluetooth doesn't come up on its own":
# (pre-Phase-9-renumbering) 0011/0019/0029 were previously (mis)filed under "other
# boards/machines", but all three actually targeted imx93-cargt-00363-osm-som.dts --
# this board's own SOM file, not another board. All three were later extracted to
# standalone dts files (Group A) and no longer exist as numbered patches.
#
# Re-audited again (2026-07-16): 0002 adds the "globaltech,glt0557201280is1" ili9881c panel
# variant that this board's own imx93-cargt-00363-00365-glt0557201280is1.dtsi actually uses.
# 0003/0004 (renumbered from 0005/0012 in Phase 9) are generic ili9881c.c
# prepare/unprepare/enable refinements layered on top of 0002's additions, not board-specific.
#
# An old "Add-support-for-Epson-RX8111-RTC.patch" (formerly numbered 0003, before Phase 9
# renumbering reused that number) was NOT re-enabled, deleted as obsolete --
# drivers/rtc/rtc-rx8111.c plus its Kconfig/Makefile entries are already upstream in the
# wrynose kernel tree (confirmed via kernel-source inspection and a live boot: "rtc-rx8111
# 0-0032: registered as rtc0" using only the rtc_i2c DT node in this board's standalone
# imx93-cargt-00363-00365.dts + this board's cargt_00363_kernel_config_mods.cfg
# CONFIG_RTC_DRV_RX8111=y, no patch needed).
#
# 2026-07-17: user has hardware to bring up the remaining boards too (00324-00326,
# 00359-00406, imx91 variant of 00363-00365, imx8mp-00377), so the rest of the original
# 0001-0030 scarthgap patch series is now active as well, restored to the exact original
# numeric order those patches were written/tested against. Correction: DTBs do NOT all
# compile together regardless of MACHINE -- each machine's .conf sets its own
# KERNEL_DEVICETREE list, which scopes exactly which .dtb files a given MACHINE-scoped
# do_compile actually attempts. Applying all patches here is still safe because do_patch
# applies to the whole linux-imx source tree (not per-machine), and each board's dts/dtsi
# content is only pulled in via that board's own #include chain -- but a real
# MACHINE=<other-board> build is required to actually validate a board's DTBs, not just a
# 00363-00365 build with the patch present. All four other boards (00324-00326,
# 00359-00406, imx91-cargt-00363-00365, imx8mp-cargt-00377-00365) have now been verified
# this way via real per-machine `bitbake linux-imx -c compile -f` runs with
# MACHINE set directly in local.conf (exporting MACHINE in the shell does NOT work --
# local.conf's `MACHINE ??= ...` wins since BB_ENV_PASSTHROUGH_ADDITIONS is not configured
# for this build).
#
# Fixes required along the way (upstream kernel restructuring between scarthgap/lf-6.6.y
# and wrynose/lf-6.18.y, not bugs in our patches):
#  - imx91: mu1/mu2 mailbox nodes were removed from imx91.dtsi entirely -- dropped the
#    &mu1/&mu2 status="okay" overrides from the standalone imx91-cargt-00363-osm-som.dts.
#  - imx8mp: gpu_3d/gpu_2d/ml_vipsi renames, the imx8mp-nxp-display.dtsi overlay split, and
#    the cameradev/isi_1 consolidation -- these no longer live here since the old
#    0006/0020-0024 patches (pre-Phase-9 numbering) were extracted to standalone files;
#    see item 17 in docs/wrynose-bringup-status.md for the preserved substance.

# 2026-09-02: the old 0035/0036/0037 (Phase 9 renumbered the surviving two to 0010/0011;
# 0037 has since been extracted to the standalone imx93-cargt-00363-00365-glt0557201280is1.dtsi
# file -- see the header comment there for its half of this fix) fix the long-standing DSI shearing bug on
# imx93-cargt-00363-00365 (5.5in GLT0557201280IS1-CTP panel) that had been
# paused since 2026-07-17. Two other real hypotheses were tested on hardware
# and disproven along the way (not committed): the new unconditional
# DRM_BUS_FLAG_PIXDATA_SAMPLE_NEGEDGE in dw-mipi-dsi.c's
# dw_mipi_dsi_bridge_atomic_check() (new vs. scarthgap, but opting out of it
# made no visible difference), and reversing the ili9881c panel driver's
# .prepare()/.enable() MIPI-init split (made things strictly worse -- DCS
# command FIFO write timeouts, display went fully black -- confirming
# .prepare() genuinely is the right place for MIPI comms on this platform,
# despite a stale/misleading code comment claiming otherwise).
# All three (now 0010, 0011, and the standalone dtsi's own fix) are required together,
# confirmed on real hardware:
#  - 0010 stops media_disp_pix's clk_set_rate() (called by lcdifv3_set_mode()
#    on every atomic_enable) from silently reprogramming video_pll itself.
#  - 0011 makes dw_mipi_dsi_mode_fixup() report the CRTC's adjusted mode
#    clock as what the LCDIF pixel clock can actually achieve, not the
#    DPHY's independent (and different) PLL-derived value -- without this,
#    the CRTC timing generator and the real pixel clock drift out of phase
#    across a line, which is what actually produced the shearing artifact.
#  - the old 0037 restores this board's &lcdif assigned-clocks (silently orphaned by
#    wrynose's DTSI restructuring -- assigned-clock-rates with no
#    assigned-clocks does nothing), pinning video_pll to a specific rate at
#    boot. Confirmed via a real hardware test that leaving video_pll at
#    whatever wrynose's stock DT settles on (rather than this specific,
#    scarthgap-matching rate) still shears even with 0010/0011 applied --
#    all three fixes are genuinely required, not just the first two.

# 2026-09-03: the old 0038 (extracted to standalone files, no longer a numbered patch)
# fixes HaLow (00375/MM6108) SDIO enumeration on
# imx93-cargt-00324-00326. Root-caused on real hardware: the base board
# file's usdhc3_pwrseq/reg_usdhc3_vmmc nodes are wired for the *other*
# (NXP/Cypress) M.2 module's WL_REG_ON/BT_REG_ON convention, but pca9555
# pin 13 is actually the MM6108's own RESET_N -- any pwrseq re-toggling
# RESET_N on every probe/retry cycle prevents SDIO enumeration entirely.
# Just overriding vmmc-supply away from reg_usdhc3_vmmc (the old approach)
# was not enough: both base nodes auto-probe on their compatible string
# regardless of whether this overlay references them, so regulator-usdhc3
# was still left claiming pin 13 (permanently deasserted/low, since nothing
# ever called regulator_enable() on an unreferenced node) -- holding
# RESET_N asserted the whole time. Fix deletes both nodes entirely (which
# also required /delete-property/ mmc-pwrseq -- the SOM-level dtsi's
# &usdhc3 override references usdhc3_pwrseq by phandle, so dtc fails to
# link unless that property is dropped too) and adds vqmmc-supply
# (required by the morse_sdio driver's mm6108_sdio@0 node) plus
# non-removable (safe again now that pwrseq-driven card detect is gone).
# Paired with the morse-firmware/driver version-alignment fix in
# meta-morsemicro (firmware bumped to the 1.16 release line to match
# morsemicro-driver's existing SRCREV 1.16.4 -- the two had drifted out of
# sync, causing a MORSE_CMD_SEMVER_MAJOR mismatch hard-fail). Both fixes
# together confirmed on real hardware: full wlan0 HaLow AP scan success.

# DELTA_KERNEL_DEFCONFIG is deprecated/unsupported as of wrynose meta-imx-bsp;
# per-machine selection is now done by conditionally adding each .cfg to
# SRC_URI directly. kernel-yocto auto-merges any .cfg fragment found there.
SRC_URI += "file://cargt_common_kernel_config_mods.cfg"

# Generic USB Display (GUD) driver, as a module on every machine; only
# cargt-image-dev installs it (kernel-module-gud).
SRC_URI += "file://cargt_usb_display_kernel_config_mods.cfg"

# cargt_netfilter applies to every machine: NetworkManager is in every image.
SRC_URI += "file://cargt_netfilter_kernel_config_mods.cfg \
            ${@bb.utils.contains('MACHINE_FEATURES', 'cargt-router', 'file://cargt_router_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', 'file://cargt_no_wireless_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00324', 'file://cargt_00324_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00326', 'file://cargt_00326_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00359', 'file://cargt_00359_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00363', 'file://cargt_00363_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00365', 'file://cargt_00365_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00377', 'file://cargt_00377_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00406', 'file://cargt_00406_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00414', 'file://cargt_00414_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', '00428', 'file://cargt_00428_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 't1l', 'file://cargt_t1l_kernel_config_mods.cfg', '', d)} \
            ${@bb.utils.contains('MACHINE_FEATURES', 'ST7789T3', 'file://cargt_st7789t3_kernel_config_mods.cfg', '', d)} \
            "
# OP-TEE trusted keys only where there is no CAAM (see the fragment's comment).
SRC_URI:append:mx9-nxp-bsp = " file://cargt_imx9_trusted_keys_kernel_config_mods.cfg"
# trusted.ko autoloads from the trusted-keys TA's tee: alias, but encrypted-keys.ko
# has no alias; load it at boot so encrypted keys (and dm-crypt tables that use
# them) work without a manual modprobe.
KERNEL_MODULE_AUTOLOAD:append:mx9-nxp-bsp = " encrypted-keys"

# cargt-imx-rt distro: NXP Real-time Edge PREEMPT_RT kernel. real-time-edge-linux
# linux_6.18.20 is lf-6.18.20 plus PREEMPT_RT/TSN/DSA, and every Cargt patch above
# applies to it unchanged. The REAL_TIME_EDGE_LINUX_* pin comes from
# meta-real-time-edge's own linux-imx bbappend, so it follows that layer's
# release. Only the source moves; SRC_URI keeps our patches, dts and fragments
# (meta-real-time-edge's SRC_URI:real-time-edge would replace them all).
LINUX_IMX_SRC:cargt-rt = "${REAL_TIME_EDGE_LINUX_SRC};branch=${SRCBRANCH}"
SRCBRANCH:cargt-rt = "${REAL_TIME_EDGE_LINUX_BRANCH}"
SRCREV:cargt-rt = "${REAL_TIME_EDGE_LINUX_SRCREV}"
# imx_v8_defconfig in that tree already selects PREEMPT_RT; the fragment makes
# kernel-yocto's config audit fail loudly if it ever stops doing so.
SRC_URI:append:cargt-rt = " file://cargt_rt_kernel_config_mods.cfg"