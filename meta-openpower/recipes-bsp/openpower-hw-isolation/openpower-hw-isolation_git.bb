SUMMARY     = "Isolate a faulty hardware parts"
DESCRIPTION = "Provide a way to isolate faulty hardware from the system boot"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

inherit features_check
REQUIRED_MACHINE_FEATURES = "phal"

inherit meson \
        obmc-phosphor-dbus-service \
        phosphor-dbus-yaml \
        pkgconfig

S = "${WORKDIR}/git"

SRC_URI = "git://github.com/ibm-openbmc/openpower-hw-isolation;nobranch=1;protocol=https"
SRCREV = "29413566e04134ae0a16f7a25b18ea27c68281a4"

DEPENDS = "sdbusplus \
           phosphor-dbus-interfaces \
           phosphor-logging \
           sdeventplus \
           pdbg \
           pdata \
           guard \
           ipl \
          "

DBUS_SERVICE:${PN} = "org.open_power.HardwareIsolation.service"
SYSTEMD_SERVICE:${PN} = "faultlog_periodic.service"
SYSTEMD_SERVICE:${PN} += "faultlog_periodic.timer"
SYSTEMD_SERVICE:${PN} += "faultlog_hostpoweron.service"
SYSTEMD_SERVICE:${PN} += "faultlog_create_chassis_poweron_time.service"
SYSTEMD_SERVICE:${PN} += "faultlog_service_alerts_monitor.service"
FILES:${PN}:append = " ${systemd_system_unitdir}/* "

#TODO: Add hw isolation back when things get stable
#inherit redundant-bmc
#RBMC_ACTIVE_ONLY_SERVICES:${PN} = "org.open_power.HardwareIsolation.service"
