DEPENDS:append = " cli11"
DEPENDS:append = " nlohmann-json"
DEPENDS:append = " phosphor-dbus-interfaces"
DEPENDS:append = " libgpiod"

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SYSTEMD_SERVICE:${PN}:remove = " system-vpd.service"
SYSTEMD_SERVICE:${PN}:append = " wait-vpd-parsers.service"
SYSTEMD_SERVICE:${PN}:append = " vpd-manager.service"
SYSTEMD_SERVICE:${PN}:remove = " op-vpd-parser.service"
SYSTEMD_SERVICE:${PN}:append:huygens = " vpd-huygens-override.service"
PACKAGECONFIG:append = " ibm_system"

EXTRA_OEMESON = " -Dibm_system=enabled -Dtests=disabled "
EXTRA_OEMESON:append:rainiest = " -DSYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/8-0050/eeprom'"
EXTRA_OEMESON:append:rbmc-prototype = " -DSYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/1-0051/eeprom'"
EXTRA_OEMESON:append:huygens = " -DSYSTEM_VPD_FILE_PATH='/tmp/sys/bus/i2c/drivers/at24/8-0053/eeprom'"

SRC_URI:append = " file://ecc_impl.patch"
SRC_URI:append = " file://70001000.json"
SRC_URI:append = " file://76002000.json"
SRC_URI:append = " file://79D6-1.vpd"
FILES:${PN}:append = " ${datadir}/vpd/*.json"
FILES:${PN}:append = " ${datadir}/vpd/*.vpd"


do_install:append:p10bmc() {
        # Remove files that are used by openpower-read-vpd
        DEST=${D}${inventory_envdir}
        rm ${DEST}/inventory
        rm ${D}/${nonarch_base_libdir}/udev/rules.d/70-op-vpd.rules
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        rm -f ${D}$systemd_system_unitdir/system-vpd.service
}

do_install:append:rbmc-prototype() {
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        # Remove P10, P11 JSONs
        rm ${D}${datadir}/vpd/[56]*.json
        rm ${D}${datadir}/vpd/backup_restore_[56]*.json
        rm -f ${D}$systemd_system_unitdir/system-vpd.service
}

do_install:append:huygens() {
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        install ${UNPACKDIR}/*.vpd ${D}${datadir}/vpd/
        # Remove P10, P11 JSONs
        rm ${D}${datadir}/vpd/[56]*.json
        rm ${D}${datadir}/vpd/backup_restore_[56]*.json
        rm -f ${D}$systemd_system_unitdir/system-vpd.service
}

pkg_postinst:${PN}() {
    mkdir -p $D$systemd_system_unitdir/obmc-chassis-poweroff@0.target.wants
    LINK="$D$systemd_system_unitdir/obmc-chassis-poweroff@0.target.wants/wait-vpd-parsers.service"
    TARGET="../wait-vpd-parsers.service"
    ln -s $TARGET $LINK
}
pkg_prerm:${PN}() {
    LINK="$D$systemd_system_unitdir/obmc-chassis-poweroff@0.target.wants/wait-vpd-parsers.service"
    rm $LINK
}
