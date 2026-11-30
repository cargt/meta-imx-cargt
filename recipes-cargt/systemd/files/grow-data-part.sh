#!/bin/sh
# Mount the partition labelled "data" on the boot disk at /data, first growing
# it to the end of that disk (and its ext4 filesystem online) when it is the
# last partition. Runs at every boot; the grow does nothing once the partition
# already fills the disk.
#
# The boot disk is the one holding root= (eMMC or SD card, whichever the boot
# switches selected), so a second disk with its own "data" partition, such as
# an SD card with a Cargt image in an eMMC-booted board, is never used. This
# is why /data is not in fstab: LABEL=data matches both.
#
# Assumes the layout from cargt-dev.wks.in (MBR: rootfs A, rootfs B, data).
set -eu

log() { echo "grow-data-part: $*"; }

root=$(sed -n 's/.*\broot=\([^ ]*\).*/\1/p' /proc/cmdline)
case "$root" in
	/dev/*) ;;
	*) root=$(findfs "$root" 2>/dev/null || true) ;;
esac
[ -b "${root:-}" ] || { log "boot device not found (root=$root), nothing to do"; exit 0; }

disk=/dev/$(lsblk -n -o PKNAME "$root" | head -n1)

# Nothing in fstab waits for the data partition, so this can start before
# udev has probed it: wait for udev, then give the label a few seconds.
udevadm settle --timeout=30 || true
tries=10
while :; do
	part=$(lsblk -n -p -r -o NAME,LABEL "$disk" | awk '$2 == "data" { print $1; exit }')
	[ -z "$part" ] || break
	tries=$((tries - 1))
	[ "$tries" -gt 0 ] || { log "no partition labelled data on $disk"; exit 0; }
	sleep 1
done

# Grow the data partition (and only the partition: resize2fs runs after the
# mount). Each step is checked by hand because set -e does not apply to a
# function called from an || list, which is how it is called below.
grow() {
	last=$(lsblk -n -p -r -o NAME,TYPE "$disk" | awk '$2 == "part" { p = $1 } END { print p }') || return 1
	[ "$part" = "$last" ] || { log "$part is not the last partition on $disk, not growing it"; return 0; }

	p=$(basename "$part"); d=$(basename "$disk")
	num=$(cat /sys/class/block/$p/partition) || return 1
	start=$(cat /sys/class/block/$p/start) || return 1
	size=$(cat /sys/class/block/$p/size) || return 1
	total=$(cat /sys/class/block/$d/size) || return 1
	free=$((total - start - size))

	# Less than 16 MiB left: treat as already grown (alignment slack).
	[ "$free" -ge 32768 ] || return 0

	log "growing $part (partition $num) by $((free / 2048)) MiB to the end of $disk"
	echo ",+" | sfdisk --quiet --no-reread --no-tell-kernel -N "$num" "$disk" || return 1
	partx -u -n "$num" "$disk" || return 1
	log "partition grown to $(( $(cat /sys/class/block/$p/size) / 2048 )) MiB"
}

# A failed grow must not stop the mount: without /data mounted, SWUpdate
# stages updates on the rootfs. The subshell also keeps an expansion error
# inside grow() from ending this script.
( grow ) || log "grow failed, mounting /data as it is"

# Mount it on /data. udev may also auto-mount it under /run/media; mounting
# the same filesystem twice is fine, but while udev's mount is in progress the
# device is held exclusively and mount fails with "Can't open blockdev", so
# retry for a few seconds.
mounted=
if mountpoint -q /data; then
	cur=$(findmnt -n -o SOURCE /data)
	if [ "$(readlink -f "$cur")" = "$part" ]; then
		mounted=1
	else
		log "/data is $cur, not $part on the boot disk; remounting"
		umount /data
	fi
fi
if [ -z "$mounted" ]; then
	mkdir -p /data
	tries=10
	until mount -t ext4 "$part" /data; do
		tries=$((tries - 1))
		[ "$tries" -gt 0 ] || { log "could not mount $part on /data"; exit 1; }
		sleep 1
	done
	log "mounted $part on /data"
fi

# Grow the filesystem to fill the partition, online. resize2fs refuses an
# offline grow until e2fsck -f has run, but grows a mounted ext4 with no fsck.
# Running it on every boot also catches up a filesystem that an earlier boot
# left smaller than its partition; when it already fills it, nothing changes.
if out=$(resize2fs "$part" 2>&1); then
	case "$out" in *"is now"*) log "filesystem on $part grown to fill the partition" ;; esac
else
	log "resize2fs $part failed, /data keeps its current size: $(echo "$out" | tail -n1)"
fi
