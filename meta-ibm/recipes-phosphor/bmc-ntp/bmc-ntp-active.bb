SUMMARY = "Active BMC NTP Configuration"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COREBASE}/meta/files/common-licenses/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

inherit systemd redundant-bmc

SRC_URI = "file://bmc-ntp-active.sh \
           file://bmc-ntp-active.service \
           file://bmc-ntp-active-watch.service \
           file://bmc-ntp-active.path"

do_install() {
    install -Dm0755 ${UNPACKDIR}/bmc-ntp-active.sh ${D}${bindir}/bmc-ntp-active.sh
    install -Dm0644 ${UNPACKDIR}/bmc-ntp-active.service ${D}${systemd_system_unitdir}/bmc-ntp-active.service
    install -Dm0644 ${UNPACKDIR}/bmc-ntp-active-watch.service ${D}${systemd_system_unitdir}/bmc-ntp-active-watch.service
    install -Dm0644 ${UNPACKDIR}/bmc-ntp-active.path ${D}${systemd_system_unitdir}/bmc-ntp-active.path
    sed -i "s|@PEER_IFACE@|${BMC_NTP_PEER_IFACE}|g" ${D}${bindir}/bmc-ntp-active.sh
}

SYSTEMD_SERVICE:${PN} = "bmc-ntp-active.service bmc-ntp-active-watch.service bmc-ntp-active.path"

RBMC_ACTIVE_ONLY_SERVICES:${PN} = "bmc-ntp-active.service bmc-ntp-active.path bmc-ntp-active-watch.service"