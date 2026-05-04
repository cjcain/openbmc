FILESEXTRAPATHS:prepend := "${THISDIR}/:"

SRC_URI += "file://mmcalwayspersistlist"
SRC_URI += "file://mmcpersistlist"

# Install the mmcpersistlist file into the root of initramfs
do_install:append() {
    install -m 0644 "${UNPACKDIR}/mmcalwayspersistlist" "${D}/mmcalwayspersistlist"
    install -m 0644 "${UNPACKDIR}/mmcpersistlist" "${D}/mmcpersistlist"
}

FILES:${PN} += " /mmcpersistlist /mmcalwayspersistlist"
