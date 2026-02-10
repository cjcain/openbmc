SUMMARY     = "PowerPC FSI Debugger"
DESCRIPTION = "pdbg allows JTAG-like debugging of the host POWER processors"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/COPYING;md5=3b83ef96387f14655fc854ddc3c6bd57"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:rainiest = "361d32f51d3eb9ca0a323e8afb2c4bd973f6439d"

SRC_URI:p10bmc = "git://git@github.com/open-power/pdbg;nobranch=1;protocol=https"
SRCREV:p10bmc = "817c6e8c0cc76669770036d2f9051d07786d768e"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:huygens = "361d32f51d3eb9ca0a323e8afb2c4bd973f6439d"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "361d32f51d3eb9ca0a323e8afb2c4bd973f6439d"

DEPENDS += "dtc-native dtc"

S = "${WORKDIR}/git"

inherit autotools

BBCLASSEXTEND = "native"
