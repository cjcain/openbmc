SUMMARY = "Redundant BMC Configuration"
PR = "r1"
PV = "1.0+git${SRCPV}"

require phosphor-state-manager.inc
inherit allarch

S = "${WORKDIR}/git"
FILES:${PN} = "${datadir}/redundant-bmc/active-bmc-only.conf"

do_install() {
    # install into the sysroot for redundant-bmc.bbclass to use
    install -m 0644 -D ${S}/service_files/active-bmc-only.conf ${D}${datadir}/redundant-bmc/active-bmc-only.conf
}
