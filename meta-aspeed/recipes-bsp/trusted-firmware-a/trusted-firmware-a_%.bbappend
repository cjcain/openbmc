FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

COMPATIBLE_MACHINE:aspeed-g7 = "aspeed-g7"
SRC_URI:append = " file://0001-feat-ast2700-add-SLI-calibration.patch "
