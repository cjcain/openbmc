HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/ibm-openbmc/openpower-vpd-parser;branch=1120;protocol=https"
SRCREV = "92f2952cdf8c59689243f2d8b8c89189a75e6f6f"
DEPENDS += "\
    nlohmann-json \
    cli11 \
"
