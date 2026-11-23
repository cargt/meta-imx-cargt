CARGT_SWU_IMAGE = "cargt-image-webkit"

require recipes-support/swupdate/cargt-image-swu.inc

# No cargt-image-webkit on the i.MX 91 (no display output)
COMPATIBLE_MACHINE:mx91-nxp-bsp = "(-)"
