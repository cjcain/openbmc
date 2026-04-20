SUMMARY = "POZ log python parsers"
DESCRIPTION = "Used by peltool to parse POZ UserData sections and SRC details"
HOMEPAGE = "https://github.ibm.com/open-power/sbe-common"

PR = "r1"
PV = "1.0+git${SRCPV}"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE_PROLOG;md5=d8e5f403c98fd80dcea90b9cc8cd083c" 

S = "${WORKDIR}/git"
SRC_URI += "git://git@github.ibm.com/open-power/sbe-common;nobranch=1;protocol=ssh"
SRCREV = "62b82d16e5f40365b243188d8b5a2f28add25e79"

inherit setuptools3
