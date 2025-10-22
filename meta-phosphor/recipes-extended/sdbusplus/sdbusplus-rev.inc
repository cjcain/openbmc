HOMEPAGE = "http://github.com/openbmc/sdbusplus"
PR = "r1"
PV ?= "1.0+git${SRCPV}"

SRC_URI += "git://github.com/ibm-openbmc/sdbusplus;nobranch=1;protocol=https"
SRCREV = "8bfa4bee7aca7d3f97bca1ce27772af45af3336c"
