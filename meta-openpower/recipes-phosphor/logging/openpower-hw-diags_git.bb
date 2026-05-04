SUMMARY = "Hardware Diagnostics for POWER Systems"

DESCRIPTION = \
    "In the event of a system fatal error reported by the internal system \
    hardware (processor chips, memory chips, I/O chips, system memory, etc.), \
    POWER Systems have the ability to diagnose the root cause of the failure \
    and perform any service action needed to avoid repeated system failures."

HOMEPAGE = "https://github.com/openbmc/openpower-hw-diags"

LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://LICENSE;md5=86d3f3a95c324c9479bd8986968f4327"

PR = "r1"
PV = "0.1+git${SRCPV}"

SRC_URI = "git://git@github.ibm.com/openbmc/openpower-hw-diags;nobranch=1;protocol=ssh"
SRCREV = "37b816585d4d9a057f72e9810282e369fd9a3f55"

# These require a P10/P11 version of hw-diags.
SRC_URI:rbmc-prototype = "git://github.com/openbmc/openpower-hw-diags;nobranch=1;protocol=https"
SRCREV:rbmc-prototype = "8bf048390b1bb92f7dafa35f17630022750a0fa1"
SRC_URI:skiboards = "git://github.com/openbmc/openpower-hw-diags;nobranch=1;protocol=https"
SRCREV:skiboards = "8bf048390b1bb92f7dafa35f17630022750a0fa1"

S = "${WORKDIR}/git"

inherit pkgconfig meson systemd

SYSTEMD_SERVICE:${PN} = "attn_handler.service"

DEPENDS = "boost libgpiod phosphor-logging sdbusplus openpower-libhei \
           nlohmann-json valijson fmt"

# This is required so that libhei is installed with the chip data files.
RDEPENDS:${PN} += "openpower-libhei"

# Conditionally pull in phal APIs, if available.
# Required for 'rbmc-prototype'.
PACKAGECONFIG ??= "${@bb.utils.filter('MACHINE_FEATURES', 'phal', d)}"
PACKAGECONFIG[phal] = "-Dphal=enabled, -Dphal=disabled, pdbg ipl pdata,"

# Conditionally pull in phal-next APIs, if available.
# Required for P12 machines.
PACKAGECONFIG ??= "${@bb.utils.filter('MACHINE_FEATURES', 'phal-next', d)}"
PACKAGECONFIG[phal-next] = "-Dphal_backend=next, , phal-hostfw,"

# Don't build CI tests
EXTRA_OEMESON += "-Dtests=disabled"

EXTRA_OEMESON += "-Dop_dump_obj_path=/xyz/openbmc_project/dump/system"

# Install attn handler service
pkg_postinst:${PN}() {
    mkdir -p $D$systemd_system_unitdir/obmc-host-startmin@0.target.wants
    LINK="$D$systemd_system_unitdir/obmc-host-startmin@0.target.wants/attn_handler.service"
    TARGET="../attn_handler.service"
    ln -s $TARGET $LINK
}

pkg_prerm:${PN}() {
    LINK="$D$systemd_system_unitdir/obmc-host-startmin@0.target.wants/attn_handler.service"
    rm -f $LINK
}
