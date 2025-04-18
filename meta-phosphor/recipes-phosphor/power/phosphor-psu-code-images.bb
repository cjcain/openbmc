SUMMARY = "Power Supply firmware images"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

SRC_URI = "git://github.com/ibm-openbmc/device-images;branch=main;protocol=https"

SRCREV = "9351391b67a97c66263e8f1bc8a717a862127223"

FILES:${PN} = "${datadir}/obmc/psu/51DA"
FILES:${PN} += "${datadir}/obmc/psu/51E9"

S = "${WORKDIR}/git"

do_install() {
        install -d ${D}/${datadir}/obmc/psu/51DA
        install -m 0444  ${S}/51DA/51DA.bin ${D}/${datadir}/obmc/psu/51DA/51DA.bin
        install -m 0444  ${S}/51DA/MANIFEST ${D}/${datadir}/obmc/psu/51DA/MANIFEST

        install -d ${D}/${datadir}/obmc/psu/51E9
        install -m 0444  ${S}/51E9/51E9.bin ${D}/${datadir}/obmc/psu/51E9/51E9.bin
        install -m 0444  ${S}/51E9/MANIFEST ${D}/${datadir}/obmc/psu/51E9/MANIFEST
}
