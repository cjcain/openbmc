PREFERRED_VERSION_u-boot-aspeed-sdk = "v2023.10+git%"
PREFERRED_VERSION_u-boot-fw-utils-aspeed-sdk = "v2023.10+git%"

SOC_FAMILY = "aspeed-g7"

# Enable SPL signing by default
SOCSEC_SIGN_ENABLE ?= "1"
SOCSEC_SIGN_SOC ?= "2700"

include conf/machine/include/soc-family.inc
require conf/machine/include/aspeed.inc
include conf/machine/include/arm/armv8a/tune-cortexa35.inc

SERIAL_CONSOLES = "115200;ttyS12"

# bootloader fitimage
UBOOT_FIT_ARM_TRUSTED_FIRMWARE_A = "1"
UBOOT_FIT_ARM_TRUSTED_FIRMWARE_A_IMAGE ?= "${DEPLOY_DIR_IMAGE}/${TFA_BUILD_TARGET}.bin"
UBOOT_FIT_OPTEE_OS = "1"
UBOOT_FIT_OPTEE_OS_IMAGE ?= "${DEPLOY_DIR_IMAGE}/optee/tee-raw.bin"
UBOOT_FIT_UBOOT_ENTRYPOINT ?= "0x80000000"
UBOOT_FIT_UBOOT_LOADADDRESS ?= "0x80000000"
UBOOT_FIT_ARM_TRUSTED_FIRMWARE_A_LOADADDRESS ?= "0xb0000000"
UBOOT_FIT_ARM_TRUSTED_FIRMWARE_A_ENTRYPOINT ?= "0xb0000000"
UBOOT_FIT_OPTEE_OS_LOADADDRESS ?= "0xb0080000"
UBOOT_FIT_OPTEE_OS_ENTRYPOINT ?= "0xb0080000"

TFA_PLATFORM = "ast2700"

# optee for BL32.
TFA_SPD = "opteed"

# TFA default build is BL31.
TFA_BUILD_TARGET = "bl31"

# It is a shortcut for "make PLATFORM=aspeed PLATFORM_FLAVOR=ast2700"
OPTEEMACHINE = "aspeed-ast2700"

MACHINE_FEATURES:append = " aspeed-bootmcu aspeed-atf"

# BootMCU Build Settings
BOOTMCU_MACHINE = "ibex-ast2700_defconfig"
BOOTMCU_FW_BINARY = "ast2700-ibex-spl.bin"
