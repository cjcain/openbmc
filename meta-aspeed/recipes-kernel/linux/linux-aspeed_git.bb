KBRANCH ?= "1210-dev-6.12"
KBRANCH:aspeed-g7 ?= "1210-dev-6.12+ast2700"
LINUX_VERSION ?= "6.12.27"

SRCREV="d50da37931202e8ea9b6242127377864d0fd6232"
SRCREV:aspeed-g7 = "13add730735fc0aff87da9e698e767782c18907c"

require linux-aspeed.inc
