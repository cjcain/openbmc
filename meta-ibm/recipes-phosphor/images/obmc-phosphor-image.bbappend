OBMC_IMAGE_EXTRA_INSTALL:append:ibm-ac-server = " mboxd max31785-msl phosphor-msl-verify liberation-fonts uart-render-controller first-boot-set-hostname"
OBMC_IMAGE_EXTRA_INSTALL:remove:witherspoon-tacoma = " liberation-fonts uart-render-controller"
OBMC_IMAGE_EXTRA_INSTALL:append:ibm-enterprise = " mboxd ibmtpm2tss"
# mboxd has been replaced on pstbmc based systems
OBMC_IMAGE_EXTRA_INSTALL:remove:pstbmc = " mboxd"
OBMC_IMAGE_EXTRA_INSTALL:append:df-chrony = " chrony"
OBMC_IMAGE_EXTRA_INSTALL:append:ibm-enterprise = " phosphor-ecc"
OBMC_IMAGE_EXTRA_INSTALL:remove:skiboards = " mboxd"

IMAGE_FEATURES:append = " obmc-dbus-monitor"

# remove so things fit in available flash space
IMAGE_FEATURES:remove:witherspoon = "obmc-user-mgmt-ldap"
IMAGE_FEATURES:remove:witherspoon = "obmc-telemetry"

IMAGE_FEATURES:remove = " ssh-server-dropbear"
IMAGE_FEATURES:append = " ssh-server-openssh"
IMAGE_INSTALL:append:aspeed-g7 = " pciutils"

IMAGE_INSTALL:append:df-linux-audit = " phosphor-auditlog"
IMAGE_INSTALL:append:huygens = " linux-firmware-pci2fsi"
IMAGE_INSTALL:append:rbmc-prototype = " linux-firmware-pci2fsi"

# Optionally configure IBM service accounts
#
# To configure your distro, add the following line to its config:
#     DISTRO_FEATURES += "ibm-service-account-policy"
#
# The service account policy is as follows:
#   root - The root account remains present.  It is needed for internal
#     accounting purposes.  Root login is disabled by default, but can be
#     enabled independently of this policy via the ibm-allow-root-login distro
#     feature (see conf/distro/include/ibm-allow-root-login.inc).
#   admin - Provides administrative control over the BMC.  The role is
#     SystemAdministrator.  Admin users have access to interfaces including:
#     Redfish, REST APIs, Web.  No access to the BMC via: the BMC's physical
#     console, SSH to the BMC's command line.
#     IPMI access is not granted by default, but admins can authorize
#     themselves and enable the IPMI service.
#     The admin has access to the host console: ssh -p2200 admin@${bmc}.
#     The admin account does not have a home directory.
#   service - Provides IBM service and support representatives (SSRs, formerly
#     known as customer engineers or CEs) access to the BMC.  The role is
#     OemIBMServiceAgent.  The service user has full admin access, plus access
#     to BMC interfaces intended only to service the BMC and host, including
#     SSH access to the BMC's command line.
#     The service account is not authorized to IPMI because of the inherent
#     security weakness in the IPMI spec and also because the IPMI
#     implementation was not enhanced to use the ACF support.

# Override defaults from meta-phosphor/conf/distro/include/phosphor-defaults.inc

# The password hash used here is the traditional 0penBmc password.

# Add groups "wheel" and "shellaccess" (before adding to accounts).
IBM_EXTRA_USERS_PARAMS += " \
  groupadd wheel; \
  groupadd shellaccess; \
  groupadd hostconsole; \
  groupadd hypervisorconsole; \
  groupadd priv-oemibmserviceagent; \
  "

# Configure the root account. Root keeps its password and shellaccess group
# membership so that, when permitted, it can log in over port 22.  The account
# is locked only when the ibm-allow-root-login distro feature is not set; when 
# the feature is set the lock is omitted so root login works alongside the IBM
# service-account policy.
IBM_EXTRA_USERS_PARAMS += " \
  usermod -p '\$6\$UGMqyqdG\$GqTb3tXPFx9AJlzTw/8X5RoW2Z.100dT.acuk8AFJfNQYr.ZRL8itMIgLqsdq46RNHgiv78XayOSl.IbR4DFU.' root; \
  usermod --groups priv-oemibmserviceagent,hypervisorconsole,hostconsole,shellaccess,redfish,web,root root; \
  ${@bb.utils.contains('DISTRO_FEATURES', 'ibm-allow-root-login', '', 'usermod --lock root;', d)} \
  "

# Add the "admin" account.
IBM_EXTRA_USERS_PARAMS += " \
  useradd --groups hostconsole,priv-admin,redfish,web -s /bin/sh admin; \
  usermod -p '\$6\$kkSXteT7FmlZdKMQ\$e4w/O1sXkPwi9Pzu2ZjKq/l2wZm4JScj7bsVvuPzb6aA6creBixr/7pl0GDWQLpt4nklSNbij8Yttr7esIlfQ0' admin; \
  passwd-expire admin; \
  "

# Add the "service" account.
IBM_EXTRA_USERS_PARAMS += " \
  useradd --groups priv-oemibmserviceagent,hostconsole,hypervisorconsole,redfish,web,wheel,shellaccess service; \
  "

# This is recipe specific to ensure it takes effect.
EXTRA_USERS_PARAMS:pn-obmc-phosphor-image += "${@bb.utils.contains('DISTRO_FEATURES', 'ibm-service-account-policy', "${IBM_EXTRA_USERS_PARAMS}", '', d)}"

# The service account needs sudo.
IMAGE_INSTALL:append = " ${@bb.utils.contains('DISTRO_FEATURES', 'ibm-service-account-policy', 'sudo', '', d)}"
IMAGE_INSTALL:append = " ${@bb.utils.contains('DISTRO_FEATURES', 'ibm-service-account-policy', 'ibm-acf', '', d)}"
