SUMMARY = "Hostboot PEL python parsers"
DESCRIPTION = "Used by peltool to parse Hostboot UserData sections and SRC details"
PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=34400b68072d710fecd0a2940a0d1658"

RDEPENDS:${PN} = "bash"

S = "${WORKDIR}/git"
SRC_URI:p10bmc = "git://git@github.ibm.com/open-power/hostboot;branch="main-p11";protocol=ssh"
SRCREV = "eb139428e0a25c781a23761cc45d4894e14fd24f"

inherit setuptools3
