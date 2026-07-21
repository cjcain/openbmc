KBRANCH ?= "1210-dev-6.12"
KBRANCH:aspeed-g7 ?= "1210-dev-6.12+ast2700"
KBRANCH:rbmc-prototype = "12xx-dev-6.18"
LINUX_VERSION ?= "6.12.27"
LINUX_VERSION:rbmc-prototype = "6.18.32"

SRCREV="6407b7640b1aa8bf3469398ead9b7d56564f6ce2"

SRCREV:aspeed-g7 = "805589a33cc3f5908d257d8b11a2e9c8dd5bde03"
SRCREV:rbmc-prototype = "d314a3bce897bc45b264bd78259ca0536af7566e"

# The secure signing process requires network access during the
# fitimage assembly in order to properly sign the image
do_assemble_fitimage[network] = "1"

require linux-aspeed.inc
