RDEPENDS:${PN}-system:remove:witherspoon = "croserver"

# No guard related features for huygens wanted yet
RDEPENDS:${PN}-system:remove:huygens = "openpower-hw-isolation"

# No host firmware related features for skiboards
RDEPENDS:${PN}-flash:remove:skiboards = "openpower-software-manager"
RDEPENDS:${PN}-system:remove:skiboards = "openpower-hw-isolation"
