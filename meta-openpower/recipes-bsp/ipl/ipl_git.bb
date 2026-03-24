HOMEPAGE =  "https://github.com/open-power/ipl/"

SUMMARY     = "Initial Program Load steps"
DESCRIPTION = "Provides infrastructure to run istep"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57"

inherit features_check
REQUIRED_MACHINE_FEATURES = "phal"

inherit autotools pkgconfig

S = "${WORKDIR}/git"

SRC_URI = "git://git@github.com/open-power/ipl.git;protocol=https;nobranch=1"
SRCREV = "fc042bc0bb839ed79f8d53a936cab717afcfe685"

DEPENDS += "${@bb.utils.contains('MACHINE_FEATURES', 'phal', \
        'libekb pdbg autoconf-archive guard pdata', '', d)}"

RDEPENDS:${PN} = "phal-devtree"

EXTRA_OECONF = " \
    CHIP=p10 \
    --enable-libphal \
"
