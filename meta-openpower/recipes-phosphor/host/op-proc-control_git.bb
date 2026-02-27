SUMMARY = "OpenPower procedure control"
DESCRIPTION = "Provides procedures that run against the host chipset"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"

S = "${WORKDIR}/git"

inherit meson obmc-phosphor-utils pkgconfig
inherit systemd

SRC_URI:p10bmc = "git://github.com/ibm-openbmc/openpower-proc-control;nobranch=1;protocol=https"
SRCREV:p10bmc = "51bfd824102006c6e84ab4fec5aed2112749b2b3"

SRC_URI:pstbmc = "git://git@github.ibm.com/openbmc/openpower-proc-control;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "6f559bdcb9ee5ad10b6667d4ddb0c3018afd76c1"

SRC_URI:rainiest = "git://git@github.ibm.com/openbmc/openpower-proc-control;nobranch=1;protocol=ssh"
SRCREV:rainiest = "6f559bdcb9ee5ad10b6667d4ddb0c3018afd76c1"

DEPENDS += " \
        phosphor-logging \
        phosphor-dbus-interfaces \
        libgpiod \
        ${@bb.utils.contains('MACHINE_FEATURES', 'hostfw', 'hostfw', '', d)} \
        "

RDEPENDS:${PN} += " op-proc-control-systemd-links ecmd"

EXTRA_OEMESON += "-Dop_dump_obj_path=/xyz/openbmc_project/dump/system"

EXTRA_OEMESON += "-Dtests=disabled"

DEPENDS += "ecmd"

PACKAGECONFIG ??= "${@bb.utils.filter('MACHINE_FEATURES', 'phal op-fsi', d)}"
PACKAGECONFIG[phal] = "-Dphal=enabled, -Dphal=disabled -Dp9=enabled, pdata"
PACKAGECONFIG[op-fsi] = "-Dopenfsi=enabled, -Dopenfsi=disabled"
PACKAGECONFIG[rbmc-cfam-daemon] = "-Drbmc-cfam-daemon=enabled, -Drbmc-cfam-daemon=disabled"

# By default all openpower systems support op-fsi
PACKAGECONFIG = " op-fsi"
PACKAGECONFIG:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', 'rbmc-cfam-daemon', '', d)}"

TEMPLATE = "pcie-poweroff@.service"
INSTANCE_FORMAT = "pcie-poweroff@{}.service"
INSTANCES = "${@compose_list(d, 'INSTANCE_FORMAT', 'OBMC_CHASSIS_INSTANCES')}"
SYSTEMD_PACKAGES = "${PN}"
SYSTEMD_SERVICE:${PN} = "${TEMPLATE} ${INSTANCES}"


SYSTEMD_SERVICE:${PN} +=  " \
        op-cfam-reset.service \
        op-continue-mpreboot@.service \
        op-enter-mpreboot@.service \
        op-stop-instructions@.service \
        xyz.openbmc_project.Control.Host.NMI.service \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-reset-host-check@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-reset-host-clear.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'phal-export-devtree@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'phal-import-devtree@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'phal-reinit-devtree.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'proc-pre-poweroff@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'set-spi-mux.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'phal-create-boottime-guard-indicator.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-clear-sys-dump-active@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-clock-data-logger@.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', 'xyz.openbmc_project.State.BMC.Redundancy.Sibling.service', '', d)} \
        ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', 'xyz.openbmc_project.Control.SideBandBus.service', '', d)} \
        "

# All P12 systems support phal
SYSTEMD_SERVICE:${PN}:append:rainiest = " phal-copy-dtb.service update_hw_model@.service set_ref_clock@.service \
        sppe_boot@.service sppe_code_update@.service sppe_attr_override@.service sppe_chipinit@.service \
        smp_training@.service sppe_bootstrap@.service \
        "
SYSTEMD_SERVICE:${PN}:append:pstbmc = " phal-copy-dtb.service"
SYSTEMD_SERVICE:${PN}:append:huygens = " phal-copy-dtb.service"

inherit redundant-bmc
RBMC_ACTIVE_ONLY_SERVICES:${PN} = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-reset-host-check@0.service', '', d)} \
"

hostfw_enabled = "${@bb.utils.contains('MACHINE_FEATURES', 'hostfw', 'enabled', 'disabled', d)}"
EXTRA_OEMESON += " \
    -Dhostfw=${hostfw_enabled} \
    -Decmd-plugin=${@hostfw_enabled} \
"

do_install:append() {
    # Check if ecmd-plugin is enabled
    if ${@bb.utils.contains('MACHINE_FEATURES', 'hostfw', 'true', 'false', d)}; then

        ECMD_DLL_ENV=ecmd-plugin-env.sh
        ECMD_DLL_PATH=${datadir}/op-proc-control

        install -d ${D}${ECMD_DLL_PATH}
        echo '#!/bin/sh' > ${D}${ECMD_DLL_PATH}/${ECMD_DLL_ENV}
        echo 'export ECMD_DLL_FILE=/usr/lib/libecmd-plugin.so.1' >> ${D}${ECMD_DLL_PATH}/${ECMD_DLL_ENV}
        chmod 0755 ${D}${ECMD_DLL_PATH}/${ECMD_DLL_ENV}

        install -d ${D}${sysconfdir}/profile.d
        ln -s ${ECMD_DLL_PATH}/${ECMD_DLL_ENV} ${D}${sysconfdir}/profile.d/${ECMD_DLL_ENV}

        install -d ${D}${prefix}/help
        install -m 0644 ${S}/ecmd-plugin/istep_list.htxt ${D}${prefix}/help/

    fi
}

FILES:${PN} += "${prefix}/help"
FILES:${PN} += "${datadir}/op-proc-control ${sysconfdir}/profile.d "
FILES:${PN}:append = " ${systemd_system_unitdir}/*"

inherit redundant-bmc
RBMC_ACTIVE_ONLY_SERVICES:${PN} = " \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'set-spi-mux.service', '', d)} \
"
