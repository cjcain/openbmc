KBRANCH ?= "1210-dev-6.12"
KBRANCH:aspeed-g7 ?= "1210-dev-6.12+ast2700"
LINUX_VERSION ?= "6.12.27"

SRCREV="6407b7640b1aa8bf3469398ead9b7d56564f6ce2"

SRCREV:aspeed-g7 = "32956362b99b3c2489643e190e0bc1eb9c6c4843"

# The secure signing process requires network access during the
# fitimage assembly in order to properly sign the image
do_assemble_fitimage[network] = "1"

require linux-aspeed.inc
