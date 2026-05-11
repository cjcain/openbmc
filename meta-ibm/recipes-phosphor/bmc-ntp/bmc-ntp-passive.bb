SUMMARY = "Passive BMC NTP Configuration"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COREBASE}/meta/files/common-licenses/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"

inherit systemd

SRC_URI = "file://bmc-ntp-passive.sh file://bmc-ntp-passive.service"

do_install() {
    install -Dm0755 ${UNPACKDIR}/bmc-ntp-passive.sh ${D}${bindir}/bmc-ntp-passive.sh
    install -Dm0644 ${UNPACKDIR}/bmc-ntp-passive.service ${D}${systemd_system_unitdir}/bmc-ntp-passive.service
    sed -i "s|@PEER_IFACE@|${BMC_NTP_PEER_IFACE}|g" ${D}${bindir}/bmc-ntp-passive.sh
}

SYSTEMD_SERVICE:${PN} = "bmc-ntp-passive.service"
