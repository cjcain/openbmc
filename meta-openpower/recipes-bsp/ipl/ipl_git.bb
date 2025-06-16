HOMEPAGE =  "https://github.com/open-power/ipl/"

SUMMARY     = "Initial Program Load steps"
DESCRIPTION = "Provides infrastructure to run istep"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57"

inherit autotools pkgconfig

S = "${WORKDIR}/git"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:rainiest = "b43b3aa650ea9f06b95b12ee10b41a731f59f338"

SRC_URI:p10bmc = "git://git@github.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:p10bmc = "a5e211105454a03404b6c4217b4577bcea98ed89"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:huygens = "b43b3aa650ea9f06b95b12ee10b41a731f59f338"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:pstbmc = "b43b3aa650ea9f06b95b12ee10b41a731f59f338"

DEPENDS = " \
        libekb pdbg autoconf-archive guard pdata \
        ${@bb.utils.contains('MACHINE', 'rainiest', 'hostfw', '', d)} \
        "

RDEPENDS:${PN} = "phal-devtree"

EXTRA_OECONF = " \
               CHIP=${@bb.utils.contains('MACHINE', 'rainiest', 'pst', 'p10', d)} \
               --enable-libphal \
               "
