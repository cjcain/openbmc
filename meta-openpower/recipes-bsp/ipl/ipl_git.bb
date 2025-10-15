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
SRCREV:rainiest = "a01ba4625498c7cac91348994f7f63a70796708f"

SRC_URI:p10bmc = "git://git@github.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:p10bmc = "5d79cdf7c3c39da495d409e64ccff421247ea15f"

SRC_URI:huygens = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:huygens = "a01ba4625498c7cac91348994f7f63a70796708f"

SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV:pstbmc = "a01ba4625498c7cac91348994f7f63a70796708f"

DEPENDS = " \
        libekb pdbg autoconf-archive guard pdata \
        ${@bb.utils.contains('MACHINE', 'rainiest', 'hostfw', '', d)} \
        "

RDEPENDS:${PN} = "phal-devtree"

EXTRA_OECONF = " \
               CHIP=${@bb.utils.contains('MACHINE', 'rainiest', 'pst', 'p10', d)} \
               --enable-libphal \
               "
