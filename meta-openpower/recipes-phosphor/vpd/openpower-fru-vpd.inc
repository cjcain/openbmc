HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/ibm-openbmc/openpower-vpd-parser;branch=1120;protocol=https"
SRCREV = "4abf6c69f5a71b075218c90c05b1f5507bb06a8d"
DEPENDS += "\
    nlohmann-json \
    cli11 \
"
