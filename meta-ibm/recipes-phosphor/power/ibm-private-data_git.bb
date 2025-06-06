SUMMARY = "IBM private data"
DESCRIPTION = "IBM private data"
PV = "1.0+git${SRCPV}"
PR = "r1"
HOMEPAGE = "https://github.ibm.com/openbmc/ibm-private-data"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"
SRC_URI = "git://git@github.ibm.com/openbmc/ibm-private-data;nobranch=1;protocol=ssh"
SRCREV = "87849abed98d95580f0a8f817ff37e62ea04d29b"

inherit meson
inherit pkgconfig

S = "${WORKDIR}/git"

FILES:${PN} = "${datadir}/phosphor-regulators"
