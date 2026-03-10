HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/openbmc/openpower-vpd-parser;nobranch=1;protocol=https"
SRCREV = "56a62a0f4ba566e5b3e70cf6fcd4da65857d6bf8"

DEPENDS += "\
    nlohmann-json \
    cli11 \
"
