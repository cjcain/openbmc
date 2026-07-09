FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# u-boot variables are in SPI NOR on AST2700 UFS
SRC_URI:append:rbmc-prototype = " \
    file://fw_env.config \
"
SRC_URI:append:huygens = " \
    file://fw_env.config \
"

do_install:append:rbmc-prototype () {
    install -d ${D}${sysconfdir}
    install -m 0644 ${UNPACKDIR}/fw_env.config ${D}${sysconfdir}/fw_env.config
}
do_install:append:huygens () {
    install -d ${D}${sysconfdir}
    install -m 0644 ${UNPACKDIR}/fw_env.config ${D}${sysconfdir}/fw_env.config
}