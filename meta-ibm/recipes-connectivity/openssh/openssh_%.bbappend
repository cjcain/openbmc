# This line can be removed where there is no longer a direct upgrade path from
# BMCs which did not have the OpenSSH server (fw1110 development and earlier
# systems) to systems which use OpenSSH (fw1110.00 and later).
PACKAGECONFIG:append = " add-sshd-account-if-needed"

# Configure the SSH server (files under /etc/ssh/):
# - Supported authentication methods and supported ciphers.
# - Create sshd_config_common, for shared use with obmc-console.
# - Access controls for port 22 (BMC command shell).
do_install:append() {
  # Configure authentication defaults.  Note that password authentication
  # is via PAM, not directly from sshd.
  sed -i -e 's/^#\(PasswordAuthentication\) yes/\1 no/' \
         -e 's/^\(KbdInteractiveAuthentication\) no/\1 yes/' \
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

  # Create sshd_config for port 22: only allow users who have shellaccess.
  {
    echo '# This is the OpenSSH server configuration for connections to SSH'
    echo '# default port 22 which connects to a BMC command shell.'
    echo '# Use the "common" configuration except only allow users in the'
    echo '# "shellaccess" group (adapted from OpenBMC "ssh" group role).'
    echo '# Only the special service user has this access.'
    echo 'Include sshd_config_common'
    echo 'AllowGroups shellaccess'
  } >> ${D}${sysconfdir}/ssh/sshd_config
}
