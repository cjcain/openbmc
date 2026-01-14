FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"
SRC_URI:append:ibm-enterprise = " file://virtual_sensor_config.json"
SRC_URI:append:sbp1 = " file://virtual_sensor_config.json"

do_install:append:sbp1() {
    install -m 0644 ${UNPACKDIR}/virtual_sensor_config.json ${D}${datadir}/phosphor-virtual-sensor/
}

do_install:append:ibm-enterprise() {
    install -m 0644 ${UNPACKDIR}/virtual_sensor_config.json ${D}${datadir}/phosphor-virtual-sensor/
}
