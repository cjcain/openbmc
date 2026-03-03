FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:remove:df-openpower = "file://${BPN}.conf"
SRC_URI:append:df-openpower = " file://server.ttyVUART0.conf"
SRC_URI:remove:ast2700_bootmcu = "file://server.ttyVUART0.conf"
SRC_URI:append:mf-redundant-bmc = " file://obmc-console-server-start-pre.conf"
SRC_URI:append:mf-redundant-bmc = " file://obmc-console-prep-log-name"

RDEPENDS:${PN} += "bash"

install_concurrent_console_config() {
        # Install configuration for the servers and clients. Keep commandline
        # compatibility with previous configurations by defaulting to not
        # specifying a console-id for VUART0/2200
        install -m 0755 -d ${D}${sysconfdir}/${BPN}

        # Remove the default client configuration as we don't to define a
        # console-id for the 2200 console
        rm -f ${D}${sysconfdir}/${BPN}/client.2200.conf

        # However, now link to /dev/null as a way of not specifying a
        # console-id while having a configuration file present. We need to
        # provide a configuration path to meet the requirements of the packaged
        # unit file.
        ln -sr ${D}/dev/null ${D}${sysconfdir}/${BPN}/client.2200.conf

        # We need to populate console-id for remaining consoles
        install -m 0644 ${UNPACKDIR}/client.2201.conf ${D}${sysconfdir}/${BPN}/

        # Install configuration for remaining servers - the base recipe
        # installs the configuration for the first.
        install -m 0644 ${UNPACKDIR}/server.ttyVUART1.conf ${D}${sysconfdir}/${BPN}/

        # Uninstall dropbear config files and install OpenSSH config.
        # This is a temporary until the community finds a better solution.
        rm -f ${D}${sysconfdir}/${BPN}/dropbear.env
        # Use the openssh version of the service file (overwrite the dropbear version).
        cp ${UNPACKDIR}/openssh/obmc-console-ssh@.service ${D}${systemd_unitdir}/system/obmc-console-ssh@.service
        # Install the sshd config files used by obmc-console-ssh@.service.
        # Note these require ${D}${sysconfdir}/ssh/sshd_config_common.
        install -m 644 ${UNPACKDIR}/openssh/sshd.2200.conf ${D}${sysconfdir}/${BPN}/
        install -m 644 ${UNPACKDIR}/openssh/sshd.2201.conf ${D}${sysconfdir}/${BPN}/
        # Configure the systemd sockets to accept max 10 conections.
        sed -i -e '/^\[Socket\]/aMaxConnections=10' \
            ${D}${systemd_system_unitdir}/obmc-console@.socket
}

do_install:append:mf-redundant-bmc() {
        # patch the obmc-console server service
        override_dir=${D}${systemd_system_unitdir}/obmc-console@.service.d
        install -d ${override_dir}
        install -m 0644 ${UNPACKDIR}/obmc-console-server-start-pre.conf \
                ${override_dir}/obmc-console-server-start-pre.conf

        # Added script to insert bmc position in the log file name
        install -d ${D}${libexecdir}
        install -m 0755 ${UNPACKDIR}/obmc-console-prep-log-name ${D}${libexecdir}/
}

SRC_URI:append:ibm-enterprise = " file://client.2201.conf"
SRC_URI:append:ibm-enterprise = " file://server.ttyVUART1.conf"
SRC_URI:append:ibm-enterprise = " file://0001-console-server-Fix-tty-paths-with-Linux-6.12.patch"
SRC_URI:append:ibm-enterprise = " file://openssh"

REGISTERED_SERVICES:${PN}:append:ibm-enterprise = " obmc_console_hypervisor:tcp:2201:"

SYSTEMD_SERVICE:${PN}:append:ibm-enterprise = " obmc-console-ssh@2200.service \
		obmc-console-ssh@2201.service \
                "
SYSTEMD_SERVICE:${PN}:remove:ibm-enterprise = "obmc-console-ssh.socket"

FILES:${PN}:remove:ibm-enterprise = "${systemd_system_unitdir}/obmc-console-ssh@.service.d/use-socket.conf"

PACKAGECONFIG:append:ibm-enterprise = " concurrent-servers"

do_install:append:ibm-enterprise() {
        install_concurrent_console_config
}

SRC_URI:append:witherspoon-tacoma = " file://client.2201.conf"
SRC_URI:append:witherspoon-tacoma = " file://server.ttyVUART1.conf"

REGISTERED_SERVICES:${PN}:append:witherspoon-tacoma = " obmc_console_hypervisor:tcp:2201:"

SYSTEMD_SERVICE:${PN}:append:witherspoon-tacoma = " obmc-console-ssh@2200.service \
		obmc-console-ssh@2201.service \
                "
SYSTEMD_SERVICE:${PN}:remove:witherspoon-tacoma = "obmc-console-ssh.socket"

FILES:${PN}:remove:witherspoon-tacoma = "${systemd_system_unitdir}/obmc-console-ssh@.service.d/use-socket.conf"

EXTRA_OECONF:append:witherspoon-tacoma = " --enable-concurrent-servers"

do_install:append:witherspoon-tacoma() {
        install_concurrent_console_config
}

SRC_URI:append:sbp1 = " file://server.ttyVUART0.conf"
SRC_URI:append:system1 = " file://server.ttyVUART0.conf"
