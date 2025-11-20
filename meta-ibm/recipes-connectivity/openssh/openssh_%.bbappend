# Compile with linux audit events if df-linux-audit is enabled
PACKAGECONFIG:append:df-linux-audit = " linux-audit"
PACKAGECONFIG[linux-audit] = " --with-audit=linux, , audit, auditd"

# This line can be removed where there is no longer a direct upgrade path from
# BMCs which did not have the OpenSSH server (fw1110 development and earlier
# systems) to systems which use OpenSSH (fw1110.00 and later).
PACKAGECONFIG:append = " add-sshd-account-if-needed"

# Configure the SSH server (files under /etc/ssh/):
# Reference: man sshd_config
# - Supported authentication methods, ciphers, limits.
# - Create sshd_config_common, for shared use with obmc-console.
# - Access controls for port 22 (BMC command shell).
# - Idle timeout for port 22.
# - (See also SSH/console connections configured by obmc-console.)
# Configure maximum connections in the sshd systemd socket.
do_install:append() {
  # Configure authentication defaults.  Use Linux-PAM via OpenSSH
  # KbdInteractiveAuthentication, not OpenSSH PasswordAuthentication.
  sed -i -e 's/^#PasswordAuthentication yes/PasswordAuthentication no/' \
         -e 's/^KbdInteractiveAuthentication no/KbdInteractiveAuthentication yes/' \
         -e 's/^#MaxStartups 10:30:100/MaxStartups 10/' \
         ${D}${sysconfdir}/ssh/sshd_config \
         || bberror "Error tweaking sshd_config"

  {
    echo
    echo "# Remove ChaCha20-Poly1305 because it is not evaluated by NIST."
    echo "Ciphers -chacha20-poly1305@openssh.com"
  } >> ${D}${sysconfdir}/ssh/sshd_config

  # Rename sshd_config to sshd_config_common.  The common portion is used for
  # configuring access via both command shell and obmc-console-ssh.
  mv ${D}${sysconfdir}/ssh/sshd_config ${D}${sysconfdir}/ssh/sshd_config_common

  # Re-create sshd_config.  This is used only for for port 22.
  # This Includes the sshd_config_common file created above.
  # Only allow users who have shellaccess.
  {
    echo '# This is the OpenSSH server configuration for connections to SSH'
    echo '# default port 22 which connects to a BMC command shell.'
    echo '# Use the "common" configuration except:'
    echo '# 1. Only allow users in the "shellaccess" group (adapted from'
    echo '#    OpenBMC "ssh" group role).  Only the special service user has'
    echo '#    this access.'
    echo '# 2. Configure idle timeout.  Per sshd_config docs, channel name *'
    echo '#    affects all channels.'
    echo 'Include sshd_config_common'
    echo 'AllowGroups shellaccess'
    echo 'ChannelTimeout *=60m'
  } > ${D}${sysconfdir}/ssh/sshd_config

  # Change the systemd sshd.socket unit file, [Socket] section, to allow a
  # maximum of 10 connections.  This only controls port 22.
  sed -i -e '/^\[Socket\]/aMaxConnections=10' \
      ${D}${systemd_system_unitdir}/sshd.socket
}

do_install:append:rainiest() {
   sed -i -e 's/^#PermitRootLogin prohibit-password/PermitRootLogin yes/' \
         ${D}${sysconfdir}/ssh/sshd_config_common \
         || bberror "Error tweaking sshd_config to allow root login"
}
do_install:append:ibm-evb-ast2700() {
   sed -i -e 's/^#PermitRootLogin prohibit-password/PermitRootLogin yes/' \
         ${D}${sysconfdir}/ssh/sshd_config_common \
         || bberror "Error tweaking sshd_config to allow root login"
}
do_install:append:huygens() {
   sed -i -e 's/^#PermitRootLogin prohibit-password/PermitRootLogin yes/' \
         ${D}${sysconfdir}/ssh/sshd_config_common \
         || bberror "Error tweaking sshd_config to allow root login"
}
