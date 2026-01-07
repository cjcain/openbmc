EXTRA_OEMESON:append:ibm-enterprise = " -Decc-phosphor-logging=enabled"

FILESEXTRAPATHS:prepend:ibm-enterprise := "${THISDIR}/files:"
SRC_URI:append:ibm-enterprise = " file://maxlog.conf"


do_install:append:ibm-enterprise() {
	install -d ${D}/${sysconfdir}/ecc/
	install -m 0644 ${UNPACKDIR}/maxlog.conf ${D}/${sysconfdir}/ecc/
}
