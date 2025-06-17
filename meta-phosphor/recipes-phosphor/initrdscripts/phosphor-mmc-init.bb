SUMMARY = "Phosphor OpenBMC pre-init scripts for eMMC/UFS"
DESCRIPTION = "Phosphor OpenBMC filesystem mount implementation for eMMC/UFS."
LICENSE = "Apache-2.0"
LIC_FILES_CHKSUM = "file://${COREBASE}/meta/files/common-licenses/Apache-2.0;md5=89aea4e17d99a7cacdbeed46a0096b10"
PR = "r1"

SRC_URI += "file://mmc-init.sh.in"

S = "${WORKDIR}/sources"
UNPACKDIR = "${S}"

inherit allarch

MEDIA_MODE = "${@bb.utils.contains('MACHINE_FEATURES', 'mf-ufs', 'ufs', 'mmc', d)}"

do_compile() {
    echo "Modifying init script to ${MEDIA_MODE} mode."
    sed "s,@MODE@,${MEDIA_MODE},g" ${UNPACKDIR}/mmc-init.sh.in \
        >${UNPACKDIR}/mmc-init.sh
}

do_install() {
    install -m 0755 ${UNPACKDIR}/mmc-init.sh ${D}/init
    install -d ${D}/dev
    mknod -m 622 ${D}/dev/console c 5 1
}

RDEPENDS:${PN} += " \
    ${@d.getVar('PREFERRED_PROVIDER_u-boot-fw-utils', True) or 'u-boot-fw-utils'} \
    ${VIRTUAL-RUNTIME_base-utils} \
    e2fsprogs-e2fsck \
    e2fsprogs-mke2fs \
    gptfdisk \
    libgpiod-tools \
    parted \
    udev \
"

FILES:${PN} += " /init /dev "
