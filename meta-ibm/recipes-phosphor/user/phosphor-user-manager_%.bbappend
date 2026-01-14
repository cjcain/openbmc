FILESEXTRAPATHS:prepend := "${THISDIR}/user:"

inherit obmc-phosphor-systemd

RDEPENDS:${PN} += "bash"

PACKAGECONFIG:remove:ibm-enterprise = "root-user-mgmt"

# Rainiest machine is a downstream-only prototype machine. Utilize root
# login for simplicity. It inherits from p10bmc so need to add this
# back specifically for rainiest
PACKAGECONFIG:append:rainiest = " root-user-mgmt"
PACKAGECONFIG:append:ibm-evb-ast2700 = " root-user-mgmt"

# Temporarily allow root login with huygens until ACF works
PACKAGECONFIG:append:huygens = " root-user-mgmt"

SRC_URI += " file://update_admin_account.sh"
SYSTEMD_SERVICE:${PN}:append = " update_admin_account.service"

do_install:append() {
  install -m 0755 ${UNPACKDIR}/update_admin_account.sh ${D}${bindir}/update_admin_account.sh
}


