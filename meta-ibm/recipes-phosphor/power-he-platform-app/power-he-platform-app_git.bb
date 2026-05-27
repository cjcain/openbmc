SUMMARY = "IBM Power high-end platform application"
DESCRIPTION = " Application specific to IBM HE system"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

SRC_URI = "git://git@github.ibm.com/openbmc/ibm-power-highend-platform-apps.git;branch=main;protocol=ssh"
SRCREV = "019dc4a42eea9b340679183fb3344cb0b986240a"

PR = "r1"
PV = "1.0+git${SRCPV}"

S = "${WORKDIR}/git"

inherit meson pkgconfig
inherit systemd

DEPENDS = " \
    sdbusplus \
    phosphor-logging \
    phosphor-dbus-interfaces \
    nlohmann-json \
    cli11 \
    libgpiod \
    "

SYSTEMD_SERVICE:${PN} += " ibm-power-highend-platform-apps.service"
