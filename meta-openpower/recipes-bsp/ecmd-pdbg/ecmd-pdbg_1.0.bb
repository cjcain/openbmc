SUMMARY     = "eCMD plugin with pdbg backend"
DESCRIPTION = "The glue code necessary for pdbg to be used as an eCMD plugin"
PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=34400b68072d710fecd0a2940a0d1658"

inherit meson
inherit pkgconfig

require recipes-bsp/ecmd/libecmd.inc

SRCREV_FORMAT = "ecmd-pdbg"

SRCREV_ecmd_pdbg:rainiest = "f6ae8ca4a2c2c9d4ee40e974ef1a32f4bfe4923b"
SRCREV_ecmd_pdbg:p10bmc = "08061dfbadf6c96a69bb735ab5519696b19b173e"
SRCREV_ecmd_pdbg:huygens = "f6ae8ca4a2c2c9d4ee40e974ef1a32f4bfe4923b"
SRCREV_ecmd_pdbg:pstbmc = "f6ae8ca4a2c2c9d4ee40e974ef1a32f4bfe4923b"
SRCREV_ecmd = "${ECMD_REV}"

SRC_URI:rainiest = "git://git@github.ibm.com/open-power/ecmd-pdbg.git;nobranch=1;protocol=ssh;name=ecmd_pdbg;protocol=ssh \
           ${ECMD_URI};name=ecmd;destsuffix=git/ecmd \
           "
SRC_URI:p10bmc = "git://git@github.com/open-power/ecmd-pdbg.git;nobranch=1;protocol=https;name=ecmd_pdbg;protocol=https \
           ${ECMD_URI};name=ecmd;destsuffix=git/ecmd \
           "
SRC_URI:huygens = "git://git@github.ibm.com/open-power/ecmd-pdbg.git;nobranch=1;protocol=ssh;name=ecmd_pdbg;protocol=ssh \
           ${ECMD_URI};name=ecmd;destsuffix=git/ecmd \
           "
SRC_URI:pstbmc = "git://git@github.ibm.com/open-power/ecmd-pdbg.git;nobranch=1;protocol=ssh;name=ecmd_pdbg;protocol=ssh \
           ${ECMD_URI};name=ecmd;destsuffix=git/ecmd \
           "

S = "${WORKDIR}/git"

DEPENDS = "pdbg zlib libyaml ipl"

PACKAGECONFIG ??= "${@bb.utils.filter('MACHINE_FEATURES', 'phal', d)}"
PACKAGECONFIG[phal] = "-Djournal=enabled, -Djournal=disabled, systemd"

FILES:${PN} += "${prefix}/help"

EXTRA_OEMESON = " \
        -Dchip=p10 \
        "
