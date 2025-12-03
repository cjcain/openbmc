MBOXD_FLASH_SIZE:ibm-ac-server = "64M"
MBOXD_FLASH_SIZE:ibm-enterprise = "64M"
MBOXD_WINDOW_NUM:ibm-enterprise = "63"

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SYSTEMD_SERVICE:${PN}:append:df-openpower-ubi-fs = " check-pnor-format.service"

SRC_URI:append:df-openpower-ubi-fs = " file://check_pnor_format.sh"
SRC_URI:append:aspeed-g7 = " file://0001-Support-for-AST2700.patch"

do_install:append:df-openpower-ubi-fs() {
	install -d ${D}${bindir}
	install -m 0755 ${UNPACKDIR}/check_pnor_format.sh ${D}${bindir}/check_pnor_format.sh
}
