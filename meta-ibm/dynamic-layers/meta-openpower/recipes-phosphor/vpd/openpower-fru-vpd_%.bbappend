inherit redundant-bmc

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SYSTEMD_SERVICE:${PN}:append = " wait-vpd-parsers.service"
SYSTEMD_SERVICE:${PN}:append = " vpd-manager.service"
SYSTEMD_SERVICE:${PN}:remove = " op-vpd-parser.service"
SYSTEMD_SERVICE:${PN}:append:huygens = " vpd-huygens-override.service"
SYSTEMD_SERVICE:${PN}:append = " active-to-passive.service"
PACKAGECONFIG:append = " ibm_system"

#active only services
RBMC_ACTIVE_ONLY_SERVICES:${PN} = " wait-vpd-parsers.service"

EXTRA_OEMESON = " -Dibm_system=enabled -Dtests=disabled "
EXTRA_OEMESON:append:rainiest = " -Dskip_reboot_on_fitconfig_change=enabled"
EXTRA_OEMESON:append:skiboards= " -Dskip_reboot_on_fitconfig_change=enabled"
EXTRA_OEMESON:append:rainiest = " -DSYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/8-0050/eeprom'"
EXTRA_OEMESON:append:rbmc-prototype = " -DSYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/32-0051/eeprom'"
EXTRA_OEMESON:append:huygens = " -DSYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/8-0053/eeprom'"
EXTRA_OEMESON:append:huygens = " -DREDUNDANT_SYSTEM_VPD_FILE_PATH='/sys/bus/i2c/drivers/at24/9-0053/eeprom'"

SRC_URI:append = " file://ecc_impl.patch"
SRC_URI:append = " file://70001000.json"
SRC_URI:append = " file://76002000.json"
SRC_URI:append = " file://76002001.json"
FILES:${PN}:append = " ${datadir}/vpd/*.json"

SRC_URI:append:mf-redundant-bmc = " file://vpd-manager-rbmc-override.conf"
FILES:${PN}:append:mf-redundant-bmc = " ${systemd_system_unitdir}/vpd-manager.service.d/vpd-manager-rbmc-override.conf"

do_install:append:ibm-enterprise() {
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
        # Remove P10, P11 JSONs
        rm ${D}${datadir}/vpd/[56]*.json
        rm ${D}${datadir}/vpd/backup_restore_[56]*.json
        rm -f ${D}$systemd_system_unitdir/system-vpd.service
}

do_install:append:mf-redundant-bmc() {
        # patch the vpd-manager.service file
        override_dir=${D}${systemd_system_unitdir}/vpd-manager.service.d
        install -d ${override_dir}
        install -m 0644 ${UNPACKDIR}/vpd-manager-rbmc-override.conf \
                ${override_dir}/vpd-manager-rbmc-override.conf
}

