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

S = "${WORKDIR}/git"

inherit pkgconfig meson systemd phal

SYSTEMD_SERVICE:${PN} = "\
    ${@bb.utils.contains('MACHINE_FEATURES','phal-next','','attn_handler.service',d)}"

DEPENDS = "boost libgpiod phosphor-logging sdbusplus openpower-libhei \
           nlohmann-json valijson fmt"

# When phal-next is selected, dont include pdbg
DEPENDS += "${@bb.utils.contains('MACHINE_FEATURES', \
                                  'phal-next', \
                                  'hostfw', \
                                  'pdbg', d)}"

# This is required so that libhei is installed with the chip data files.
RDEPENDS:${PN} += "openpower-libhei"

# Conditionally pull in PHAL APIs, if available.
PACKAGECONFIG[phal] = "-Dphal_backend=legacy,, ipl pdata"

EXTRA_OEMESON += "-Dsystem_config=p12"

# Don't build CI tests
EXTRA_OEMESON += "-Dtests=disabled"

EXTRA_OEMESON += "-Dop_dump_obj_path=/xyz/openbmc_project/dump/system"

# Install attn handler service only if the machine is not phal-next
pkg_postinst:${PN}() {
    if ${@bb.utils.contains('MACHINE_FEATURES','phal-next','false','true',d)}; then
        mkdir -p $D$systemd_system_unitdir/obmc-host-startmin@0.target.wants
        LINK="$D$systemd_system_unitdir/obmc-host-startmin@0.target.wants/attn_handler.service"
        TARGET="../attn_handler.service"
        ln -s $TARGET $LINK
    fi
}

pkg_prerm:${PN}() {
    if ${@bb.utils.contains('MACHINE_FEATURES','phal-next','false','true',d)}; then
        LINK="$D$systemd_system_unitdir/obmc-host-startmin@0.target.wants/attn_handler.service"
        rm -f $LINK
    fi
}
