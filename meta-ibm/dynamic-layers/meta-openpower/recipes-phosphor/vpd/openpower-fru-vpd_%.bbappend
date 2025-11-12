DEPENDS:append = " cli11"
DEPENDS:append = " nlohmann-json"
DEPENDS:append = " phosphor-dbus-interfaces"
DEPENDS:append = " libgpiod"

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SYSTEMD_SERVICE:${PN}:remove = " system-vpd.service"
SYSTEMD_SERVICE:${PN}:append = " wait-vpd-parsers.service"
SYSTEMD_SERVICE:${PN}:append = " vpd-manager.service"
SYSTEMD_SERVICE:${PN}:remove = " op-vpd-parser.service"
PACKAGECONFIG:append = " ibm_system"

EXTRA_OEMESON := " -Dibm_system=enabled -Dtests=disabled -DSYSTEM_VPD_FILE_PATH='/usr/share/vpd/79D6-1.vpd'"

SRC_URI:append = " file://ecc_impl.patch"
SRC_URI:append = " file://70001000.json"
SRC_URI:append = " file://76002000.json"
SRC_URI:append = " file://79D6-1.vpd"
FILES:${PN}:append = " ${datadir}/vpd/*.json"
FILES:${PN}:append = " ${datadir}/vpd/*.vpd"

do_install:append() {
        install ${UNPACKDIR}/*.json ${D}${datadir}/vpd/
        install ${UNPACKDIR}/*.vpd ${D}${datadir}/vpd/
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
