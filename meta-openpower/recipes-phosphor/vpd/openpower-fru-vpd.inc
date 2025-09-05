HOMEPAGE = "https://github.com/openbmc/openpower-vpd-parser"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"
SRC_URI += "git://github.com/ibm-openbmc/openpower-vpd-parser;branch=1120;protocol=https"
SRCREV = "1eaa662434d8c499324a257f91112efd22769246"
DEPENDS += "\
    nlohmann-json \
    cli11 \
"
