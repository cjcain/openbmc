PROVIDES += "ibm-acf"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=e3fc50a88d0a364313df4b21ef20c29e"

SRC_URI = "git://github.com/ibm-openbmc/ibm-acf;nobranch=1;protocol=https"
SRCREV = "9272d59765c3f6e27cfbf62d24cd6d78f9e61c59"

inherit meson pkgconfig
#JSMN download required
MESONOPTS:remove = " --wrap-mode nodownload "

S = "${WORKDIR}/git"

DEPENDS = " \
    openssl \
    libpam \
    sdbusplus \
    json-c \
    jsmn \
"

# Under the covers, the ACF function requires the IPMI PAM modules
RRECOMMENDS:${PN} = "pam-ipmi"

do_install:append(){
    install -d ${D}/${sysconfdir}/acf
    install -d ${D}/${servicedir}/ibm-acf
    install -m 755 ${S}/subprojects/ce-login/p11-celogin-lab-pub.der \
                   ${D}/${servicedir}/ibm-acf/ibmacf-dev.key
    install -m 755 ${S}/subprojects/ce-login/p11-celogin-prod-pub.der \
                   ${D}/${servicedir}/ibm-acf/ibmacf-prod.key
    install -m 755 ${S}/subprojects/ce-login/p11-celogin-prod-backup1-pub.der \
                   ${D}/${servicedir}/ibm-acf/ibmacf-prod-backup.key
    install -m 755 ${S}/subprojects/ce-login/p11-celogin-prod-backup2-pub.der \
                   ${D}/${servicedir}/ibm-acf/ibmacf-prod-backup2.key
}


FILES:${PN} += " ${base_libdir}/security/* \
                 ${servicedir}/ibm-acf/* "
