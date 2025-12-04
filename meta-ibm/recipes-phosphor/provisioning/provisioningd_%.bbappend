inherit obmc-phosphor-systemd meson

PACKAGECONFIG:append = " attestation-config"
vardir = "/var"
install_provision_configuration() {
    install -d ${D}${vardir}/provisioning/
    install -m 0644 ${S}/conf/provisioning.conf ${D}${vardir}/provisioning/provisioning.conf
}
install_attestation_configuration() {
    install -d ${D}${vardir}/attestation/
    install -m 0644 ${S}/subdir/attestationd/conf/attestation.conf ${D}${vardir}/attestation/attestation.conf
}


do_install:append() {
    install_attestation_configuration
    install_provision_configuration
}
