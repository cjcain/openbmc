SUMMARY = "POZ log python parsers"
DESCRIPTION = "Used by peltool to parse POZ UserData sections and SRC details"
HOMEPAGE = "https://github.ibm.com/open-power/sbe-common"

PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE_PROLOG;md5=d8e5f403c98fd80dcea90b9cc8cd083c" 

S = "${WORKDIR}/git"
SRC_URI += "git://git@github.ibm.com/open-power/sbe-common;branch="main";protocol=ssh"
SRCREV = "a1a87c81d37679051c9d2ab620d9c04e8e1bd0ac"

inherit setuptools3
