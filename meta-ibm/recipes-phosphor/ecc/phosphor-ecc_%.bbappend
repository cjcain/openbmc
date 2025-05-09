EXTRA_OEMESON:append:p10bmc = " -Decc-phosphor-logging=enabled"

FILESEXTRAPATHS:prepend:p10bmc := "${THISDIR}/files:"
SRC_URI:append:p10bmc = " file://maxlog.conf"


do_install:append:p10bmc() {
	install -d ${D}/${sysconfdir}/ecc/
	install -m 0644 ${UNPACKDIR}/maxlog.conf ${D}/${sysconfdir}/ecc/
}
