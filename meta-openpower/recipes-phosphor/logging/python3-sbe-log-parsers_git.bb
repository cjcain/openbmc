SUMMARY = "SBE log python parsers"
DESCRIPTION = "Used by peltool to parse SBE UserData sections and SRC details"
HOMEPAGE = "https://github.ibm.com/open-power/sbe"

PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE_PROLOG;md5=d8e5f403c98fd80dcea90b9cc8cd083c"

S = "${WORKDIR}/git"
SRC_URI = "git://git@github.com/open-power/sbe;branch="main-p11";protocol=https"
SRCREV = "ff32423c22a03f4cb7dfb495bdc9266544b3c10e"

inherit setuptools3
