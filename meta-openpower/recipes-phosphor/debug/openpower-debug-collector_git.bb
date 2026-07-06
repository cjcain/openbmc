SUMMARY = "OpenPOWER Debug Collector"
DESCRIPTION = "Application to log error during host checkstop and watchdog timeout"

PR = "r1"
PV = "1.0+git${SRCPV}"

OP_DEBUG_COLLECTOR_PKGS = " \
                          ${PN}-openpower-dump-monitor \
                          "
PACKAGE_BEFORE_PN = "${OP_DEBUG_COLLECTOR_PKGS}"

inherit pkgconfig meson \
        obmc-phosphor-dbus-service \
        obmc-phosphor-systemd \
        python3native \
        phosphor-dbus-yaml \
        phosphor-debug-collector \
        phal

require ${BPN}.inc
require ${BPN}-systemd-links.inc

OPENPOWER_DUMP_DEPENDS = " \
        phosphor-dbus-interfaces \
        "
OPENPOWER_DUMP_DEPENDS:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'pdata ipl pdbg', '', d)}"
OPENPOWER_DUMP_DEPENDS:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'phal-hostfw', '', d)}"

DEPENDS += " \
        phosphor-logging \
        ${PYTHON_PN}-sdbus++-native \
        cli11 \
        "
DEPENDS:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'phal', ' ipl ', '', d)}"

RDEPENDS:${PN} += "bash"
RDEPENDS:${PN} += "${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'python3-core', '', d)}"

S = "${WORKDIR}/git"

# This provides below applications that are called into in case
# of host checkstop, host watchdog and host watchdog-timeout respectively.
APPS =  " \
        checkstop \
        watchdog \
        ${@bb.utils.contains('MACHINE_FEATURES', 'phal', '', 'watchdog-timeout', d)} \
       "
# Enable openpower-dump-collection if phal OR phal-next is present
PACKAGECONFIG:append = " \
  ${@bb.utils.contains_any('MACHINE_FEATURES', \
      'phal phal-next', 'openpower_dump_collection', '', d)}"

DEBUG_TMPL = "openpower-debug-collector-{0}@.service"
SYSTEMD_SERVICE:${PN} += "${@compose_list(d, 'DEBUG_TMPL', 'APPS')}"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('MACHINE_FEATURES', 'openpower_dump_collection', 'openpower-dump-monitor.service', '', d)}"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('MACHINE_FEATURES', 'openpower_dump_collection', 'clear_resourcedumps_poweroff.service', '', d)}"
SYSTEMD_SERVICE:${PN} += "${@bb.utils.contains('MACHINE_FEATURES', 'openpower_dump_collection', 'clear_systemdumps_poweroff.service', '', d)}"

FILES:${PN}:append = " ${systemd_system_unitdir}/* "

PACKAGECONFIG[openpower_dump_collection] = " \
        -Ddump-collection=enabled,  \
        -Ddump-collection=disabled, \
        ${OPENPOWER_DUMP_DEPENDS}, \
"

# Do not depend on phosphor-logging for native build
DEPENDS:remove:class-native = "phosphor-logging"

# Do not depend on phosphor-logging for native SDK build
DEPENDS:remove:class-nativesdk = "phosphor-logging ipl"

# Conditionally include files if openpower-dump-collection is enabled
FILES:${PN} += "${@bb.utils.contains('PACKAGECONFIG', 'openpower_dump_collection', '${datadir}/dreport.d/', '', d)}"

# Conditionally include dumptool Python package for phal-next
FILES:${PN} += "${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', '${PYTHON_SITEPACKAGES_DIR}/dumptool ${bindir}/dumptool', '', d)}"

#Link in the plugins so dreport run them at the appropriate time
python link_openpower_dump_plugins() {
    source = d.getVar('S', True)
    source_path = os.path.join(source, "dump", "tools", "bmcdump", "plugins")
    bmc_plugins = os.listdir(source_path)
    for bmc_plugin in bmc_plugins:
        bmc_plugin_name = os.path.join(source_path, bmc_plugin)
        install_dreport_user_script("dreport_op.conf", bmc_plugin_name, d)
}
IBM_INSTALL_POSTFUNCS = "link_openpower_dump_plugins"
do_install[postfuncs] += "${IBM_INSTALL_POSTFUNCS}"
