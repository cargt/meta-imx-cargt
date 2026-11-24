#!/usr/bin/env python3
"""Check the A/B trial-boot script that update.sh writes into the U-Boot
environment, by running it in U-Boot's sandbox build.

    make sandbox_defconfig && make NO_SDL=1     # any recent U-Boot tree
    tools/swupdate-ab-boot-sim.py <path to sandbox u-boot>

The script text is taken from recipes-support/swupdate/cargt-image-swu/update.sh.
Each slot is an ext4 image (mkfs.ext4 -d) bound as a sandbox host device, so
"test -e" really looks for the kernel and devicetree. Only these are replaced:
"saveenv" by an export to a host file (the environment survives from one
simulated boot to the next), "mmc <dev>:<part>" by the host device of the
slot, and the board's boot command by a stand-in: a slot whose kernel starts
ends U-Boot ("poweroff"), a slot without a kernel retries for ever (as a
network boot can), and a slot whose kernel does not start returns.
"""
import os, re, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
UB = sys.argv[1]
src = open(os.path.join(HERE, "..", "recipes-support/swupdate/cargt-image-swu/update.sh")).read()
lines = {}
for m in re.finditer(r"^\t+(cargt_ab_bootcmd|cargt_ab_fallback|bootcmd)=(.*)$", src, re.M):
    lines[m.group(1)] = m.group(2)
assert set(lines) == {"cargt_ab_bootcmd", "cargt_ab_fallback", "bootcmd"}, lines.keys()

TMP = tempfile.mkdtemp()
ENVF = os.path.join(TMP, "env.txt")


def sim(v):
    return (v.replace("saveenv", "run sim_saveenv")
             .replace("mmc dev ${mmcdev}", "echo mmc dev")
             .replace("mmc ${mmcdev}:${mmcpart}", "host ${mmcpart}:0"))


def slot_image(n, kernel):
    root = os.path.join(TMP, f"root{n}-{int(kernel)}")
    os.makedirs(os.path.join(root, "boot"), exist_ok=True)
    open(os.path.join(root, "boot", "test.dtb"), "w").write("dtb")
    if kernel:
        open(os.path.join(root, "boot", "Image"), "w").write("kernel")
    img = root + ".ext4"
    if not os.path.exists(img):
        subprocess.run(["mkfs.ext4", "-q", "-d", root, img, "4M"], check=True, capture_output=True)
    return img


def write_env(env):
    with open(ENVF, "w") as f:
        for k, v in env.items():
            f.write(f"{k}={v}\n")


def read_env():
    env = {}
    for l in open(ENVF).read().split("\n"):
        l = l.strip("\x00")
        if "=" in l:
            k, v = l.split("=", 1); env[k] = v
    return env


# The board's boot command, per slot: ok = kernel starts (U-Boot ends),
# nokern = no kernel, retries for ever (network boot), noboot = kernel there
# but does not start (returns)
ORIG = ('echo BOOT slot ${mmcpart}; '
        'if test ${mmcpart} = 1; then setenv b ${sim_slot1}; else setenv b ${sim_slot2}; fi; '
        'if test "${b}" = ok; then poweroff; fi; '
        'if test "${b}" = nokern; then echo BOOT netboot retrying for ever; while true; do sleep 1; done; fi; '
        'echo BOOT kernel did not start')


def boot(behavior):
    # host devices are numbered in bind order from 0: bind a placeholder
    # first so that slot N is host device N
    cmds = [f"host bind 0 {slot_image(1, True)}",
            f"host bind 1 {slot_image(1, behavior['1'] != 'nokern')}",
            f"host bind 2 {slot_image(2, behavior['2'] != 'nokern')}",
            f"load hostfs - 0x1000000 {ENVF}", "env import -t 0x1000000 ${filesize}",
            f"setenv sim_saveenv 'env export -t 0x2000000; save hostfs - 0x2000000 {ENVF} ${{filesize}}'"]
    for s, b in behavior.items():
        cmds.append(f"setenv sim_slot{s} {b}")
    cmds += ["run bootcmd", "echo SIM-END-RETURNED"]
    try:
        r = subprocess.run([UB, "-c", "; ".join(cmds)], capture_output=True, text=True, timeout=20)
        out = r.stdout
    except subprocess.TimeoutExpired as e:
        out = (e.stdout or b"").decode() + "\nSIM-TIMEOUT"
    return [l for l in out.splitlines() if any(x in l for x in ("A/B", "SIM", "BOOT", "Unknown", "Syntax"))]


def base(trial=True, bootcount=0):
    return {"bootlimit": "3", "bootcount": str(bootcount), "upgrade_available": "1" if trial else "0",
            "cargt_ab_good": "1", "cargt_ab_status": "trial-2", "mmcpart": "2", "mmcdev": "0",
            "image": "boot/Image", "fdtfile": "boot/test.dtb", "sec_boot": "no",
            "cargt_ab_bootcmd_orig": ORIG,
            "cargt_ab_bootcmd": sim(lines["cargt_ab_bootcmd"]),
            "cargt_ab_fallback": sim(lines["cargt_ab_fallback"]),
            "bootcmd": lines["bootcmd"]}


def show():
    e = read_env()
    print("   env:", {k: e.get(k) for k in ("mmcpart", "upgrade_available", "bootcount", "cargt_ab_status")})


fails = 0


def check(cond, msg):
    global fails
    print("   PASS" if cond else "   FAIL", msg)
    fails += not cond


def rolled_back():
    e = read_env()
    return e["mmcpart"] == "1" and e["upgrade_available"] == "0" and e["cargt_ab_status"] == "rolled-back-from-2"


print("1) slot 2's kernel starts but the boot never commits: trial boots 1..3, fall back on boot 4")
write_env(base())
for i in range(1, 6):
    print("  boot", i, boot({"1": "ok", "2": "ok"})); show()
check(rolled_back(), "fell back to slot 1 after 3 trial boots")

print("2) slot 2 has no kernel (the board's boot command would retry a network boot for ever)")
write_env(base())
out = boot({"1": "ok", "2": "nokern"}); print("  boot 1", out); show()
check(rolled_back() and "BOOT slot 2" not in out and not any("SIM-TIMEOUT" in l for l in out),
      "fell back before running the boot command on slot 2")

print("3) slot 2's kernel is there but does not start (the boot command returns)")
write_env(base())
out = boot({"1": "ok", "2": "noboot"}); print("  boot 1", out); show()
check(rolled_back(), "fell back at once and reset")

print("4) committed (upgrade_available=0): no env write, no count")
write_env(base(trial=False)); before = open(ENVF).read()
print("  boot", boot({"1": "ok", "2": "ok"}))
check(open(ENVF).read() == before, "env untouched on a normal boot")

print("5) bootcount unset during a trial")
e = base(); del e["bootcount"]; write_env(e)
print("  boot", boot({"1": "ok", "2": "ok"})); show()
check(read_env().get("bootcount") == "1", "an unset bootcount starts at 1")

sys.exit(1 if fails else 0)
