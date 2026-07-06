SUMMARY = "Cable Manager"
DESCRIPTION = "Cable detection and validation service for IBM specific systems"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

DEPENDS = " \
    phosphor-logging \
"

SRC_URI = "git://git@github.com/ibm-openbmc/cable-management.git;branch=main;protocol=ssh"
SRCREV = "ea8f5ec89319d51868ad20ce8b5364b406c7dbfa"

S = "${WORKDIR}/git"

inherit meson pkgconfig systemd

SYSTEMD_SERVICE:${PN} = "cable-manager.service"
