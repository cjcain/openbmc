FILESEXTRAPATHS:prepend:df-linux-audit := "${THISDIR}/${PN}/audit:"

SRC_URI:append:df-linux-audit = "      \
        file://auditd.conf                 \
        file://rules.d/20-filter-BPF.rules \
"

do_install:append:df-linux-audit () {

  # Install own configuration of auditd
  # controls size of log file and how much to preserve
  install -m 0644 ${UNPACKDIR}/auditd.conf ${D}${sysconfdir}/audit/

  # Install custom rules to support reloading of audit rules in runtime
  install -m 0644 ${UNPACKDIR}/rules.d/20-filter-BPF.rules \
      ${D}${sysconfdir}/audit/rules.d/

  # Add custom rules to default rules
  cat ${UNPACKDIR}/rules.d/20-filter-BPF.rules >> \
      ${D}${sysconfdir}/audit/audit.rules

}

PACKAGE_WRITE_DEPS:auditd:append:df-linux-audit = " ${@bb.utils.contains('DISTRO_FEATURES','systemd','systemd-systemctl-native','',d)}"

pkg_postinst:auditd:append:df-linux-audit () {
    if ${@bb.utils.contains('DISTRO_FEATURES','systemd','true','false',d)}; then
        # Prevent audit events going into the journal log 
        systemctl --root=$D mask systemd-journald-audit.socket
    fi
}

FILES:auditd:append:df-linux-audit = " ${sysconfdir}/audit/*"
