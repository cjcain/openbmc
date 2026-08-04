DEPENDS:append:ibm-enterprise = " ${@bb.utils.contains('MACHINE_FEATURES','phal','pdbg ipl','',d)}"
EXTRA_OEMESON:append:p10bmc = " -Dmax-cpus=4"
EXTRA_OEMESON:append:huygens = " -Dapp-poll-support=enabled"
