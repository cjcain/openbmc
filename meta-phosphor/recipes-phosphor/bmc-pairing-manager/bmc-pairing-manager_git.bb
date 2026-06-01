SUMMARY = "BMC Pairing Manager: Provisioning service"
DESCRIPTION = "This service monitor the provisioning status of a BMC"
HOMEPAGE = "https://github.com/ibm-openbmc/bmc-pairing-manager"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"
DEPENDS = " \
    boost \
    gtest \
    nlohmann-json \
    openssl \
    systemd \
    sdeventplus \
    phosphor-dbus-interfaces \
    phosphor-logging \
    sdbusplus \
"

SRC_URI = "git://github.com/ibm-openbmc/bmc-pairing-manager.git;branch=main;protocol=https"
SRCREV = "3f4d63ea4f8bbf96ab0798cc035849d917fde797"

S = "${WORKDIR}/git"

inherit systemd
inherit pkgconfig meson

EXTRA_OEMESON = " \
    --buildtype=minsize \
    ${@bb.utils.contains('PACKAGECONFIG', 'attestation-config', '-Dattestation_stub=true', '-Dattestation_stub=false', d)} \
    ${@bb.utils.contains('PACKAGECONFIG', 'pingtest-config', '-Dpingtest=true', '-Dpingtest=false', d)} \
"

# Define PACKAGECONFIG without meson options syntax
PACKAGECONFIG[attestation-config] = ""
PACKAGECONFIG[pingtest-config] = ""
SYSTEMD_PACKAGES = "${PN}"

SYSTEMD_SERVICE:${PN} += "xyz.openbmc_project.bmc-pairing-manager.service"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('PACKAGECONFIG', 'attestation-config', 'xyz.openbmc_project.attestation.service', '', d)}"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('PACKAGECONFIG', 'pingtest-config', 'network-monitor.service', '', d)}"