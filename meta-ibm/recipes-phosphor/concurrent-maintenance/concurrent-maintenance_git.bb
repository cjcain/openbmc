SUMMARY = "IBM Concurrent Maintenance daemon"
DESCRIPTION = "Concurrent Maintenance framework daemon"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

SRC_URI = "git://github.com/ibm-openbmc/concurrent-maintenance;branch=main;protocol=https"
SRCREV = "8c37cca9cc66b2e78f9978908547fbc8051aed01"

S = "${WORKDIR}/git"

inherit meson pkgconfig systemd redundant-bmc

PACKAGECONFIG ??= ""
PACKAGECONFIG[tests] = "-Dtests=enabled,-Dtests=disabled,gtest"

DEPENDS += " \
    sdbusplus \
    phosphor-logging \
    systemd \
"

SYSTEMD_SERVICE:${PN} = "com.ibm.ConcurrentMaintenance.service"

RBMC_ACTIVE_ONLY_SERVICES:${PN} = "com.ibm.ConcurrentMaintenance.service"

FILES:${PN} += " \
    ${systemd_system_unitdir}/com.ibm.ConcurrentMaintenance.service \
"

