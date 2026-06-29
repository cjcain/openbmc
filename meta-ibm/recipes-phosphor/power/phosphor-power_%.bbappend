FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

inherit obmc-phosphor-systemd

SRC_URI:append:ibm-ac-server = " file://psu.json"

EXTRA_OEMESON:append:ibm-ac-server = " -Ducd90160-yaml=${STAGING_DIR_HOST}${datadir}/power-sequencer/ucd90160.yaml"
EXTRA_OEMESON:append:ibm-enterprise = " -Dibm-vpd=true -Dsequencer-use-default-config-file=false"

DEPENDS:append:ibm-ac-server = " power-sequencer"
DEPENDS:append:ibm-enterprise = " power-sequencer"

PACKAGECONFIG:append:ibm-ac-server = " monitor"
PACKAGECONFIG:append:ibm-enterprise = " monitor-ng"

do_install:append:ibm-ac-server(){
    install -D ${UNPACKDIR}/psu.json ${D}${datadir}/phosphor-power/psu.json
}
FILES:${PN}:append:ibm-ac-server = " ${datadir}/phosphor-power/psu.json"

do_install:append:ibm-enterprise(){
    # Remove public version of regulators JSON config files installed by this
    # repository.  In GHE the private versions are used, and they are installed
    # by the ibm-private-data repository.
    rm ${D}${datadir}/phosphor-regulators/*
}

PSU_MONITOR_ENV_FMT = "obmc/power-supply-monitor/power-supply-monitor-{0}.conf"
SYSTEMD_ENVIRONMENT_FILE:${PN}-monitor:append:ibm-ac-server = " ${@compose_list(d, 'PSU_MONITOR_ENV_FMT', 'OBMC_POWER_SUPPLY_INSTANCES')}"

RDEPENDS:${PN}:append:ibm-enterprise = " ibm-ups"

# If building for Huygens, add dependency to the phosphor-power-sequencer
# service to wait for VPD collection to be complete. Dependency is not created
# for other machines because it leads to a systemd dependency cycle.
SYSTEMD_OVERRIDE:${PN}-control:append:huygens = " wait-vpd-parsers.conf:phosphor-power-control.service.d/wait-vpd-parsers.conf"
