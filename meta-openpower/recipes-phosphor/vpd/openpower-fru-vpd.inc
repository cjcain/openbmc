HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/ibm-openbmc/openpower-vpd-parser;branch=1120;protocol=https"
SRCREV = "0b3c3a9be10d176e7e978b42fcf6401d99ee2b25"

SRC_URI:rbmc-prototype = "git://git@github.com/openbmc/openpower-vpd-parser;nobranch=1;protocol=ssh"
SRCREV:rbmc-prototype = "17ddfb53f1a30ec82e8eb6ec171d5b5d00212406"

DEPENDS += "\
    nlohmann-json \
    cli11 \
"
