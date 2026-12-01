#!/bin/sh

# swupdate treats a non-zero exit from this postinstall script as a failed
# update. Anything written to stderr is logged by swupdate as an ERROR line
# even when the update succeeds, so keep tools quiet where possible.

LOG=/data/swupdate/log.txt
MNT=/data/swupdate/mnt

# Machine-specific step, installed next to the rootfs tarball by
# sw-description (a no-op unless the machine has its own). It runs in a
# subshell with the new rootfs mounted at $MNT. Remove it on every exit, so
# only the copy installed by this update can ever run.
UPDATE_MACHINE=/data/swupdate/update-machine.sh
trap 'rm -f "$UPDATE_MACHINE"' EXIT
trap 'fail "interrupted"' HUP INT TERM

# Log the failure, unmount the new rootfs if it is mounted, and exit
# non-zero. Inside the machine step's subshell it exits 2, which tells the
# caller the failure is already logged.
fail()
{
	echo "update.sh: $*" >&2
	echo "******Update FAILED: $*********" >> "$LOG"
	umount "$MNT" 2>/dev/null
	exit "${FAIL_STATUS:-1}"
}

get_current_root_device()
{
	read -r CMDLINE < /proc/cmdline
	for i in $CMDLINE; do
		case "$i" in
			root=*) CURRENT_ROOT="${i#root=}";;
		esac
	done

	[ -n "$CURRENT_ROOT" ] || fail "no root= in /proc/cmdline"

	# Every Cargt i.MX U-Boot env passes root=/dev/mmcblk<dev>p<part>. A
	# root=PARTUUID= or PARTLABEL= is resolved to its device node (as
	# cargt-ab-boot's booted_part does), so it works too, but only when
	# U-Boot works it out for each slot from mmcpart (e.g. part uuid mmc
	# ${mmcdev}:${mmcpart} uuid, then root=PARTUUID=${uuid}), and the
	# partition is 1 or 2 of the boot disk. A fixed PARTUUID/PARTLABEL in
	# the env boots the new kernel on the old rootfs, so the trial never
	# commits. UUID= and LABEL= can't work: mkfs.ext4 below gives the slot
	# a new filesystem UUID and no label.
	case "$CURRENT_ROOT" in
		/dev/*) ;;
		*=*) dev=$(findfs "$CURRENT_ROOT" 2>/dev/null) ||
			fail "can't resolve root=${CURRENT_ROOT}"
		     CURRENT_ROOT=$dev ;;
	esac

	# The A/B swap below needs a device node ending in partition 1 or 2
	case "$CURRENT_ROOT" in
		/dev/*[!0-9][12]) ;;
		*) fail "unsupported root=$CURRENT_ROOT" ;;
	esac

	echo "get_current_root_device=${CURRENT_ROOT}" >> "$LOG"
}

get_update_part()
{
	CURRENT_PART="${CURRENT_ROOT#"${CURRENT_ROOT%?}"}"
	if [ "$CURRENT_PART" = "1" ]; then
		UPDATE_PART="2"
	else
		UPDATE_PART="1"
	fi

	echo "get_current_part=${CURRENT_PART}" >> "$LOG"
	echo "get_update_part=${UPDATE_PART}" >> "$LOG"
}

get_update_device()
{
	UPDATE_ROOT="${CURRENT_ROOT%?}${UPDATE_PART}"
	echo "get_update_device=${UPDATE_ROOT}" >> "$LOG"
}

# Every mount of the update device, as seen by any process on the system:
# one "<pid> <mount point>" line per mount, from one process per mount
# namespace and root directory. A mount made in, or copied into, another
# mount namespace (a service or program started with unshare, a container)
# is not removed by an umount here. /proc/<pid>/mountinfo lists the mounts of
# the process's namespace that it can reach from its root, with the major:minor
# in field 3 and the mount point (relative to that root, octal escaped) in
# field 5.
update_device_mounts()
{
	seen=" "
	for mi in $(grep -l " $UPDATE_DEVNO " /proc/[0-9]*/mountinfo 2>/dev/null); do
		pid=${mi#/proc/}
		pid=${pid%/mountinfo}
		key="$(readlink "/proc/$pid/ns/mnt" 2>/dev/null)@$(readlink "/proc/$pid/root" 2>/dev/null)"
		case "$seen" in *" $key "*) continue ;; esac
		seen="$seen$key "
		awk -v d="$UPDATE_DEVNO" -v p="$pid" '$3 == d { print p, $5 }' "$mi" 2>/dev/null
	done
}

