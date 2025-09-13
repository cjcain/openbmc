# Don't create an empty openssh-dev package. That would pull in openssh-sshd
# even it we are only depending on openssh-sftp, which causes conflicts
# with dropbear
ALLOW_EMPTY:${PN}-dev = "0"

PACKAGECONFIG[add-sshd-account-if-needed] = ""
# Add the "sshd" system account if it doesn't already exist.
# Background: The openssh recipe creates the sshd account (as lines in
# /etc/passwd, /etc/shadow, etc.)  This account is used internally by the
# sshd server for privilege separation.
# When is this PACKAGECONFIG needed?  On systems which have a readonly file
# system with a readwrite overlay (such as OpenBMC by default), the readonly
# files (such as /etc/shadow) may be hidden by a readwrite overlay.  The
# overlay is created automatically when a file is changed, for example, when
# updating local accounts, including changing a password.  In this situation,
# any changes made to the readonly files (such as adding the sshd account
# during a firmware update operation) are not visible on the system: the sshd
# account is hidden by the readwrite version of /etc/shadow.  This causes the
# sshd server to fail.
# This PACKAGECONFIG creates a new systemd service which runs once per
# systemd startup.  The script checks if the sshd account exists and creates
# the account as needed.  The useradd parameters are from the openssh recipe.
SYSTEMD_SERVICE:${PN}-sshd += " ${@bb.utils.contains('PACKAGECONFIG','add-sshd-account-if-needed','add-sshd-account-if-needed.service','',d)}"
FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"
SRC_URI += "file://add-sshd-account-if-needed.service \
            file://add-sshd-account-if-needed \
            "

do_install:append() {
    if ${@bb.utils.contains('PACKAGECONFIG','add-sshd-account-if-needed','true','false',d)}; then
        install -c -m 0644 ${UNPACKDIR}/add-sshd-account-if-needed.service ${D}${systemd_system_unitdir}
        install -c -m 0755 ${UNPACKDIR}/add-sshd-account-if-needed ${D}${libexecdir}/${BPN}
    fi
    CONF_FILE="${D}${sysconfdir}/ssh/sshd_config"

    if [ -f "$CONF_FILE" ]; then
        {
            echo ""
            echo "#Exclude weak MACs (SHA1, UMAC-64)"
            echo "MACs -hmac-sha1*,umac-64*"
        } >> "$CONF_FILE"
    fi
}
