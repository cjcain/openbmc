FILESEXTRAPATHS:prepend:rainiest := "${THISDIR}/${PN}:"

SRC_URI:append:rainiest = "\
    file://0001-rainiest-don-t-reboot-on-dts-mismatch.patch \
"
