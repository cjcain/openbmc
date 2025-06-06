SUMMARY     = "PowerPC FSI Debugger"
DESCRIPTION = "pdbg allows JTAG-like debugging of the host POWER processors"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/COPYING;md5=3b83ef96387f14655fc854ddc3c6bd57"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:rainiest = "faeefca2bb575ac207c9b49d8bfbda618a8d41bc"

SRC_URI:p10bmc = "git://git@github.com/open-power/pdbg;nobranch=1;protocol=https"
SRCREV:p10bmc = "f8713b3276c76e60cdbca36bfecaead03fb4a7a4"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:huygens = "faeefca2bb575ac207c9b49d8bfbda618a8d41bc"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "faeefca2bb575ac207c9b49d8bfbda618a8d41bc"

DEPENDS += "dtc-native"

S = "${WORKDIR}/git"

inherit autotools

BBCLASSEXTEND = "native"
