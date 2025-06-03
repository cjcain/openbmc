FILESEXTRAPATHS:prepend:aspeed-g7 := "${THISDIR}/${PN}:"

SRC_URI:append:aspeed-g7 = " file://99-ipmi-bt.rules.rules"

BT_DEVICE: = "ipmi-bt-host"

do_install:append:aspeed-g7() {
        install -d ${D}/${nonarch_base_libdir}/udev/rules.d
        install -m 0644 ${UNPACKDIR}/99-ipmi-bt.rules.rules ${D}/${nonarch_base_libdir}/udev/rules.d
}
