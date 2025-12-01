HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/openbmc/openpower-vpd-parser;nobranch=1;protocol=https"
SRCREV = "a4a75ece25a72dbf42765898bde01dbe55eb73cd"

DEPENDS += "\
    nlohmann-json \
    cli11 \
"
