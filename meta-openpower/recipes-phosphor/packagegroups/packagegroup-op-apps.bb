SUMMARY = "OpenBMC for OpenPOWER - Applications"
PR = "r1"

inherit packagegroup phal

PROVIDES = "${PACKAGES}"
PACKAGES = " \
        ${PN}-chassis \
        ${PN}-fans \
        ${PN}-flash \
        ${PN}-system \
        "

PROVIDES += "virtual/obmc-chassis-mgmt"
PROVIDES += "virtual/obmc-fan-mgmt"
PROVIDES += "virtual/obmc-flash-mgmt"
PROVIDES += "virtual/obmc-system-mgmt"

RPROVIDES:${PN}-chassis += "virtual-obmc-chassis-mgmt"
RPROVIDES:${PN}-fans += "virtual-obmc-fan-mgmt"
RPROVIDES:${PN}-flash += "virtual-obmc-flash-mgmt"
RPROVIDES:${PN}-system += "virtual-obmc-system-mgmt"

SUMMARY:${PN}-chassis = "OpenPOWER Chassis"
RDEPENDS:${PN}-chassis = " \
        obmc-phosphor-buttons-signals \
        obmc-phosphor-buttons-handler \
        phosphor-skeleton-control-power \
        obmc-host-failure-reboots \
        "
# No buttons on rainiest
RDEPENDS:${PN}-chassis:remove:rainiest = " \
        obmc-phosphor-buttons-signals \
        obmc-phosphor-buttons-handler \
        "
RDEPENDS:${PN}-chassis:remove:ibm-evb-ast2700 = " \
        obmc-phosphor-buttons-signals \
        obmc-phosphor-buttons-handler \
        "
RDEPENDS:${PN}-chassis:remove:pstbmc-ast2700 = " \
        obmc-phosphor-buttons-signals \
        obmc-phosphor-buttons-handler \
        "
# No buttons wired on rbmc-prototype
RDEPENDS:${PN}-chassis:remove:rbmc-prototype = " \
        obmc-phosphor-buttons-signals \
        obmc-phosphor-buttons-handler \
        "

#Pull in obmc-fsi on all P9 OpenPOWER systems
RDEPENDS:${PN}-chassis += "${@bb.utils.contains('MACHINE_FEATURES', 'op-fsi', 'op-fsi', '', d)}"

#Pull in p9-cfam-override on all P9 OpenPOWER systems
RDEPENDS:${PN}-chassis += "${@bb.utils.contains('MACHINE_FEATURES', 'p9-cfam-override', 'p9-cfam-override', '', d)}"

SUMMARY:${PN}-fans = "OpenPOWER Fans"
RDEPENDS:${PN}-fans = " \
        "

SUMMARY:${PN}-flash = "OpenPOWER Flash"

RDEPENDS:${PN}-flash = " \
        openpower-software-manager\
        "

# Applications and Tools based on PHAL
#todo: support guard and openpower-hw-isolation for phal-next
PHAL_APPS = "${@bb.utils.contains('MACHINE_FEATURES', 'phal-next','ecmd', '',d)} \
    ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'ecmd-pdbg', '', d)} \
"
#TODO: p12-huygens and p12-pst need to migrate to phal-next, then phal filter can be removed
PHAL_APPS:append = "${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'phal-hostfw', '', d)}"

SUMMARY:${PN}-system = "OpenPOWER System"

RDEPENDS:${PN}-system = " \
    ${@bb.utils.contains('MACHINE_FEATURES', 'phal', 'pdbg croserver', '', d)} \
    ${@bb.utils.contains_any('MACHINE_FEATURES', 'phal phal-next', d.getVar('PHAL_APPS') or '', '', d)} \
"
