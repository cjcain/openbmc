HOMEPAGE = "http://github.com/openbmc/sdbusplus"
PR = "r1"
PV ?= "1.0+git${SRCPV}"

SRC_URI += "git://github.com/ibm-openbmc/sdbusplus;nobranch=1;protocol=https"
SRCREV = "60657698e19162dfa7879f26816c2ffacb2ba8d7"
