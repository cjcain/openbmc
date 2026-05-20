FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:ibm-enterprise = " file://spdm-responder-emu"

do_install:append:ibm-enterprise() {
   install -d ${D}${sysconfdir}/default
   install -m 0644 ${UNPACKDIR}/spdm-responder-emu ${D}${sysconfdir}/default/spdm-responder-emu
}
