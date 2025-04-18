inherit obmc-phosphor-systemd

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"
EXTRA_OEMESON:append = " -DALWAYS_USE_BUILTIN_IMG_DIR=true"
PSU_UPDATE_SERVICE = "-DPSU_UPDATE_SERVICE=psu-update-ibm@.service"
SYSTEMD_SERVICE:${PN}:append = " psu-update-ibm@.service"
