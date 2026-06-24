HOMEPAGE = "http://github.com/openbmc/sdbusplus"
PR = "r1"
PV ?= "1.0+git${SRCPV}"

SRC_URI += "git://github.com/ibm-openbmc/sdbusplus;nobranch=1;protocol=https"
SRCREV = "3fbbfa8483edf13f484ab3a8c8ed55735b3425c0"
