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
