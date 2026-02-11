SUMMARY = "Network DBUS object"
DESCRIPTION = "Network DBUS object"
HOMEPAGE = "http://github.com/openbmc/phosphor-networkd"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=fa818a259cbed7ce8bc2a22d35a464fc"
DEPENDS += "systemd"
DEPENDS += "sdbusplus ${PYTHON_PN}-sdbus++-native"
DEPENDS += "sdeventplus"
DEPENDS += "phosphor-dbus-interfaces"
DEPENDS += "phosphor-logging"
DEPENDS += "libnl"
DEPENDS += "stdplus"
SRCREV = "0b0ca7170a0ceac53be0a1f96b28d011c611f4c2"
RDEPENDS:${PN}:append:df-lldpd = " lldpd"
DEPENDS:append:df-lldpd = " lldpd"
PACKAGECONFIG ??= "default-link-local-autoconf default-ipv6-accept-ra persist-mac"
PACKAGECONFIG[default-link-local-autoconf] = "-Ddefault-link-local-autoconf=true,-Ddefault-link-local-autoconf=false,,"
PACKAGECONFIG[default-ipv6-accept-ra] = "-Ddefault-ipv6-accept-ra=true,-Ddefault-ipv6-accept-ra=false,,"
PACKAGECONFIG[sync-mac] = "-Dsync-mac=true,-Dsync-mac=false,nlohmann-json,"
PACKAGECONFIG[hyp-nw-config] = "-Dhyp-nw-config=true, -Dhyp-nw-config=false,,"
PACKAGECONFIG[persist-mac] = "-Dpersist-mac=true, -persist-mac=false,,"
PACKAGECONFIG += "${@bb.utils.filter('DISTRO_FEATURES', 'lldpd', d)}"
PACKAGECONFIG[lldpd] = "-Dlldp=true, -Dlldp=false,, lldpd"
SYSTEMD_SERVICE:${PN}:append = "${@bb.utils.contains('PACKAGECONFIG', 'lldpd', ' xyz.openbmc_project.LLDP.service', '', d)}"

PV = "1.0+git${SRCPV}"
PR = "r1"

inherit redundant-bmc

SRC_URI = "git://github.com/ibm-openbmc/phosphor-networkd;nobranch=1;protocol=https"

S = "${WORKDIR}/git"
UNPACKDIR = "${WORKDIR}/sources-unpack"
SYSTEMD_PACKAGES = "${PN}"
SYSTEMD_SERVICE:${PN} += "xyz.openbmc_project.Network.service"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('PACKAGECONFIG', 'hyp-nw-config', 'xyz.openbmc_project.Network.Hypervisor.service', '', d)}"
RBMC_ACTIVE_ONLY_SERVICES:${PN} += "${@bb.utils.contains('PACKAGECONFIG', 'hyp-nw-config', 'xyz.openbmc_project.Network.Hypervisor.service', '', d)}"

inherit meson pkgconfig
inherit python3native
inherit systemd

EXTRA_OEMESON:append = " -Dtests=disabled"

FILES:${PN} += "${datadir}/dbus-1/system.d"
FILES:${PN} += "${systemd_unitdir}/network/60-phosphor-networkd-default.network"
FILES:${PN} += "${systemd_unitdir}/network/60-phosphor-networkd-eth1-default.network"
FILES:${PN} += "${systemd_unitdir}/network/60-phosphor-networkd-eth2-default.network"
