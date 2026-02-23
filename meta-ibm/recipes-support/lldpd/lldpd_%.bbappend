#LLDP privilege separtion requires new lldpd user created
#In OpenBMC all deamons run with root privilege,
#There is no use-case for enabling privilege separtion option
#This additional lldpd user may cause other security concerns
#Unless new lldpd user login disabled, so disbling privilege separtion
#This is to disable lldpd privilege separtion
EXTRA_OECONF += " --disable-privsep"

install_lldpd_configuration() {
    echo 'DAEMON_ARGS="-dd"' > ${D}${sysconfdir}/default/lldpd

    cat > ${D}${sysconfdir}/lldpd.conf <<'EOF'
configure system description BMC
configure system ip management pattern eth*
configure lldp portidsubtype ifname
EOF

    case "${MACHINE}" in
        p10bmc)
            cat >> ${D}${sysconfdir}/lldpd.conf <<'EOF'
configure ports eth0 lldp status disabled
configure ports eth1 lldp status disabled
EOF
            ;;
        skiboards)
            cat >> ${D}${sysconfdir}/lldpd.conf <<'EOF'
configure ports eth0 lldp status disabled
configure ports eth1 lldp status rx-and-tx
EOF
            ;;
        rbmc-prototype|huygens)
            cat >> ${D}${sysconfdir}/lldpd.conf <<'EOF'
configure ports eth0 lldp status disabled
configure ports eth1 lldp status disabled
configure ports eth2 lldp status rx-and-tx
EOF
            ;;
        *)
            bbwarn "No LLDP port config defined for MACHINE=${MACHINE}"
            ;;
    esac
}

do_install:append() {
    install_lldpd_configuration
}
