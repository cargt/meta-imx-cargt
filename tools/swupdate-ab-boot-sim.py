#!/usr/bin/env python3
"""Check the A/B trial-boot script that update.sh writes into the U-Boot
environment, by running it in U-Boot's sandbox build.

    make sandbox_defconfig && make NO_SDL=1     # any recent U-Boot tree
    tools/swupdate-ab-boot-sim.py <path to sandbox u-boot>

The script text is taken from recipes-support/swupdate/cargt-image-swu/update.sh;
only "saveenv" is replaced, by an export to a host file, so the environment
survives from one simulated boot to the next. A booted kernel is simulated by
"poweroff"; a slot without a kernel returns from the board's boot command.
"""
import os, re, subprocess, sys, tempfile
HERE=os.path.dirname(os.path.abspath(__file__))
UB=sys.argv[1]
src=open(os.path.join(HERE, "..", "recipes-support/swupdate/cargt-image-swu/update.sh")).read()
lines={}
for m in re.finditer(r"^\t+(cargt_ab_bootcmd|cargt_ab_fallback|bootcmd)=(.*)$", src, re.M):
    lines[m.group(1)]=m.group(2)
assert set(lines)=={"cargt_ab_bootcmd","cargt_ab_fallback","bootcmd"}, lines.keys()
ENVF=os.path.join(tempfile.mkdtemp(), "env.txt")
def sim(v): return v.replace("saveenv","run sim_saveenv")
def write_env(env):
    with open(ENVF,"w") as f:
        for k,v in env.items(): f.write(f"{k}={v}\n")
def read_env():
    env={}
    for l in open(ENVF).read().split("\n"):
        l=l.strip("\x00")
        if "=" in l: k,v=l.split("=",1); env[k]=v
    return env
def boot(behavior):
    # behavior: dict slot -> "ok" (kernel starts: never returns) | "noload" (returns)
    cmds=["load hostfs - 0x1000000 %s"%ENVF, "env import -t 0x1000000 ${filesize}",
          "setenv sim_saveenv 'env export -t 0x2000000; save hostfs - 0x2000000 %s ${filesize}'"%ENVF]
    for s,b in behavior.items():
        cmds.append("setenv sim_slot%s %s"%(s,b))
    cmds.append("run bootcmd")
    cmds.append("echo SIM-END-RETURNED")
    r=subprocess.run([UB,"-c","; ".join(cmds)],capture_output=True,text=True,timeout=30)
    out=[l for l in r.stdout.splitlines() if "A/B" in l or "SIM" in l or "BOOT" in l or "rror" in l or "Unknown" in l or "Syntax" in l]
    return out
def orig():
    # The board's boot command: "kernel started" ends U-Boot (poweroff); a
    # missing kernel returns.
    return 'echo BOOT slot ${mmcpart}; if test ${mmcpart} = 1; then if test "${sim_slot1}" = ok; then poweroff; fi; fi; if test ${mmcpart} = 2; then if test "${sim_slot2}" = ok; then poweroff; fi; fi; echo BOOT failed to load'
def base(trial=True, bootcount=0):
    e={"bootlimit":"3","bootcount":str(bootcount),"upgrade_available":"1" if trial else "0",
       "cargt_ab_good":"1","cargt_ab_status":"trial-2","mmcpart":"2",
       "cargt_ab_bootcmd_orig":orig(),
       "cargt_ab_bootcmd":sim(lines["cargt_ab_bootcmd"]),"cargt_ab_fallback":sim(lines["cargt_ab_fallback"]),
       "bootcmd":lines["bootcmd"]}
    return e
def show(tag):
    e=read_env(); print("   env:", {k:e.get(k) for k in ("mmcpart","upgrade_available","bootcount","cargt_ab_status")})
fails=0
def check(cond,msg):
    global fails
    print("   PASS" if cond else "   FAIL", msg); fails+= (not cond)

print("1) new slot 2 boots (kernel starts) but never commits: count 1..3, then fall back on boot 4")
write_env(base())
for i in range(1,6):
    out=boot({"1":"ok","2":"ok"}); print("  boot",i,out); show(i)
e=read_env(); check(e["mmcpart"]=="1" and e["upgrade_available"]=="0" and e["cargt_ab_status"]=="rolled-back-from-2","fell back to slot 1 after 3 trial boots")
print("2) new slot 2 has no kernel: fall back at once, reset")
write_env(base())
out=boot({"1":"ok","2":"noload"}); print("  boot1",out); show(1)
e=read_env(); check(e["mmcpart"]=="1" and e["upgrade_available"]=="0","immediate fallback when slot 2 does not load")
print("3) committed (upgrade_available=0): no env write, no count")
write_env(base(trial=False)); before=open(ENVF).read()
out=boot({"1":"ok","2":"ok"}); print("  boot",out)
check(open(ENVF).read()==before,"env untouched on a normal boot")
print("4) bootcount unset during trial")
e=base(); del e["bootcount"]; write_env(e)
out=boot({"1":"ok","2":"ok"}); print("  boot",out); show(1)
check(read_env().get("bootcount")=="1","unset bootcount starts at 1")
sys.exit(1 if fails else 0)
