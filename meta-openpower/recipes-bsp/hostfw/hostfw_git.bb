HOMEPAGE =  "https://github.ibm.com/open-power/hostfw"

SUMMARY     = "Hardware Procedure Framework"
DESCRIPTION = "Provides infrastructure to run hardware procedures"
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

S = "${WORKDIR}/git"

inherit meson pkgconfig
inherit perlnative
inherit python3native

PR = "r1"
PV = "0.1+git${SRCPV}"

SRCREV_FORMAT = "hostfw"

SRCREV = "ffe71ae27809a3ae83da94b790f4833781d34743"
SRC_URI = "git://git@github.ibm.com/open-power/hostfw;branch=main;name=hostfw;protocol=ssh"

DEPENDS = "libxml-simple-perl-native \
        systemd \
        fmt \
        dtc-native \
        dtc \
        libxml-libxml-perl-native \
        python3-native"
# Override the default configuration step to set the correct subdirectory
do_configure:prepend() {
    cd ${S}/phal
}

# Specify the directory where Meson will configure the build
MESON_SOURCEPATH = "${S}/phal"

# Ensure the meson binary uses the correct build and source paths
MESON_ARGS += "-Dprefix=${prefix}"

EXTRA_OEMESON += "${@bb.utils.contains('MACHINE_FEATURES', 'phal', '-Dphal_enabled=true', '-Dphal_enabled=false', d)}"

EXTRA_OEMESON += "-Dchip=pst"

do_install() {
    # Install everything Meson knows about
    meson install -C ${B} --destdir=${D}
}

# Keep stable package names (hostfw*) and avoid shlib auto-rename 
# since packagegroup-op-apps is allarch.
PACKAGES = "${PN} ${PN}-dev ${PN}-dbg"
FILES:${PN} += "${libdir}/*.so.* ${datadir}/hostfw"
FILES:${PN}-dev += "${includedir} ${libdir}/*.so ${libdir}/pkgconfig"
FILES:${PN}-dbg += "${libdir}/.debug ${bindir}/.debug"

# Prevent automatic renaming and dev package creation for hostfw shared library
SOLIBS = ".so"
FILES_SOLIBSDEV = ""

# Skip QA checks for dev packages
INSANE_SKIP:${PN} += "dev-so"

# we need to remove this, once it is added to op-build jenkins job
FILES_${PN} += "${datadir}/hostfw/simics_PST.dtb"
