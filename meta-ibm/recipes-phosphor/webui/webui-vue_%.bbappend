FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

EXTRA_OENPM:witherspoon-tacoma = "-- --mode ibm"
EXTRA_OENPM:ibm-enterprise = "-- --mode ibm"

# TODO(Gunnar): Reenable this for PFuture (PFEBMC-5409)
# inherit obmc-phosphor-systemd
#
# SRC_URI:append:ibm-enterprise = " \
#         file://changeLogo.sh \
#         file://change-logo.service \
#         file://inspur-login-logo.svg \
#         file://inspur-logo-header.svg \
#         file://blankLogo.svg \
#         "
#
# SYSTEMD_SERVICE:${PN}:append:ibm-enterprise = " change-logo.service"
#
# do_install:append:ibm-enterprise() {
#
#     install -m 0755 ${UNPACKDIR}/inspur-login-logo.svg ${D}${datadir}/www/img
#     install -m 0755 ${UNPACKDIR}/inspur-logo-header.svg ${D}${datadir}/www/img
#     install -m 0755 ${UNPACKDIR}/blankLogo.svg ${D}${datadir}/www/img
#     install -d ${D}${bindir}
#     install -m 0755 ${UNPACKDIR}/changeLogo.sh ${D}${bindir}
# }
