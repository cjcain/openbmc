SUMMARY = "Hostboot PEL python parsers"
DESCRIPTION = "Used by peltool to parse Hostboot UserData sections and SRC details"
PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=34400b68072d710fecd0a2940a0d1658"

RDEPENDS:${PN} = "bash"

S = "${WORKDIR}/git"
SRC_URI:ibm-enterprise = "git://git@github.com/open-power/hostboot;branch="main-p11";protocol=https"
SRCREV = "24b90ff7701aaa0874eb4d040c6cf31d3de4f9e4"

inherit setuptools3
