HOMEPAGE = "http://github.com/openbmc/sdbusplus"
PR = "r1"
PV ?= "1.0+git${SRCPV}"

SRC_URI += "git://github.com/ibm-openbmc/sdbusplus;nobranch=1;protocol=https"
SRCREV = "f74cda2d0556faa52cb7a76d1391f7b9fb4b2639"
