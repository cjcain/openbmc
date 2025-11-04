SUMMARY     = "PowerPC FSI Debugger"
DESCRIPTION = "pdbg allows JTAG-like debugging of the host POWER processors"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/COPYING;md5=3b83ef96387f14655fc854ddc3c6bd57"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:rainiest = "a678997f52aa7e09728291d844df9e6e86c90f9e"

SRC_URI:p10bmc = "git://git@github.com/open-power/pdbg;nobranch=1;protocol=https"
SRCREV:p10bmc = "817c6e8c0cc76669770036d2f9051d07786d768e"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:huygens = "a678997f52aa7e09728291d844df9e6e86c90f9e"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/pdbg;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "a678997f52aa7e09728291d844df9e6e86c90f9e"

DEPENDS += "dtc-native"

S = "${WORKDIR}/git"

inherit autotools

BBCLASSEXTEND = "native"