# Name what is holding the update device: its mounts in any mount namespace
# and the processes that have it open
update_device_holders()
{
	holders=$(
		update_device_mounts | while read -r pid mnt; do
			echo "mounted at $(printf '%b' "$mnt") in the mount namespace of pid $pid ($(cat "/proc/$pid/comm" 2>/dev/null))"
		done
		for fd in /proc/[0-9]*/fd/*; do
			[ "$fd" -ef "$UPDATE_ROOT" ] 2>/dev/null || continue
			pid=${fd#/proc/}
			pid=${pid%%/*}
			echo "open by pid $pid ($(cat "/proc/$pid/comm" 2>/dev/null))"
		done
	)
	echo "${holders:-no mount or open file found}" | sed -e ':a' -e 'N' -e '$!ba' -e 's/\n/; /g'
}

# Unmount the update device everywhere before it is formatted. udev's
# automount (udev-extraconf) mounts the inactive slot at /run/media/<name>;
# a process started in its own mount namespace after that keeps a copy of
# the mount that an umount here does not reach (unless the namespace is a
# propagation slave, as systemd's are), and mkfs.ext4 then fails with the
# device "apparently in use by the system". Unmount it in each such
# namespace with nsenter, from the holding process's root. A few passes,
# as mounts can be stacked and an unmount can propagate to other namespaces.
release_update_device()
{
	UPDATE_DEVNO=$(cat "/sys/class/block/${UPDATE_ROOT##*/}/dev" 2>/dev/null) ||
		fail "$UPDATE_ROOT is not a block device"
	own_ns=$(readlink /proc/self/ns/mnt)

	for pass in 1 2 3; do
		mounts=$(update_device_mounts)
		[ -n "$mounts" ] || return 0
		echo "$mounts" | while read -r pid mnt; do
			# An earlier umount may have propagated here already
			# (systemd services' namespaces are slaves of this one)
			awk -v d="$UPDATE_DEVNO" '$3 == d { f = 1 } END { exit !f }' \
				"/proc/$pid/mountinfo" 2>/dev/null || continue
			mnt=$(printf '%b' "$mnt")
			if [ "$(readlink "/proc/$pid/ns/mnt" 2>/dev/null)" = "$own_ns" ] &&
			   [ "$(readlink "/proc/$pid/root" 2>/dev/null)" = "/" ]; then
				echo "umount $mnt" >> "$LOG"
				umount "$mnt" 2>> "$LOG"
			else
				echo "umount $mnt in the mount namespace of pid $pid ($(cat "/proc/$pid/comm" 2>/dev/null))" >> "$LOG"
				nsenter -m -r -t "$pid" umount "$mnt" 2>> "$LOG"
			fi
		done
	done

	[ -z "$(update_device_mounts)" ] ||
		fail "can't unmount $UPDATE_ROOT: $(update_device_holders)"
}

format_update_device()
{
	release_update_device
	mkfs.ext4 -q -F "$UPDATE_ROOT" 2>> "$LOG" ||
		fail "mkfs.ext4 $UPDATE_ROOT failed; $(update_device_holders)"
	mkdir -p "$MNT"
	mount "$UPDATE_ROOT" "$MNT" || fail "mount $UPDATE_ROOT failed"

	echo "format_update_device=${UPDATE_ROOT}" >> "$LOG"
}

# An update installed while the running slot is still on trial would
# overwrite the slot it falls back to. Refuse until cargt-ab-commit has marked
# this boot good (or the trial has rolled back).
check_no_pending_trial()
{
	if [ "$(fw_printenv -n upgrade_available 2>/dev/null)" = "1" ]; then
		fail "the last update is still on trial (upgrade_available=1); retry once it is committed"
	fi
}

