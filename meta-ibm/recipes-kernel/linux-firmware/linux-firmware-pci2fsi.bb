LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://COPYING.MIT;md5=3da9cfbcb788c80a0384361b4de20420"
SRC_URI = " file://pci2fsi.bin file://COPYING.MIT"

S = "${WORKDIR}/sources-unpack"

do_compile() {
	:
}

do_install() {
	install -d ${D}${nonarch_base_libdir}/firmware
	install -m 0644 ${UNPACKDIR}/pci2fsi.bin ${D}${nonarch_base_libdir}/firmware/pci2fsi.bin
}

FILES:${PN} = "${nonarch_base_libdir}/firmware/pci2fsi.bin"

INSANE_SKIP = "arch"
