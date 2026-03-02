FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"
PACKAGECONFIG:append:ibm-ac-server = " associations"
SRC_URI:append:ibm-ac-server = " file://associations.json"
DEPENDS:append:ibm-ac-server = " inventory-cleanup"

PACKAGECONFIG:append:ibm-enterprise = " associations"
DEPENDS:remove:ibm-enterprise = " phosphor-inventory-manager-assettag"
SRC_URI:append:p10bmc = " \
    file://ibm,rainier-2u_associations.json \
    file://ibm,rainier-4u_associations.json \
    file://ibm,everest_associations.json \
    file://ibm,blueridge-2u_associations.json \
    file://ibm,blueridge-4u_associations.json \
    file://ibm,fuji_associations.json \
    file://ibm,balcones_associations.json \
    "

SRC_URI:append:rbmc-prototype = "file://ibm,rbmc-prototype_associations.json"

SRC_URI:append:huygens = " file://ibm,huygens-8n_associations.json"

# At a minimum, PIM expects base_datadir to be present
do_install:append() {
    install -d ${D}${base_datadir}
}

do_install:append:ibm-ac-server() {
    install -d ${D}${base_datadir}
    install -m 0755 ${UNPACKDIR}/associations.json ${D}${base_datadir}/associations.json
}

do_install:append:p10bmc() {
    install -d ${D}${base_datadir}
    install -m 0755 ${UNPACKDIR}/ibm,rainier-2u_associations.json ${D}${base_datadir}/ibm,rainier-2u_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,rainier-4u_associations.json ${D}${base_datadir}/ibm,rainier-4u_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,everest_associations.json ${D}${base_datadir}/ibm,everest_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,blueridge-2u_associations.json ${D}${base_datadir}/ibm,blueridge-2u_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,blueridge-4u_associations.json ${D}${base_datadir}/ibm,blueridge-4u_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,fuji_associations.json ${D}${base_datadir}/ibm,fuji_associations.json
    install -m 0755 ${UNPACKDIR}/ibm,balcones_associations.json ${D}${base_datadir}/ibm,balcones_associations.json
}

do_install:append:rbmc-prototype() {
    rm -rf ${D}${base_datadir}/*associations.json
    install -m 0755 ${UNPACKDIR}/ibm,rbmc-prototype_associations.json ${D}${base_datadir}/ibm,rbmc-prototype_associations.json
}

do_install:append:huygens() {
    rm -rf ${D}${base_datadir}/*associations.json
    install -m 0755 ${UNPACKDIR}/ibm,huygens-8n_associations.json ${D}${base_datadir}/ibm,huygens-8n_associations.json
}

SRC_URI:append:skiboards = " file://set-bmc-position-in-pim.service"
FILES:${PN}:append:skiboards = " ${systemd_system_unitdir}/set-bmc-position-in-pim.service"

do_install:append:skiboards() {
    install -D -m 0644 ${UNPACKDIR}/set-bmc-position-in-pim.service ${D}${systemd_system_unitdir}/
}

pkg_postinst:${PN}:append:skiboards() {
    mkdir -p $D$systemd_system_unitdir/multi-user.target.wants
    LINK="$D$systemd_system_unitdir/multi-user.target.wants"
    TARGET="../set-bmc-position-in-pim.service"
    ln -s $TARGET $LINK
}
