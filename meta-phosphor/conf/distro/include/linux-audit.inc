# linux-audit turns on the use of Linux audit by a number of different
# repos when included.
DISTRO_FEATURES += "linux-audit"
DISTROOVERRIDES .= ":df-linux-audit"
