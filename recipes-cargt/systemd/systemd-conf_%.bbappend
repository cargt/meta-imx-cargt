FILESEXTRAPATHS:prepend := "${THISDIR}/systemd-conf:"

SRC_URI += " \
    file://10-cargt-watchdog.conf \
    file://10-cargt-job-timeout.conf \
"

CARGT_SHUTDOWN_TARGETS = "reboot.target poweroff.target halt.target kexec.target soft-reboot.target"

do_install:append() {
	install -D -m0644 ${WORKDIR}/10-cargt-watchdog.conf ${D}${systemd_unitdir}/system.conf.d/10-cargt-watchdog.conf
	for t in ${CARGT_SHUTDOWN_TARGETS}; do
		install -D -m0644 ${WORKDIR}/10-cargt-job-timeout.conf ${D}${systemd_unitdir}/system/$t.d/10-cargt-job-timeout.conf
	done
}

FILES:${PN} += "${systemd_unitdir}/system/"

# cargt-no-wireless machines whose older images had the NXP Wi-Fi driver
# (the stock 00324-00326 had nxpwifi-all-sdio): an "apt upgrade" to a kernel
# without cfg80211 leaves the old kernel-module-moal-<kver> package installed,
# since nothing builds it for the machine any more. Its
# /usr/lib/modules-load.d/moal.conf would then fail systemd-modules-load on
# every boot (moal is missing or has unresolved cfg80211 symbols). Mask it
# with the same file name in /etc. systemd-conf is machine-specific and in
# every image, so the upgrade brings the mask along.
do_install:append() {
	if ${@bb.utils.contains('MACHINE_FEATURES', 'cargt-no-wireless', 'true', 'false', d)}; then
		install -d ${D}${sysconfdir}/modules-load.d
		ln -sf /dev/null ${D}${sysconfdir}/modules-load.d/moal.conf
	fi
}

FILES:${PN} += "${sysconfdir}/modules-load.d"
