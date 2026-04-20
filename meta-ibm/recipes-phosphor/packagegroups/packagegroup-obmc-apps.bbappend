POWER_SERVICE_PACKAGES_AC_SERVER = " \
    phosphor-power-monitor \
    phosphor-power-systemd-links-monitor \
    phosphor-power-sequencer \
    phosphor-power-systemd-links-sequencer \
    phosphor-power-utils \
    phosphor-power \
"

# P10 does not need/want the old PSU monitor
POWER_SERVICE_PACKAGES_IBM_ENTERPRISE = " \
    phosphor-power-control \
    phosphor-power-utils \
    phosphor-power \
    phosphor-power-regulators \
    phosphor-power-systemd-links-regulators \
    phosphor-power-psu-monitor \
"

# These are the huygens-specific power service packages.
POWER_SERVICE_PACKAGES_HUYGENS = " \
    phosphor-power-chassis \
"

EXTRA_IBM_LOGGING_PKGS = ""
EXTRA_IBM_LOGGING_PKGS:witherspoon = ""
EXTRA_IBM_LOGGING_PKGS:witherspoon-tacoma = ""
EXTRA_IBM_LOGGING_PKGS:ibm-enterprise = " \
    python3-sbe-log-parsers \
    hostboot-pel-parsers \
    openpower-pel-parsers \
    openpower-hw-diags-pel-parser-data \
    python3-poz-log-parsers \
"

RDEPENDS:${PN}-inventory:append:ibm-ac-server = " openpower-fru-vpd phosphor-cooling-type phosphor-gpio-monitor-presence"
RDEPENDS:${PN}-inventory:append:ibm-enterprise = " openpower-fru-vpd openpower-occ-control phosphor-gpio-monitor-presence entity-manager"
RDEPENDS:${PN}-inventory:append:huygens = " openpower-fru-vpd entity-manager"
RDEPENDS:${PN}-inventory:append:witherspoon-tacoma = " entity-manager"
RDEPENDS:${PN}-inventory:remove:huygens = " openpower-occ-control ${VIRTUAL-RUNTIME_obmc-fan-presence}"
RDEPENDS:${PN}-inventory:remove:skiboards = " openpower-occ-control ${VIRTUAL-RUNTIME_obmc-fan-presence}"
RDEPENDS:${PN}-inventory:remove:rainiest = " openpower-occ-control"
RDEPENDS:${PN}-inventory:remove:rbmc-prototype = " openpower-occ-control"
RDEPENDS:${PN}-inventory:remove:ibm-evb-ast2700 = " openpower-occ-control"
RDEPENDS:${PN}-inventory:remove:pstbmc-ast2700 = " openpower-occ-control ${VIRTUAL-RUNTIME_obmc-fan-presence}"
RDEPENDS:${PN}-extras:append:rbmc-prototype = " power-he-platform-app mboxd"
RDEPENDS:${PN}-extras:append:huygens = " power-he-platform-app"
RDEPENDS:${PN}-extras:append:rainiest = " power-he-platform-app"

RDEPENDS:${PN}-fan-control:append:ibm-ac-server = " fan-watchdog"
RDEPENDS:${PN}-fan-control:append:ibm-enterprise = " fan-watchdog"

RDEPENDS:${PN}-extras:append:ibm-ac-server = " ${POWER_SERVICE_PACKAGES_AC_SERVER} witherspoon-power-supply-sync"
RDEPENDS:${PN}-extras:append:ibm-enterprise = " ${POWER_SERVICE_PACKAGES_IBM_ENTERPRISE} ibm-private-data dbus-sensors phosphor-virtual-sensor"
#Add openpower-hw-diags only if phal-next MACHINE FEATURE is not selected
RDEPENDS:${PN}-extras:append:ibm-enterprise = " \
    pldm \
    ${@bb.utils.contains('MACHINE_FEATURES','phal-next','', 'openpower-hw-diags', d)} \
    srvcfg-manager biosconfig-manager phosphor-post-code-manager \
    phosphor-host-postd debug-trigger libmctp mux-workarounds \
    phosphor-boot-indicator panel \
"
RDEPENDS:${PN}-extras:append:ibm-enterprise = " platform-fru-detect"
RDEPENDS:${PN}-extras:append:ibm-enterprise = " powervm-handler"
RDEPENDS:${PN}-extras:remove:ibm-enterprise = "obmc-ikvm liberation-fonts uart-render-controller"
RDEPENDS:${PN}-extras:append:witherspoon-tacoma = " pldm srvcfg-manager biosconfig-manager phosphor-post-code-manager phosphor-host-postd kexec-tools makedumpfile kdump vmcore-dmesg debug-trigger libmctp"
RDEPENDS:${PN}-extras:remove:witherspoon-tacoma = "obmc-ikvm liberation-fonts uart-render-controller"
RDEPENDS:${PN}-extras:append:sbp1 = " phosphor-ipmi-ipmb "
RDEPENDS:${PN}-extras:append:huygens = " ${POWER_SERVICE_PACKAGES_HUYGENS}"
RDEPENDS:${PN}-extras:remove:rainiest = " phosphor-psu-software-manager panel"
RDEPENDS:${PN}-extras:remove:rbmc-prototype = " phosphor-psu-software-manager panel phosphor-software-manager-usb"
RDEPENDS:${PN}-extras:remove:ibm-evb-ast2700 = " phosphor-psu-software-manager panel"
RDEPENDS:${PN}-extras:remove:pstbmc-ast2700 = " phosphor-psu-software-manager panel"
RDEPENDS:${PN}-extras:remove:huygens = " phosphor-psu-software-manager platform-fru-detect"
RDEPENDS_${PN}-extras:append:ibm-enterprise = " openpower-debug-collector-openpower-dump-monitor"

RDEPENDS:${PN}-software:append:ibm-ac-server = " phosphor-software-manager-sync"
RDEPENDS:${PN}-software:append:ibm-enterprise = " phosphor-software-manager-usb"
RDEPENDS:${PN}-software:append:ibm-enterprise = " phosphor-software-manager-side-switch"
RDEPENDS:${PN}-software:append:system1 = " phosphor-software-manager-side-switch"
RDEPENDS:${PN}-extras:remove:rainiest = " phosphor-software-manager-usb"
RDEPENDS:${PN}-extras:remove:ibm-evb-ast2700 = " phosphor-software-manager-usb"
RDEPENDS:${PN}-extras:remove:pstbmc-ast2700 = " phosphor-software-manager-usb"
RDEPENDS:${PN}-extras:remove:huygens = " phosphor-software-manager-usb"

RDEPENDS:${PN}-host-state-mgmt:remove:ibm-enterprise = "checkstop-monitor"
RDEPENDS:${PN}-logging:append = " ${EXTRA_IBM_LOGGING_PKGS}"
RDEPENDS:${PN}-leds:remove:witherspoon-tacoma = "phosphor-led-manager-faultmonitor"
RDEPENDS:${PN}-devtools:remove:witherspoon = "rsync"
RDEPENDS:${PN}-extras:append:p10bmc = " license-manager"
