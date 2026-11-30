require conf/machine/include/imx-base.inc
require conf/machine/include/arm/armv8-2a/tune-cortexa55.inc
require conf/machine/include/cargt-wireless.inc

MACHINE_FEATURES += "pci gpu"
MACHINE_FEATURES:append:use-nxp-bsp = " optee"

IMX_DEFAULT_BOOTLOADER:use-nxp-bsp = "u-boot-imx"
IMX_DEFAULT_BOOTLOADER:use-mainline-bsp = "u-boot-fslc"

LOADADDR = ""
UBOOT_SUFFIX = "bin"
UBOOT_MAKE_TARGET = ""

SPL_BINARY = "spl/u-boot-spl.bin"

UBOOT_CONFIG ??= "sd"
UBOOT_CONFIG[sd]   = "${UBOOT_CONFIG_BASENAME}_defconfig"
UBOOT_CONFIG_IMAGE_FSTYPES[sd] = "sdcard"

# Set ATF platform name
ATF_PLATFORM = "imx95"

# i.MX 95 boot flow: ROM -> OEI (DDR init, on the M33) -> System Manager
# (M33) -> SPL/ATF/OP-TEE/U-Boot on the A55.
OEI_CORE = "m33"
OEI_SOC  = "mx95"

# Build the System Manager without its debug monitor (M=0). meta-imx defaults
# to M=2, which enters the monitor when a character arrives on the SM debug
# UART (LPUART2) and offers reset, shutdown and fault commands there. NXP's
# sm/doc/monitor.md says the monitor changes SM timing and that M=0 is the
# only valid option for production. M=0 also drops libc stdio (the SM
# Makefile only sets INC_LIBC when M is not 0), so the SM leaves LPUART2
# unconfigured and prints nothing at all; DEBUG_UART_INSTANCE=2 in
# mx95cargt00414.cfg is then unused. On the 00414 the LPUART2 pads are also
# the BOOT_MODE strap nets, so the default build no longer drives them. For
# bring-up, set SYSTEM_MANAGER_MONITOR_MODE = "2" (or "1") in local.conf to
# get the SM banner, log and monitor back on LPUART2.
SYSTEM_MANAGER_MONITOR_MODE ?= "0"

# A55-only boot container (no M7 image). imx-boot's mx95 do_compile still
# copies ${M4_DEFAULT_IMAGE} unconditionally, so point it at a stock
# imx-m7-demos binary; it is not packed into the flash_a55 container.
IMXBOOT_TARGETS = "flash_a55"
M4_DEFAULT_IMAGE_MX95 = "imx95-19x19-evk_m7_TCM_hello_world.bin"

IMX_BOOT_SOC_TARGET = "iMX95"
IMX_BOOT_SEEK = "32"

# We have to disable SERIAL_CONSOLE due to auto-serial-console
SERIAL_CONSOLES = "115200;ttyLP0"

IMX_DEFAULT_BSP = "nxp"
