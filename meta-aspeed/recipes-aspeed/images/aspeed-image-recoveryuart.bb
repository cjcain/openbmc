DESCRIPTION = "Generate recovery image via UART for ASPEED BMC SoCs"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${UNPACKDIR}/gen_uart_booting_image.py;md5=1d7388e5db532b8c6a0d4f8b90aa2d0e"

PACKAGE_ARCH = "${MACHINE_ARCH}"

PR = "r0"

RDEPENDS:${PN} += "python3-core"

do_patch[noexec] = "1"
do_configure[noexec] = "1"
do_compile[noexec] = "1"
do_install[noexec] = "1"

inherit deploy

# Image composition
SRC_URI = "file://gen_uart_booting_image.py"
SPL_IMAGE ?= "u-boot-spl.bin"
RECOVERY_SOURCE_IMAGE ?= "recovery_source.bin"
RECOVERY_OUTPUT_IMAGE ?=  "recovery_${SPL_IMAGE}"

OUTPUT_IMAGE_DIR ?= "${S}/output"
SOURCE_IMAGE_DIR ?= "${S}/source"

do_deploy () {
    if [ "${SOC_FAMILY}" = "aspeed-g7" ]; then
        if [ -z ${BOOTMCU_FW_BINARY} ]; then
            bbfatal "Boot from UART mode only support BootMCU SPL"
        fi
    elif [ "${SOC_FAMILY}" = "aspeed-g6" ] ; then
        if [ -z ${SPL_BINARY} ]; then
            bbfatal "Boot from UART mode only support SPL"
        fi
    else
        bbfatal "Unsupport Machine"
    fi

    rm -rf ${SOURCE_IMAGE_DIR}
    rm -rf ${OUTPUT_IMAGE_DIR}
    install -d ${SOURCE_IMAGE_DIR}
    install -d ${OUTPUT_IMAGE_DIR}

    # Install SPL into source directory and generate source image
    install -m 0644 ${DEPLOY_DIR_IMAGE}/${SPL_IMAGE} ${SOURCE_IMAGE_DIR}

    if [ "${SOC_FAMILY}" = "aspeed-g7" ]; then
        dd bs=1 count=128 if=/dev/zero  | tr '\000' '\377' > ${SOURCE_IMAGE_DIR}/${RECOVERY_SOURCE_IMAGE}
        dd bs=1 seek=128 conv=notrunc if=${SOURCE_IMAGE_DIR}/${SPL_IMAGE} of=${SOURCE_IMAGE_DIR}/${RECOVERY_SOURCE_IMAGE}
    elif [ "${SOC_FAMILY}" = "aspeed-g6" ] ; then
        install -m 0644 ${SOURCE_IMAGE_DIR}/${SPL_IMAGE} ${SOURCE_IMAGE_DIR}/${RECOVERY_SOURCE_IMAGE}
    fi

    # Generate recovery image via UART
    python3 ${UNPACKDIR}/gen_uart_booting_image.py ${SOURCE_IMAGE_DIR}/${RECOVERY_SOURCE_IMAGE} ${OUTPUT_IMAGE_DIR}/${RECOVERY_OUTPUT_IMAGE}

    # Deploy recovery image via UART
    install -d ${DEPLOYDIR}
    install -m 644 ${OUTPUT_IMAGE_DIR}/${RECOVERY_OUTPUT_IMAGE} ${DEPLOYDIR}/.
}

do_deploy[depends] += " \
    virtual/kernel:do_deploy \
    virtual/bootloader:do_deploy \
    ${@bb.utils.contains('MACHINE_FEATURES', 'aspeed-bootmcu', 'bootmcu-fw:do_deploy', '', d)} \
    "

addtask deploy before do_build after do_compile