# The U-Boot side of the A/B trial boot, written into the U-Boot environment
# so that boards keep their U-Boot (SWUpdate never updates the bootloader).
# It uses the variable names of U-Boot's own CONFIG_BOOTCOUNT_ENV:
#
#   upgrade_available=1  the slot in mmcpart is on trial
#   bootcount            trial boots so far, counted by U-Boot before booting
#   bootlimit            failed trial boots allowed before falling back
#
# bootcmd counts a trial boot and falls back to the slot in cargt_ab_good
# once bootcount passes bootlimit, or at once if the slot has no kernel
# (${image}) or devicetree (${fdtfile}): the board's boot command would then
# try a network boot, which can retry for ever. Then it runs the board's own
# boot command (kept in cargt_ab_bootcmd_orig); if that returns on a slot on
# trial, the kernel did not start, and it falls back too. The Linux
# side (cargt-ab-boot) sets upgrade_available=0 once the trial boot is good,
# and reboots a trial boot that never gets there. Outside a trial U-Boot
# never writes the environment. setexpr and itest work in hex; that does not
# matter for counts this small.
switch_boot_part()
{
	BOOTENV=/data/swupdate/bootenv.txt

	# bsp_bootcmd's loadbootscript loads ${script}; with script unset, U-Boot
	# loads ${bootfile} instead, which a network boot (dhcp/tftp <file>)
	# leaves set, and a saveenv keeps. The board then sources that file (for
	# example a devicetree), fails and stops at the U-Boot prompt on every
	# boot, whichever slot. Name the script U-Boot's defaults use; Cargt
	# images have none, so the boot goes on to the kernel.
	SCRIPT_LINE=
	[ -n "$(fw_printenv -n script 2>/dev/null)" ] || SCRIPT_LINE="script=boot.scr"

	if [ "$TRIAL" = "1" ]; then
		# The board's own boot command, saved the first time and kept
		# after that. bootcmd already running cargt_ab_bootcmd without a
		# saved original means the environment was edited by hand; don't
		# guess. If a board's U-Boot is later reflashed (uuu) but its env
		# is not wiped, the saved command keeps running instead of the new
		# U-Boot's default bootcmd: wipe the env when reflashing U-Boot,
		# or reset bootcmd and delete cargt_ab_bootcmd_orig by hand.
		ORIG_BOOTCMD=$(fw_printenv -n cargt_ab_bootcmd_orig 2>/dev/null)
		if [ -z "$ORIG_BOOTCMD" ]; then
			ORIG_BOOTCMD=$(fw_printenv -n bootcmd 2>/dev/null)
			case "$ORIG_BOOTCMD" in
				"") fail "no bootcmd in the U-Boot environment" ;;
				*cargt_ab_*) fail "bootcmd runs cargt_ab_bootcmd but cargt_ab_bootcmd_orig is missing" ;;
			esac
		fi

		{
			[ -z "$SCRIPT_LINE" ] || echo "$SCRIPT_LINE"
			echo "cargt_ab_bootcmd_orig=$ORIG_BOOTCMD"
			cat <<-'EOF'
			cargt_ab_bootcmd=if test "${upgrade_available}" = 1; then if test -z "${bootcount}"; then setenv bootcount 0; fi; setexpr bootcount ${bootcount} + 1; if itest ${bootcount} -gt ${bootlimit}; then echo "A/B: slot ${mmcpart} failed ${bootlimit} trial boots"; run cargt_ab_fallback; else echo "A/B: trial boot ${bootcount} of ${bootlimit}, slot ${mmcpart}"; saveenv; if test "${sec_boot}" != yes; then mmc dev ${mmcdev}; if test -e mmc ${mmcdev}:${mmcpart} ${image} && test -e mmc ${mmcdev}:${mmcpart} ${fdtfile}; then echo "A/B: slot ${mmcpart} has its kernel and devicetree"; else echo "A/B: slot ${mmcpart} has no kernel or devicetree"; run cargt_ab_fallback; fi; fi; fi; fi; run cargt_ab_bootcmd_orig; if test "${upgrade_available}" = 1; then echo "A/B: slot ${mmcpart} did not boot"; run cargt_ab_fallback; reset; fi
			cargt_ab_fallback=echo "A/B: falling back to slot ${cargt_ab_good}"; setenv cargt_ab_status rolled-back-from-${mmcpart}; setenv mmcpart ${cargt_ab_good}; setenv upgrade_available 0; setenv bootcount 0; saveenv
			bootcmd=run cargt_ab_bootcmd
			EOF
			echo "bootlimit=${CARGT_AB_BOOTLIMIT:-3}"
			echo "bootcount=0"
			echo "upgrade_available=1"
			echo "cargt_ab_good=$CURRENT_PART"
			echo "cargt_ab_status=trial-$UPDATE_PART"
			echo "mmcpart=$UPDATE_PART"
		} > "$BOOTENV" || fail "writing $BOOTENV failed"
	else
		{
			[ -z "$SCRIPT_LINE" ] || echo "$SCRIPT_LINE"
			echo "upgrade_available=0"
			echo "bootcount=0"
			echo "cargt_ab_status=switched-$UPDATE_PART"
			echo "mmcpart=$UPDATE_PART"
		} > "$BOOTENV" || fail "writing $BOOTENV failed"
	fi

	# libubootenv reads "name=value" lines, split at the first "=" (a line
	# without one is skipped, unlike U-Boot's own "name value" format).
	# One environment write for all of it: libubootenv writes the whole
	# environment block at once, so a power cut leaves either the old
	# environment or the new one (or, on a single-copy environment, a bad
	# CRC, which U-Boot replaces with its defaults).
	cat "$BOOTENV" >> "$LOG"
	fw_setenv -s "$BOOTENV" || fail "fw_setenv -s $BOOTENV failed"
	rm -f "$BOOTENV"

	# Read the switch back: a write that did not take must fail the update
	[ "$(fw_printenv -n mmcpart 2>/dev/null)" = "$UPDATE_PART" ] ||
		fail "mmcpart is not $UPDATE_PART after fw_setenv"
	if [ "$TRIAL" = "1" ]; then
		[ "$(fw_printenv -n upgrade_available 2>/dev/null)" = "1" ] &&
			[ "$(fw_printenv -n bootcmd 2>/dev/null)" = "run cargt_ab_bootcmd" ] ||
			fail "trial boot not set up after fw_setenv"
	fi
}

