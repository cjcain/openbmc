FILESEXTRAPATHS:prepend := "${THISDIR}/${BPN}:"

PACKAGECONFIG:append:ibm-enterprise = " host-dump-transport-pldm"
PACKAGECONFIG:append:witherspoon-tacoma = " host-dump-transport-pldm"

PACKAGECONFIG:append:ibm-enterprise = " openpower-dumps-extension"
PACKAGECONFIG:append:witherspoon-tacoma = " openpower-dumps-extension"

EXTRA_OEMESON:append:ibm-enterprise = " -DBMC_DUMP_FILENAME_REGEX='(BMCDUMP|NAGDUMP).([a-zA-Z0-9]+).([0-9]+).([0-9]+)'"
EXTRA_OEMESON:append:ibm-enterprise = " -DFILENAME_DUMP_ID_POS=3"
EXTRA_OEMESON:append:ibm-enterprise = " -DFILENAME_EPOCHTIME_POS=4"
EXTRA_OEMESON:append:ibm-enterprise = " -DBMC_DUMP_TOTAL_SIZE=409600"
EXTRA_OEMESON:append:ibm-enterprise = " -DBMC_DUMP_MAX_SIZE=25600"
EXTRA_OEMESON:append:ibm-enterprise = " -DTIMESTAMP_FORMAT=1"
EXTRA_OEMESON:append:ibm-enterprise = " -Dlog_pel_on_dump_actions=enabled"
