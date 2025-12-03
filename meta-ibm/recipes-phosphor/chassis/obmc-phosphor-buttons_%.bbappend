EXTRA_OEMESON:append:ibm-enterprise = " -Dpower-button-profile=host_then_chassis_poweroff"

# This feature does not work on AST2700 (GPIO_BASE_LABEL_NAME = 14c0b000.gpio)
EXTRA_OEMESON:append:aspeed-g7 = " -Dlookup-gpio-base=disabled"
