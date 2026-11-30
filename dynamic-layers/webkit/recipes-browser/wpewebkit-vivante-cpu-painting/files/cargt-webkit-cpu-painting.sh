# WPE WebKit: paint on the CPU on Vivante GPUs (see
# /usr/lib/systemd/system.conf.d/50-cargt-webkit-cpu-painting.conf).
export WEBKIT_SKIA_ENABLE_CPU_RENDERING=${WEBKIT_SKIA_ENABLE_CPU_RENDERING:-1}
