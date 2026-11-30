# Cargt i.MX 91 00363 OSM-L SOM: settings shared by every machine with this SOM.
require conf/machine/include/imx91-cargt.inc

# IW612 (Wi-Fi 6 + BLE) on the SOM. A SOM built without it sets CARGT_WIRELESS = "none".
CARGT_WIRELESS ?= "iw612"
CARGT_NO_WIRELESS_DTSI = "imx91-cargt-00363-no-wireless.dtsi"
