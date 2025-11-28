SUMMARY = "eCMD"
DESCRIPTION = "eCMD is a hardware access API for POWER Systems"
LICENSE= "Apache-2.0"
LIC_FILES_CHKSUM = "file://${S}/NOTICE;md5=fee220301a2af3faf8f211524b4248ea"

require recipes-bsp/ecmd/ecmd.inc

SRC_URI = "${ECMD_URI}"
SRCREV = "${ECMD_REV}"

inherit python3native
DEPENDS = "zlib python3-distro-native"

S = "${WORKDIR}/git"

export LD="${CXX}"
export SLDFLAGS="${LDFLAGS}"

CXXFLAGS:append = " \
    -DECMD_REMOVE_RING_FUNCTIONS \
    -DECMD_REMOVE_LATCH_FUNCTIONS \
    -DECMD_REMOVE_ARRAY_FUNCTIONS \
    -DECMD_REMOVE_SPY_FUNCTIONS \
    -DECMD_REMOVE_TRACEARRAY_FUNCTIONS \
    -DECMD_REMOVE_JTAG_FUNCTIONS \
    -DECMD_REMOVE_CLOCK_FUNCTIONS \
    -DECMD_REMOVE_REFCLOCK_FUNCTIONS \
    -DECMD_REMOVE_PROCESSOR_FUNCTIONS \
    -DECMD_REMOVE_MPIPL_FUNCTIONS \
    -DECMD_REMOVE_MEMORY_FUNCTIONS \
    -DECMD_REMOVE_BLOCK_FUNCTIONS \
    -DECMD_REMOVE_SP_FUNCTIONS \
    -DECMD_REMOVE_UNITID_FUNCTIONS \
    -DECMD_REMOVE_VPD_FUNCTIONS \
    -DECMD_REMOVE_I2C_FUNCTIONS \
    -DECMD_REMOVE_GPIO_FUNCTIONS \
    -DECMD_REMOVE_POWER_FUNCTIONS \
    -DECMD_REMOVE_ADAL_FUNCTIONS \
    -DECMD_REMOVE_SENSOR_FUNCTIONS \
    -DECMD_REMOVE_PNOR_FUNCTIONS \
    -DECMD_REMOVE_SPI_FUNCTIONS \
    -DCIP_REMOVE_INSTRUCTION_FUNCTIONS \
    -DCIP_REMOVE_VR_FUNCTIONS \
    -DCIP_REMOVE_VSR_FUNCTIONS \
    -DCIP_REMOVE_RW_FUNCTIONS \
    -DCIP_REMOVE_PORE_FUNCTIONS \
"

# use native config.py to build required ecmd extensions
do_configure() {
    cd ${S}

    # Normalize aarch64 → arm for arch flags, preserving indentation
    if ! grep -q 'TARGET_ARCH.startswith("aarch")' config.py; then
        sed -i 's/^\( *\)TARGET_BARCH = TARGET_ARCH\[0:3\]/\1TARGET_BARCH = TARGET_ARCH[0:3]\n\1if TARGET_ARCH.startswith("aarch"):\n\1    TARGET_BARCH = "arm"/' config.py
    fi
    # Now run the usual eCMD config
    ${S}/config.py \
        --without-swig \
        --without-python \
        --without-python3 \
        --without-perl \
        --without-pyecmd \
        --install-path ${D}${prefix} \
        --output-root ${B} \
        --target ${TARGET_ARCH} \
        --extensions "cmd cip" \
        --cxxflags="${CXXFLAGS}"
}

do_generate() {
    cd ${S}/ecmd-core/capi
    make generate
}

do_compile() {
    oe_runmake all
}

do_install() {
    oe_runmake install

    # Ensure all files are owned by root
    chown -R root:root ${D}

    # Install environment setup script in profile.d (system-wide)
    ECMD_ENV_SCRIPT=ecmd-env.sh
    ECMD_ENV_PATH=${datadir}/ecmd

    install -d ${D}${ECMD_ENV_PATH}
    cat > ${D}${ECMD_ENV_PATH}/${ECMD_ENV_SCRIPT} <<'EOF'
#!/bin/sh
export ECMD_EXE=/usr/bin/ecmd
EOF
    chmod 0755 ${D}${ECMD_ENV_PATH}/${ECMD_ENV_SCRIPT}

    # Symlink to /etc/profile.d
    install -d ${D}${sysconfdir}/profile.d
    ln -sf ${ECMD_ENV_PATH}/${ECMD_ENV_SCRIPT} \
           ${D}${sysconfdir}/profile.d/${ECMD_ENV_SCRIPT}

    # Remove old alias scripts to avoid csh/ksh QA issues
    rm -f ${D}${bindir}/ecmdaliases.csh ${D}${bindir}/ecmdaliases.ksh ${D}${bindir}/ecmdaliases.sh

    # Remove unnecessary target scripts or setup files installed by eCMD
    rm -f ${D}${bindir}/target.* ${D}${bindir}/ecmdsetup.pl ${D}${bindir}/ecmdVersion

    # Move installed help, binaries, and libraries to conventional directories
    install -d ${D}${includedir} ${D}${datadir}/${BPN}/help ${D}${libdir} ${D}${bindir}
    mv ${D}${prefix}/help/**  ${D}${datadir}/${BPN}/help || true
    mv ${D}${prefix}/${TARGET_ARCH}/lib/**  ${D}${libdir} || true
    mv ${D}${prefix}/${TARGET_ARCH}/bin/**  ${D}${bindir} || true

    # Remove now-empty directories
    rmdir  ${D}${prefix}/help \
           ${D}${prefix}/${TARGET_ARCH}/lib \
           ${D}${prefix}/${TARGET_ARCH}/bin \
           ${D}${prefix}/${TARGET_ARCH}/perl \
           ${D}${prefix}/${TARGET_ARCH} 2>/dev/null || true
}

FILES:${PN} += "${datadir}/ecmd ${sysconfdir}/profile.d"

# ecmd makefile assumes that dependencies are built from left to right.
PARALLEL_MAKE = ""

# ecmd doesn't have proper library versioning
FILES:${PN}-dev:remove = "${libdir}/lib*.so"
FILES:${PN} += "${libdir}"
FILES:${PN} += "${libdir}/lib*.so"
FILES:${PN} += "${bindir}"
FILES:${PN} += "${bindir}/ecmdaliases.sh"

INSANE_SKIP:${PN} += "buildpaths"
