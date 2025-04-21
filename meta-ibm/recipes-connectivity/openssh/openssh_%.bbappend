# This line can be removed where there is no longer a direct upgrade path from
# BMCs which did not have the OpenSSH server (fw1110 development and earlier
# systems) to systems which use OpenSSH (fw1110.00 and later).
PACKAGECONFIG:append = " add-sshd-account-if-needed"

# Configure the SSH server (files under /etc/ssh/):
# - Supported authentication methods, ciphers, limits.
# - Create sshd_config_common, for shared use with obmc-console.
# - Access controls for port 22 (BMC command shell).
# Configure maximum connections in the sshd systemd socket.
do_install:append() {
  # Configure authentication defaults.  Note that password authentication
  # is via PAM, not directly from sshd.
  sed -i -e 's/^#PasswordAuthentication yes/PasswordAuthentication no/' \
         -e 's/^KbdInteractiveAuthentication no/KbdInteractiveAuthentication yes/' \
         -e 's/^#MaxStartups 10:30:100/MaxStartups 10/' \
         ${D}${sysconfdir}/ssh/sshd_config \
         || bberror "Error tweaking sshd_config"

  # Configure supported ciphers
  {
    echo
    echo "# Remove ChaCha20-Poly1305 because it is not evaluated by NIST."
    echo "Ciphers -chacha20-poly1305@openssh.com"
  } >> ${D}${sysconfdir}/ssh/sshd_config

  # Rename sshd_config to sshd_config_common.  The common portion is used for
  # configuring access via both command shell and obmc-console-ssh.
  mv ${D}${sysconfdir}/ssh/sshd_config ${D}${sysconfdir}/ssh/sshd_config_common

  # Re-create sshd_config.  This is used only for for port 22.
  # This Include's the sshd_config_common file created above.
  # Only allow users who have shellaccess.
  {
    echo '# This is the OpenSSH server configuration for connections to SSH'
    echo '# default port 22 which connects to a BMC command shell.'
    echo '# Use the "common" configuration except only allow users in the'
    echo '# "shellaccess" group (adapted from OpenBMC "ssh" group role).'
    echo '# Only the special service user has this access.'
    echo 'Include sshd_config_common'
    echo 'AllowGroups shellaccess'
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
