SUMMARY     = "PowerPC FSI Debugger"
DESCRIPTION = "pdbg allows JTAG-like debugging of the host POWER processors"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/COPYING;md5=3b83ef96387f14655fc854ddc3c6bd57"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:rainiest = "d8065626c847eed8e5c789d6b7c1edb67a67ae98"

SRC_URI:p10bmc = "git://git@github.com/open-power/pdbg;nobranch=1;protocol=https"
SRCREV:p10bmc = "7fa3fed58aed0edd8906be31d49995fe05ea6d05"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:huygens = "d8065626c847eed8e5c789d6b7c1edb67a67ae98"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "d8065626c847eed8e5c789d6b7c1edb67a67ae98"

DEPENDS += "dtc-native"

S = "${WORKDIR}/git"

inherit autotools

BBCLASSEXTEND = "native"
