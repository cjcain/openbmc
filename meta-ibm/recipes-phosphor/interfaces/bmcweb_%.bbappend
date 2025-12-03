EXTRA_OEMESON:append = " \
    -Dibm-management-console=enabled \
    -Dredfish-dump-log=enabled \
    -Dredfish-oem-manager-fan-data=disabled \
    -Dredfish-bmc-journal=disabled \
    -Dinsecure-enable-redfish-query=enabled \
    -Dredfish-dbus-log=enabled \
    -Dhttp-body-limit=400 \
"

EXTRA_OEMESON:append:ibm-enterprise = " \
    -Dkvm=disabled \
    -Dvm-websocket=disabled \
    -Dredfish-allow-deprecated-power-thermal=disabled \
    -Dhypervisor-computer-system=enabled \
    -Dredfish-updateservice-use-dbus=disabled \
"

# Downstream only
EXTRA_OEMESON:append:ibm-enterprise = " \
    -Dbmc-shell-socket=enabled \
    -Devent-subscription=enabled \
    -Dibm-led-extensions=enabled \
    -Dibm-usb-code-update=enabled \
    -Dhw-isolation=enabled \
    -Dhypervisor-serial-socket=enabled \
    -Dredfish-license=enabled \
"

EXTRA_OEMESON:append:system1 = " \
    -Dredfish-allow-deprecated-power-thermal=disabled \
"

PACKAGECONFIG:remove:ibm-enterprise = "mutual-tls-auth"

PACKAGECONFIG:append:df-linux-audit = " linux-audit"
PACKAGECONFIG[linux-audit] = "-Daudit-events=enabled, -Daudit-events=disabled, audit, auditd"

PACKAGECONFIG:append = " ${@bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', 'redundant-bmc', '', d)}"
PACKAGECONFIG[redundant-bmc] = "-Dexperimental-redfish-redundant-manager=enabled -Dredfish-aggregation=enabled"

EXTRA_OEMESON:append:witherspoon-tacoma = " \
    -Dkvm=disabled \
    -Dvm-websocket=disabled \
    -Dhypervisor-computer-system=enabled \
"
PACKAGECONFIG:remove:witherspoon-tacoma = "mutual-tls-auth"

inherit obmc-phosphor-discovery-service

REGISTERED_SERVICES:${PN} += "obmc_redfish:tcp:443:"
REGISTERED_SERVICES:${PN} += "obmc_rest:tcp:443:"
