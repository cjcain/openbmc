HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/ibm-openbmc/openpower-vpd-parser;branch=1120;protocol=https"
SRCREV = "697c437de1e2a55eec549429294c091e01a000a5"
DEPENDS += "\
    nlohmann-json \
    cli11 \
"
