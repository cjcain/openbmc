SUMMARY     = "Redundant BMC Data Synchronization"
DESCRIPTION = "Application to synchronize BMC application data with another BMC"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

inherit meson \
        obmc-phosphor-dbus-service \
        pkgconfig \
        systemd

S = "${WORKDIR}/git"

SRC_URI = "git://git@github.com/ibm-openbmc/phosphor-data-sync;branch="main";protocol=ssh"
SRCREV = "4f025e5b9cb1d3a83f193a27ba96f4a8614411f6"
DEPENDS = "sdbusplus \
    phosphor-dbus-interfaces \
    phosphor-logging"

DBUS_SERVICE:${PN} = "xyz.openbmc_project.DataSync.BMCData.service"

pkg_postinst:${PN}() {

    mkdir -p $D$systemd_system_unitdir/obmc-bmc-active.target.wants
    mkdir -p $D$systemd_system_unitdir/obmc-bmc-passive.target.wants

    LINK="$D$systemd_system_unitdir/obmc-bmc-active.target.wants/xyz.openbmc_project.DataSync.BMCData.service"
    TARGET="../xyz.openbmc_project.DataSync.BMCData.service"
    ln -s $TARGET $LINK

    LINK="$D$systemd_system_unitdir/obmc-bmc-passive.target.wants/xyz.openbmc_project.DataSync.BMCData.service"
    ln -s $TARGET $LINK
}
