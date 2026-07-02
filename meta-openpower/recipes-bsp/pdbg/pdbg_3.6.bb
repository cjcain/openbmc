SUMMARY     = "PowerPC FSI Debugger"
DESCRIPTION = "pdbg allows JTAG-like debugging of the host POWER processors"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/COPYING;md5=3b83ef96387f14655fc854ddc3c6bd57"

SRC_URI = "git://git@github.com/ibm-openbmc/pdbg;nobranch=1;protocol=https"
SRCREV = "391f6f5e6d76c2f8361578d296b81b78471ee9dc"

DEPENDS += "dtc-native dtc"

S = "${WORKDIR}/git"

inherit autotools

BBCLASSEXTEND = "native"
