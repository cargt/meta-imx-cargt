# Cargt i.MX 93 00359 LGA SOM: settings shared by every machine with this SOM.
require conf/machine/include/imx93-cargt.inc

# Murata Type 2EL (NXP IW612, Wi-Fi 6 + BLE) on the SOM.
CARGT_WIRELESS ?= "iw612"
# No no-wireless DT include for this SOM yet (see cargt-wireless.inc).
CARGT_NO_WIRELESS_DTSI = "UNSUPPORTED"
