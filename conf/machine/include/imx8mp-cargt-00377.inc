# Cargt i.MX 8M Plus 00377 OSM-L SOM: settings shared by every machine with this SOM.
require conf/machine/include/imx8mp-cargt.inc

# IW612 (Wi-Fi 6 + BLE) on the SOM.
CARGT_WIRELESS ?= "iw612"
# No no-wireless DT include for this SOM yet (see cargt-wireless.inc).
CARGT_NO_WIRELESS_DTSI = "UNSUPPORTED"
