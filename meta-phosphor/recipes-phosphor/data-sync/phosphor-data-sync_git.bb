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
SRCREV = "e05a9695fbe3e099f012e5cfb3f5acac3413bcc8"
DEPENDS = "sdbusplus \
    phosphor-dbus-interfaces \
    phosphor-logging"

DBUS_SERVICE:${PN} = "xyz.openbmc_project.Control.SyncBMCData.service"

#disable unit test framework
EXTRA_OEMESON:append = " -Dtests=disabled"

#Install common.json config file into the target machine.
DATA_SYNC_LIST_OPTION = "common"
EXTRA_OEMESON:append = " -Ddata_sync_list=${DATA_SYNC_LIST_OPTION}"

pkg_postinst:${PN}() {

    mkdir -p $D$systemd_system_unitdir/obmc-bmc-active.target.wants
    mkdir -p $D$systemd_system_unitdir/obmc-bmc-passive.target.wants

    LINK="$D$systemd_system_unitdir/obmc-bmc-active.target.wants/xyz.openbmc_project.Control.SyncBMCData.service"
    TARGET="../xyz.openbmc_project.Control.SyncBMCData.service"
    ln -s $TARGET $LINK

    LINK="$D$systemd_system_unitdir/obmc-bmc-passive.target.wants/xyz.openbmc_project.Control.SyncBMCData.service"
    ln -s $TARGET $LINK
}
