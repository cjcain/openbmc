inherit obmc-phosphor-systemd meson

# PACKAGECONFIG:append = " attestation-config"
# PACKAGECONFIG:rbmc-prototype:append = " pingtest-config"

vardir = "/etc"
iface = "eth2"
iface:skiboards = "eth1"

add_conf_entry() {
    local filepath="$1"
    local key="$2"
    local value="$3"
    
    echo "    \"$key\":$value," >> "$filepath"
}

add_end_conf_entry() {
    local filepath="$1"
    local key="$2"
    local value="$3"
    
    echo "    \"$key\":$value" >> "$filepath"
}

add_conf_string() {
    local filepath="$1"
    local string="$2"
    
    echo "$string" >> "$filepath"
}

install_bmc_pairing_manager_configuration() {
    install -d ${D}${vardir}/bmc-pairing-manager/
    local conffile="${D}${vardir}/bmc-pairing-manager/bmc-pairing-manager.conf"
    # Remove file if it exists to avoid appending
    rm -f "$conffile"
    add_conf_string "$conffile" '{'
    add_conf_entry "$conffile" "port" "8092"
    add_conf_entry "$conffile" "retry_count" "3"
    add_conf_entry "$conffile" "retry_timer" "30"
    add_end_conf_entry "$conffile" "interface_id" "\"${iface}\""
    add_conf_string "$conffile" '}'
    chmod 0644 "$conffile"
}
install_attestation_configuration() {
    install -d ${D}${vardir}/attestation/
    local conffile="${D}${vardir}/attestation/attestation.conf"
    # Remove file if it exists to avoid appending
    rm -f "$conffile"
    add_conf_string "$conffile" '{'
    add_conf_entry "$conffile" "port" "8091"
    add_conf_entry "$conffile" "self-signed" "true"
    add_conf_entry "$conffile" "interface_id" "\"${iface}\""
    add_conf_string "$conffile" '    "resources": ['
    add_conf_string "$conffile" '       "/usr/bin/attestationd",'
    add_conf_string "$conffile" '       "/usr/bin/bmc-pairing-manager"'
    add_conf_string "$conffile" '    ]'
    add_conf_string "$conffile" '}'
    chmod 0644 "$conffile"
}


do_install:append() {
#    install_attestation_configuration
    install_bmc_pairing_manager_configuration
}