#LLDP privilege separtion requires new lldpd user created
#In OpenBMC all deamons run with root privilege,
#There is no use-case for enabling privilege separtion option
#This additional lldpd user may cause other security concerns
#Unless new lldpd user login disabled, so disbling privilege separtion
#This is to disable lldpd privilege separtion
EXTRA_OECONF += " --disable-privsep"

#LLDP factory reset default configuration
install_lldpd_configuration() {
    echo 'DAEMON_ARGS="-dd"' >> ${D}${sysconfdir}/default/lldpd
    echo "configure system description BMC" >> ${D}${sysconfdir}/lldpd.conf
    echo "configure ports eth0 lldp status disabled" >> ${D}${sysconfdir}/lldpd.conf
    echo "configure ports eth1 lldp status disabled" >> ${D}${sysconfdir}/lldpd.conf
}

do_install:append:p10bmc() {
      install_lldpd_configuration
}
