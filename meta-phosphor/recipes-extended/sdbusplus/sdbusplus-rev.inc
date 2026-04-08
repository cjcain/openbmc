HOMEPAGE = "http://github.com/openbmc/sdbusplus"
PR = "r1"
PV ?= "1.0+git${SRCPV}"

SRC_URI += "git://github.com/ibm-openbmc/sdbusplus;nobranch=1;protocol=https"
SRCREV = "afcc7c5eb6e804fba5d7dd67072107274c4847b9"
