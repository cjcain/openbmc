FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

EXTRA_OENPM:witherspoon-tacoma = "-- --mode ibm"
EXTRA_OENPM:p10bmc = "-- --mode ibm"

inherit obmc-phosphor-systemd

SRC_URI:append:p10bmc = " \
        file://changeLogo.sh \
        file://change-logo.service \
        file://inspur-login-logo.svg \
        file://inspur-logo-header.svg \
        file://blankLogo.svg \
        "

SYSTEMD_SERVICE:${PN}:append:p10bmc = " change-logo.service"

do_install:append:p10bmc() {

    install -m 0755 ${UNPACKDIR}/inspur-login-logo.svg ${D}${datadir}/www/img
    install -m 0755 ${UNPACKDIR}/inspur-logo-header.svg ${D}${datadir}/www/img
    install -m 0755 ${UNPACKDIR}/blankLogo.svg ${D}${datadir}/www/img
    install -d ${D}${bindir}
    install -m 0755 ${UNPACKDIR}/changeLogo.sh ${D}${bindir}
}
