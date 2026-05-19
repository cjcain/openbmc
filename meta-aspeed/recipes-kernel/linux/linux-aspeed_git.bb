KBRANCH ?= "1210-dev-6.12"
KBRANCH:aspeed-g7 ?= "1210-dev-6.12+ast2700"
LINUX_VERSION ?= "6.12.27"

SRCREV="6407b7640b1aa8bf3469398ead9b7d56564f6ce2"

SRCREV:aspeed-g7 = "0c6d7edd0545df7e3913f900f9d52949b6855979"

# The secure signing process requires network access during the
# fitimage assembly in order to properly sign the image
do_assemble_fitimage[network] = "1"

require linux-aspeed.inc
