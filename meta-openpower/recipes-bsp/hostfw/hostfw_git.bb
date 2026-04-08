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

SRCREV = "827af1f0eda0e2b93c57eeec0484efe5a9cc899b"
SRC_URI = "git://git@github.ibm.com/open-power/hostfw;branch=main;name=hostfw;protocol=ssh"

DEPENDS = "libxml-simple-perl-native \
        systemd \
        fmt \
        dtc-native \
        dtc \
        libxml-libxml-perl-native \
        python3-native \
        python3-networkx-native \
        python3-jinja2-native \
        nlohmann-json"

# Include the dependent env variable and directory used by attrtool for hwp generation
export HOSTFW_ROOT = "${S}"
export PYTHONPATH += ":${S}/ekb/public/common/generic/tools/sbe_tools/targeting"

# Override the default configuration step to set the correct subdirectory
do_configure:prepend() {
    cd ${S}/phal
}

# Specify the directory where Meson will configure the build
MESON_SOURCEPATH = "${S}/phal"

# Ensure the meson binary uses the correct build and source paths
MESON_ARGS += "-Dprefix=${prefix}"

EXTRA_OEMESON += "${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', '-Dphal_next_enabled=true', '-Dphal_next_enabled=false', d)}"

EXTRA_OEMESON += "-Dchip=pst -Dguard_prsv_path=/var/lib/phosphor-software-manager/hostfw/running/GUARD"

do_install() {
    # Install everything Meson knows about
    meson install -C ${B} --destdir=${D}
}

# Prevent debian.bbclass from renaming packages based on shared library detection
DEBIAN_NOAUTONAME:${PN} = "1"
DEBIAN_NOAUTONAME:${PN}-dev = "1"
DEBIAN_NOAUTONAME:${PN}-dbg = "1"

# we need to remove this, once it is added to op-build jenkins job
FILES_${PN} += "${datadir}/hostfw/simics_PST.dtb"
