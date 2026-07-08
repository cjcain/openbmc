# ibm-allow-root-login.inc
#
# Downstream distro feature: ibm-allow-root-login
#
# Enables interactive root login on IBM enterprise (ACF) systems without
# turning off the IBM service-account policy, so root login and
# ibm-service-account-policy can be selected independently.
#
# When "ibm-allow-root-login" is in DISTRO_FEATURES (the df-ibm-allow-root-login
# override is active):
#   - phosphor-user-manager keeps the root-user-mgmt PACKAGECONFIG
#     (built with -Droot_user_mgmt=enabled)
#   - OpenSSH sshd_config_common is set to "PermitRootLogin yes"
#   - the root account is left unlocked in the image (keeps its password)
#
# When the feature is absent:
#   - root-user-mgmt is removed on ibm-enterprise machines
#   - PermitRootLogin stays at the prohibit-password default
#   - the root account is locked (usermod --lock root)
#   - ibm-service-account-policy (admin/service accounts, ibm-acf, sudo,
#     PAM) continues to work
#
# NOTE: this is a DISTRO_FEATURE and is intentionally distinct from the
# Yocto "allow-root-login" IMAGE_FEATURE. The image feature only rewrites
# sshd_config / sshd_config_readonly via ssh_allow_root_login, which is a
# no-op on IBM images because the openssh bbappend renames the config to
# sshd_config_common.

DISTRO_FEATURES += "ibm-allow-root-login"
DISTROOVERRIDES .= ":df-ibm-allow-root-login"