SUMMARY = "OpenPower procedure control"
DESCRIPTION = "Provides procedures that run against the host chipset"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"

S = "${WORKDIR}/git"

inherit meson obmc-phosphor-utils pkgconfig
inherit systemd
inherit phal

SRC_URI:p10bmc = "git://github.com/ibm-openbmc/openpower-proc-control;nobranch=1;protocol=https"
SRCREV:p10bmc = "51bfd824102006c6e84ab4fec5aed2112749b2b3"

SRC_URI:pstbmc = "git://git@github.ibm.com/openbmc/openpower-proc-control;nobranch=1;protocol=ssh"
SRCREV:pstbmc = "940cce755a88dcd216c01625db641f9211858bb5"

SRC_URI:rainiest = "git://git@github.ibm.com/openbmc/openpower-proc-control;nobranch=1;protocol=ssh"
SRCREV:rainiest = "940cce755a88dcd216c01625db641f9211858bb5"

SRC_URI:rbmc-prototype = "git://git@github.ibm.com/openbmc/openpower-proc-control;nobranch=1;protocol=ssh"
SRCREV:rbmc-prototype = "940cce755a88dcd216c01625db641f9211858bb5"

DEPENDS += " \
        phosphor-logging \
        phosphor-dbus-interfaces \
        libgpiod \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'hostfw', '', d)} \
        "

RDEPENDS:${PN} += " op-proc-control-systemd-links ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next','ecmd','',d)}"

EXTRA_OEMESON += "-Dop_dump_obj_path=/xyz/openbmc_project/dump/system"

EXTRA_OEMESON += "-Dtests=disabled"

DEPENDS += " ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next','ecmd','',d)}"

PACKAGECONFIG[phal] = "-Dphal_backend=legacy,,pdata"
PACKAGECONFIG[op-fsi] = "-Dopenfsi=enabled, -Dopenfsi=disabled"
PACKAGECONFIG[rbmc-cfam-daemon] = "-Drbmc-cfam-daemon=enabled, -Drbmc-cfam-daemon=disabled"

# By default all openpower systems support op-fsi
PACKAGECONFIG:append = " op-fsi"
PACKAGECONFIG:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', 'rbmc-cfam-daemon', '', d)}"

TEMPLATE = "pcie-poweroff@.service"
INSTANCE_FORMAT = "pcie-poweroff@{}.service"
INSTANCES = "${@compose_list(d, 'INSTANCE_FORMAT', 'OBMC_CHASSIS_INSTANCES')}"
SYSTEMD_PACKAGES = "${PN}"
SYSTEMD_SERVICE:${PN} = "${TEMPLATE} ${INSTANCES}"

SYSTEMD_SERVICE:${PN} += " \
    op-cfam-reset.service \
    op-continue-mpreboot@.service \
    op-enter-mpreboot@.service \
    op-stop-instructions@.service \
    xyz.openbmc_project.Control.Host.NMI.service \
    ${@bb.utils.contains_any('MACHINE_FEATURES', 'phal phal-next', ' \
        op-reset-host-check@.service \
        op-reset-host-clear.service \
        phal-export-devtree@.service \
        phal-import-devtree@.service \
        phal-reinit-devtree.service \
        proc-pre-poweroff@.service \
        set-spi-mux.service \
        phal-create-boottime-guard-indicator.service \
        op-clear-sys-dump-active@.service \
        op-clock-data-logger@.service ', '', d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', ' \
        xyz.openbmc_project.State.BMC.Redundancy.Sibling.service \
        xyz.openbmc_project.Control.SideBandBus.service ', '', d)}"

# All P12 systems support phal
SYSTEMD_SERVICE:${PN}:append:rainiest = " phal-copy-dtb.service update_hw_model@.service set_ref_clock@.service \
        sppe_boot@.service sppe_code_update@.service sppe_attr_override@.service sppe_chipinit@.service \
        smp_training@.service sppe_bootstrap@.service \
        "
SYSTEMD_SERVICE:${PN}:append:huygens = " phal-copy-dtb.service update_hw_model@.service set_ref_clock@.service \
        sppe_boot@.service sppe_code_update@.service sppe_attr_override@.service sppe_chipinit@.service \
        smp_training@.service sppe_bootstrap@.service \
        "

inherit redundant-bmc
RBMC_ACTIVE_ONLY_SERVICES:${PN} = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'op-reset-host-check@0.service', '', d)} \
"

do_install:append() {
    # Check if ecmd-plugin is enabled
    if ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'true', 'false', d)}; then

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