echo "******Update started*********" >> "$LOG"

check_no_pending_trial

# get the current root device
get_current_root_device

# get the device to be updated
get_update_part
get_update_device

# format the device to be updated
format_update_device

echo "tar --zstd -xf /data/swupdate/update.tar.zst -C $MNT" >> "$LOG"
tar --zstd -xf /data/swupdate/update.tar.zst -C "$MNT" || fail "extracting rootfs to $UPDATE_ROOT failed"
# pv /data/swupdate/update.tar.zst | tar --zstd -xf -C /data/swupdate/mnt

if [ -f "$UPDATE_MACHINE" ]; then
	echo "running $UPDATE_MACHINE" >> "$LOG"
	# shellcheck source=/dev/null
	( FAIL_STATUS=2; . "$UPDATE_MACHINE" )
	case $? in
		0) ;;
		2) exit 1 ;;	# fail() in the step logged it and unmounted $MNT
		*) fail "$UPDATE_MACHINE failed" ;;
	esac
fi

# A new rootfs that has the boot-commit service (cargt-ab-boot) gets a trial
# boot with automatic rollback. One without it (an older image) is switched to
# outright, as before: nothing in it would ever mark the trial good.
if [ -x "$MNT/usr/libexec/cargt-ab-boot" ]; then
	TRIAL=1
else
	TRIAL=0
	echo "new rootfs has no cargt-ab-boot: switching without a trial boot" >> "$LOG"
fi

# flush the new rootfs to disk before switching the boot partition to it
umount "$MNT" || fail "umount $UPDATE_ROOT failed"

switch_boot_part

echo "******Update complete*********" >> "$LOG"
