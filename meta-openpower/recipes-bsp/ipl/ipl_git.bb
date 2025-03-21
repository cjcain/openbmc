HOMEPAGE =  "https://github.com/open-power/ipl/"

SUMMARY     = "Initial Program Load steps"
DESCRIPTION = "Provides infrastructure to run istep"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57"

inherit autotools pkgconfig

S = "${WORKDIR}/git"

SRC_URI = "git://git@github.ibm.com/open-power/ipl.git;protocol=ssh;nobranch=1"
SRCREV = "0f749f801d076e934e213cc71c4b7219538ec656"

DEPENDS = " \
        libekb pdbg autoconf-archive guard pdata \
        ${@bb.utils.contains('MACHINE', 'rainiest', 'hostfw', '', d)} \
        "

RDEPENDS:${PN} = "phal-devtree"

EXTRA_OECONF = " \
               CHIP=${@bb.utils.contains('MACHINE', 'rainiest', 'pst', 'p10', d)} \
               --enable-libphal \
               "
