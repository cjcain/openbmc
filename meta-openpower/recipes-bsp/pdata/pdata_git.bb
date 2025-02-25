HOMEPAGE =  "https://github.com/open-power/pdata/"

SUMMARY     = "POWER Host data management"
DESCRIPTION = "Devicetree based POWER host data management"
PR = "r1"
PV = "1.0+git${SRCPV}"
LICENSE     = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=3b83ef96387f14655fc854ddc3c6bd57"

S = "${WORKDIR}/git"

inherit autotools \
        perlnative

SRC_URI = "git://git@github.ibm.com/open-power/pdata;branch="main-pst";protocol=ssh"
SRCREV = "67b385a1c32f588eaf2b56f2b0d5e6fd604acbc1"

DEPENDS = "pdbg \
           libxml-simple-perl-native \
           libxml-libxml-perl-native \
           ekb-native \
           autoconf-archive \
           dtc-native"

PDATA_CONFARG = "CHIP=p10"
EXTRA_OECONF = "--enable-gen_attrsinfo ${PDATA_CONFARG}"

EXTRA_OEMAKE = "EKB=${STAGING_DATADIR_NATIVE}/ekb/"

do_compile() {
    autotools_do_compile

    # Run custom script after compilation
    chmod +x ${S}/create_pst_fake_dtb.sh
    ${S}/create_pst_fake_dtb.sh pst_fake
}

do_install() {
    oe_runmake install DESTDIR=${D}
    install -d ${D}${datadir}/pdata

    # Install the device tree output of the script to /usr/share/pdata/
    install -m 0755 ${S}/pst_fake.dtb ${S}/pst_fake.dts ${D}${datadir}/pdata/
}

FILES_${PN} += "${datadir}/pdata/pst_fake.dtb"
FILES_${PN} += "${datadir}/pdata/pst_fake.dts"
