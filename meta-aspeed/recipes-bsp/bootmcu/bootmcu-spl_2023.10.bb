require bootmcu-spl.inc
require recipes-bsp/u-boot/u-boot-common-aspeed-sdk_${PV}.inc

SRC_URI += " \
             file://0001-scripts-dtc-pylibfdt-libfdt-i_shipped-Use-SWIG_AppendOutp.patch \
             file://0001-ibex-extrst-assert-SCU-I2C-reset-on-AC-power-on.patch \
           "
SRC_URI:remove = " \
                   file://0001-arm-dts-Add-IBM-PST-BMC-system.patch \
                   file://0001-mmc-aspeed-Configure-slots-based-on-availability.patch \
                   file://0001-configs-ast2700-Remove-MMC-SDMA-support.patch \
                 "
