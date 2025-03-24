#!/bin/sh -e

model=($(busctl get-property xyz.openbmc_project.Inventory.Manager /xyz/openbmc_project/inventory/system xyz.openbmc_project.Inventory.Decorator.Asset SubModel))
DIR=/usr/share/www/img
if [ "${model[1]}" = '"S0"' ]  || [ "${model[1]}" = '"D0"' ]; then
    echo "Using IBM logo"
elif [ "${model[1]}" = '"J0"' ]; then
    echo "loading IPS logo"
    mount --bind ${DIR}/inspur-login-logo.svg ${DIR}/login-company-logo.svg
    mount --bind ${DIR}/inspur-logo-header.svg ${DIR}/logo-header.svg
    mount --bind ${DIR}/blankLogo.svg  /usr/share/www/bee-2-light.svg
else
    echo "loading OEM logo"
    mount --bind ${DIR}/blankLogo.svg ${DIR}/login-company-logo.svg
    mount --bind ${DIR}/blankLogo.svg ${DIR}/logo-header.svg
    mount --bind ${DIR}/blankLogo.svg  /usr/share/www/bee-2-light.svg
fi
