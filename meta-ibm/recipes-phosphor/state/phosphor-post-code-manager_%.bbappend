FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

SRC_URI:append:p10bmc = " file://0001-Add-PostCodeDataVersion-to-the-persisted-data.patch"
# Set MaxBootCycleCount to 5 on IBM systems
EXTRA_OEMESON:append:p10bmc = "-Dmax-boot-cycle-count=5"
EXTRA_OEMESON:append:witherspoon-tacoma = "-Dmax-boot-cycle-count=5"

