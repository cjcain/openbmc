FILESEXTRAPATHS:prepend:rainiest := "${THISDIR}/${PN}:"

SRC_URI:append:rainiest = "\
    file://0001-rainiest-don-t-reboot-on-dts-mismatch.patch \
"

# Utilize the same no-reboot patch for our rbmc-prototype
FILESEXTRAPATHS:prepend:rbmc-prototype := "${THISDIR}/${PN}:"

SRC_URI:append:rbmc-prototype = "\
    file://0001-rainiest-don-t-reboot-on-dts-mismatch.patch \
"