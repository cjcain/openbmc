SUMMARY     = "Redundant BMC Data Synchronization"
DESCRIPTION = "Application to synchronize BMC application data with another BMC"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

inherit meson \
        pkgconfig

S = "${WORKDIR}/git"

SRC_URI = "git://git@github.com/ibm-openbmc/phosphor-data-sync;branch="main";protocol=ssh"
SRCREV = "a8e59ed83002bb1c754d72be081df800034e57b2"
DEPENDS = "sdbusplus \
    phosphor-dbus-interfaces \
    phosphor-logging"
