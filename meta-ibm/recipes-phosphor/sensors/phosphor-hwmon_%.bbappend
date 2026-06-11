FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append:ibm-ac-server = " \
           file://70-hwmon.rules \
           "

CHIPS:witherspoon = " \
               bus@1e78a000/i2c@100/max31785@52 \
               bus@1e78a000/i2c@100/power-supply@68 \
               bus@1e78a000/i2c@100/power-supply@69 \
               bus@1e78a000/i2c@100/bmp280@77 \
               bus@1e78a000/i2c@100/dps310@76 \
               bus@1e78a000/i2c@140/ir35221@70 \
               bus@1e78a000/i2c@140/ir35221@71 \
               bus@1e78a000/i2c@180/ir35221@70 \
               bus@1e78a000/i2c@180/ir35221@71 \
               bus@1e78a000/i2c@380/tmp275@4a \
               "

CHIPS:witherspoon-tacoma = " \
               bus@1e78a000/i2c@200/max31785@52 \
               bus@1e78a000/i2c@200/power-supply@68 \
               bus@1e78a000/i2c@200/power-supply@69 \
               bus@1e78a000/i2c@200/bmp280@77 \
               bus@1e78a000/i2c@200/dps310@76 \
               bus@1e78a000/i2c@280/ir35221@70 \
               bus@1e78a000/i2c@280/ir35221@71 \
               bus@1e78a000/i2c@300/ir35221@70 \
               bus@1e78a000/i2c@300/ir35221@71 \
               bus@1e78a000/i2c@500/tmp275@4a \
               "

CHIPS:p10bmc = " \
               1e78a200.i2c/i2c-3/3-0068 \
               1e78a200.i2c/i2c-3/3-0069 \
               1e78a200.i2c/i2c-3/3-006a \
               1e78a200.i2c/i2c-3/3-006d \
               1e78a200.i2c/i2c-3/3-006b \
               1e78a200.i2c/i2c-3/3-005a \
               1e78a200.i2c/i2c-3/3-005b \
               1e78a400.i2c/i2c-7/7-0052 \
               1e78a400.i2c/i2c-7/7-0053 \
               1e78a780.i2c/i2c-14/i2c-30/30-0052 \
               "

CHIPS:rbmc-prototype = " \
               i2c,7-0052 \
               i2c,3-0068 \
               i2c,3-0069 \
               i2c,3-006a \
               i2c,3-006b \
"

CHIPS:huygens = " \
              i2c,162-0068 \
              i2c,164-0068 \
              i2c,262-0068 \
              i2c,264-0068 \
              i2c,362-0068 \
              i2c,364-0068 \
              i2c,462-0068 \
              i2c,464-0068 \
              i2c,562-0068 \
              i2c,564-0068 \
              i2c,662-0068 \
              i2c,664-0068 \
              i2c,762-0068 \
              i2c,764-0068 \
              i2c,862-0068 \
              i2c,864-0068 \
              i2c,173-0023 \
              i2c,174-0021 \
              i2c,175-0020 \
              i2c,176-0022 \
              i2c,273-0023 \
              i2c,274-0021 \
              i2c,275-0020 \
              i2c,276-0022 \
              i2c,373-0023 \
              i2c,374-0021 \
              i2c,375-0020 \
              i2c,376-0022 \
              i2c,473-0023 \
              i2c,474-0021 \
              i2c,475-0020 \
              i2c,476-0022 \
              i2c,573-0023 \
              i2c,574-0021 \
              i2c,575-0020 \
              i2c,576-0022 \
              i2c,673-0023 \
              i2c,674-0021 \
              i2c,675-0020 \
              i2c,676-0022 \
              i2c,773-0023 \
              i2c,774-0021 \
              i2c,775-0020 \
              i2c,776-0022 \
              i2c,873-0023 \
              i2c,874-0021 \
              i2c,875-0020 \
              i2c,876-0022 \
              "

ITEMSFMT = "ahb/apb@1e780000/{0}.conf"
ITEMSFMT:p10bmc = "devices/platform/ahb/1e780000.apb/1e780000.apb--bus@1e78a000/{0}.conf"
ITEMSFMT:rbmc-prototype = "{0}.conf"
ITEMSFMT:huygens = "{0}.conf"

ITEMS = "${@compose_list(d, 'ITEMSFMT', 'CHIPS')}"

OCCS = " \
        00--00--00--06/sbefifo1-dev0/occ-hwmon.1 \
        00--00--00--0a/fsi-master/fsi1/slave@01--00/01--01--00--06/sbefifo2-dev0/occ-hwmon.2 \
        "
OCCSFMT = "devices/platform/gpio-fsi/fsi-master/fsi0/slave@00--00/{0}.conf"
OCCITEMS = "${@compose_list(d, 'OCCSFMT', 'OCCS')}"

ENVS = "obmc/hwmon/{0}"
SYSTEMD_ENVIRONMENT_FILE:${PN}:append:ibm-ac-server = " ${@compose_list(d, 'ENVS', 'ITEMS')}"
SYSTEMD_ENVIRONMENT_FILE:${PN}:append:ibm-ac-server = " ${@compose_list(d, 'ENVS', 'OCCITEMS')}"
SYSTEMD_ENVIRONMENT_FILE:${PN}:append:p10bmc = " ${@compose_list(d, 'ENVS', 'ITEMS')}"
SYSTEMD_ENVIRONMENT_FILE:${PN}:append:rbmc-prototype = " ${@compose_list(d, 'ENVS', 'ITEMS')}"
SYSTEMD_ENVIRONMENT_FILE:${PN}:append:huygens = " ${@compose_list(d, 'ENVS', 'ITEMS')}"

# Enable and install the max31785-msl package
PACKAGECONFIG:append:ibm-ac-server = " max31785-msl"
SYSTEMD_ENVIRONMENT_FILE:max31785-msl:append:ibm-ac-server = " obmc/hwmon-max31785/max31785.conf"
SYSTEMD_LINK:max31785-msl:append:ibm-ac-server = " ../phosphor-max31785-msl@.service:multi-user.target.wants/phosphor-max31785-msl@${MACHINE}.service"

PACKAGECONFIG:append:p10bmc = " use-dev-path"
PACKAGECONFIG:remove:rbmc-prototype = "use-dev-path"
PACKAGECONFIG:append:rbmc-prototype = " use-bus-device"
PACKAGECONFIG:append:huygens = " use-bus-device"
EXTRA_OEMESON:append = " -Dnegative-errno-on-fail=false -Dupdate-functional-on-fail=false"
