KBRANCH ?= "1120-dev-6.12"
KBRANCH:aspeed-g7 ?= "1120-dev-6.12+ast2700"
LINUX_VERSION ?= "6.12.27"

SRCREV="00df6f8e83657f18a0a2a3ddfd3d95421d9a282c"
SRCREV:aspeed-g7 = "0b966737a29be5fee2115928a9c7468439eaf245"

require linux-aspeed.inc
