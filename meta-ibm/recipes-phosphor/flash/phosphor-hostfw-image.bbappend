FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

HOST_FW_LICENSE = "Proprietary"

# To update hostfw images:
#
# Prerequisites:
# - Install Git LFS: https://git-lfs.com/
#   (Git LFS is used for .hostfw files to leverage large file storage)
#
# Automated Update (Recommended):
# Use the update_hostfw script to automate the entire process:
#
#   python3 meta-ibm/scripts/update_hostfw <build_version>
#
# Example:
#   python3 meta-ibm/scripts/update_hostfw 1200.2612.20260318a
#
# The script will:
# 1. Download the tar file and JSON from Artifactory
# 2. Extract and rename the image-hostfw file
# 3. Remove old version(s) and add new files
# 4. Update the VERSION_FW* variable in this file
# 5. Create a git commit with sign-off
#
# For testing, use --dry-run flag:
#   python3 meta-ibm/scripts/update_hostfw 1200.2612.20260318a --dry-run
#

VERSION:p10bmc ?= "1120.2552.20251224a"
VERSION_FW1200 ?= "1200.2608.20260218a"
VERSION_FW1210 ?= "1210.2601.20260415z"

SRC_URI:append:p10bmc = " file://host-fw-elements_lids.json"
SRC_URI:append:p10bmc = " file://rainier/image-hostfw-${VERSION}.hostfw"
SRC_URI:append:p10bmc = " file://everest/image-hostfw-${VERSION}.hostfw"

SRC_URI:append:rainiest = " file://rainiest/host-fw-elements_lids.json"
SRC_URI:append:rainiest = " file://rainiest/image-hostfw-${VERSION_FW1200}.hostfw"

SRC_URI:append:huygens = " file://huygens/host-fw-elements_lids.json"
SRC_URI:append:huygens = " file://huygens/image-hostfw-${VERSION_FW1210}.hostfw"

FILES:${PN}:append:p10bmc = " ${datadir}/hostfw/elements.json"
FILES:${PN}:append:rainiest = " ${datadir}/hostfw/elements.json"
FILES:${PN}:append:huygens = " ${datadir}/hostfw/elements.json"

# only p10bmc requires this to combine rainier and everest images
DEPENDS:p10bmc = "squashfs-tools-native"

S = "${WORKDIR}/sources"
UNPACKDIR = "${S}"
B = "${WORKDIR}/build"

do_compile[cleandirs] = "${B}"

do_compile:prepend:p10bmc() {
    install -d ${B}/squashfs-root-combined

    unsquashfs -d ${B}/squashfs-root-everest ${UNPACKDIR}/everest/image-hostfw-${VERSION}.hostfw
    unsquashfs -d ${B}/squashfs-root-rainier ${UNPACKDIR}/rainier/image-hostfw-${VERSION}.hostfw

    install -m 0440 ${B}/squashfs-root-everest/* ${B}/squashfs-root-combined/
    install -m 0440 ${B}/squashfs-root-rainier/* ${B}/squashfs-root-combined/

    # Create the squashfs in the ${B} directory since it gets cleaned on every
    # run, otherwise the mksquashfs command will duplicate the content.
    mksquashfs ${B}/squashfs-root-combined ${B}/image-hostfw -all-root -no-xattrs -noI
    install -m 0440 ${B}/image-hostfw ${S}/image-hostfw
}

do_compile:append:p10bmc() {
    install -m 0440 ${UNPACKDIR}/image-hostfw ${B}/image/hostfw-a
    install -m 0440 ${UNPACKDIR}/image-hostfw ${B}/image/hostfw-b
    install -m 0440 ${UNPACKDIR}/image-hostfw ${B}/update/image-hostfw
}

do_install:append:p10bmc() {
    install -d ${D}/${datadir}/hostfw
    install -m 0644 ${UNPACKDIR}/host-fw-elements_lids.json ${D}/${datadir}/hostfw/elements.json
}


do_compile:append:rainiest() {
    install -m 0440 ${UNPACKDIR}/rainiest/image-hostfw-${VERSION_FW1200}.hostfw ${B}/image/hostfw-a
    install -m 0440 ${UNPACKDIR}/rainiest/image-hostfw-${VERSION_FW1200}.hostfw ${B}/image/hostfw-b
    install -m 0440 ${UNPACKDIR}/rainiest/image-hostfw-${VERSION_FW1200}.hostfw ${B}/update/image-hostfw
}

do_install:append:rainiest() {
    install -d ${D}/${datadir}/hostfw
    install -m 0644 ${UNPACKDIR}/rainiest/host-fw-elements_lids.json ${D}/${datadir}/hostfw/elements.json
}

# Create required dirs for install
do_compile:prepend:huygens() {
    install -d ${B}/image
    install -d ${B}/update
}

do_compile:append:huygens() {
    install -m 0440 ${UNPACKDIR}/huygens/image-hostfw-${VERSION_FW1210}.hostfw ${B}/image/hostfw-a
    install -m 0440 ${UNPACKDIR}/huygens/image-hostfw-${VERSION_FW1210}.hostfw ${B}/image/hostfw-b
    install -m 0440 ${UNPACKDIR}/huygens/image-hostfw-${VERSION_FW1210}.hostfw ${B}/update/image-hostfw
}

do_install:append:huygens() {
    install -d ${D}/${datadir}/hostfw
    install -m 0644 ${UNPACKDIR}/huygens/host-fw-elements_lids.json ${D}/${datadir}/hostfw/elements.json
}
