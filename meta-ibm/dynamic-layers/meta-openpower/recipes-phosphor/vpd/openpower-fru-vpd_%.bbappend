DEPENDS:append = " cli11"
DEPENDS:append = " nlohmann-json"
DEPENDS:append = " phosphor-dbus-interfaces"
DEPENDS:append = " libgpiod"

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SYSTEMD_SERVICE:${PN}:append = " system-vpd.service"
SYSTEMD_SERVICE:${PN}:append = " wait-vpd-parsers.service"
SYSTEMD_SERVICE:${PN}:append = " vpd-manager.service"
PACKAGECONFIG:append = " ibm_system"

EXTRA_OEMESON := " -Dibm_system=enabled -Dtests=disabled"

SRC_URI:append = " file://ecc_impl.patch"
SRC_URI:append = " file://70001000.json"
SRC_URI:append = " file://76002000.json"
FILES:${PN}:append = " ${datadir}/vpd/*.json"

do_install:append:p10bmc() {
        # Remove files that are used by openpower-read-vpd
        DEST=${D}${inventory_envdir}
        rm ${DEST}/inventory
        rm ${D}/${nonarch_base_libdir}/udev/rules.d/70-op-vpd.rules
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
}

do_install:append:rbmc-prototype() {
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        # Remove P10, P11 JSONs
        rm ${D}${datadir}/vpd/[56]*.json
        rm ${D}${datadir}/vpd/backup_restore_[56]*.json
}

do_install:append:hyugens() {
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        # Remove P10, P11 JSONs
        rm ${D}${datadir}/vpd/[56]*.json
        rm ${D}${datadir}/vpd/backup_restore_[56]*.json
        rm ${D}$systemd_system_unitdir/system-vpd.service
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
