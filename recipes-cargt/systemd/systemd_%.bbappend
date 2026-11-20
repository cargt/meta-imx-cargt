# Cargt networkd configuration is machine-specific, so it lives in its own
# MACHINE_ARCH package; systemd itself stays identical for every machine.
# On systemd 255 networkd is part of the systemd package and only presets
# enable it, so cargt-network-config's 00- preset decides per machine (on with
# CAN, off without).
RRECOMMENDS:${PN}:append:class-target = " cargt-network-config"
