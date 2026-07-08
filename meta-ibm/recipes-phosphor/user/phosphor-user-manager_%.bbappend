FILESEXTRAPATHS:prepend := "${THISDIR}/user:"

inherit obmc-phosphor-systemd

RDEPENDS:${PN} += "bash"

# root-user-mgmt is a build-time meson option (-Droot_user_mgmt=enabled/disabled),
# so it must be driven by a distro feature, not an image feature. It is already
# in the upstream default PACKAGECONFIG (?=). On IBM enterprise (ACF) machines,
# keep it only when the ibm-allow-root-login distro feature is set; otherwise remove
# it so phosphor-user-manager is built with root user management disabled.
PACKAGECONFIG:remove:ibm-enterprise = "${@bb.utils.contains('DISTRO_FEATURES', 'ibm-allow-root-login', '', 'root-user-mgmt', d)}"

SRC_URI += " file://update_admin_account.sh"
SYSTEMD_SERVICE:${PN}:append = " update_admin_account.service"

do_install:append() {
  install -m 0755 ${UNPACKDIR}/update_admin_account.sh ${D}${bindir}/update_admin_account.sh
}


