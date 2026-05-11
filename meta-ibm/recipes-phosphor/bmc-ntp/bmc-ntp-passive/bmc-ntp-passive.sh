#!/bin/sh

set -e

# Get BMC position (0 or 1)
POS=$(busctl get-property xyz.openbmc_project.Inventory.Manager \
/xyz/openbmc_project/inventory/system \
xyz.openbmc_project.Inventory.Decorator.Position Position)

POS=${POS##* }

if [ "$POS" = "0" ]; then
    PEER_IP="9.6.28.101"
else
    PEER_IP="9.6.28.100"
fi

# Disable DHCP NTP and clear static NTP on all interfaces
for IFACE in eth0 eth1 eth2; do
    if busctl introspect xyz.openbmc_project.Network \
        /xyz/openbmc_project/network/$IFACE >/dev/null 2>&1; then
        
        busctl set-property xyz.openbmc_project.Network \
            /xyz/openbmc_project/network/$IFACE/dhcp4 \
            xyz.openbmc_project.Network.DHCPConfiguration \
            NTPEnabled b false

        busctl set-property xyz.openbmc_project.Network \
            /xyz/openbmc_project/network/$IFACE/dhcp6 \
            xyz.openbmc_project.Network.DHCPConfiguration \
            NTPEnabled b false

        busctl set-property xyz.openbmc_project.Network \
            /xyz/openbmc_project/network/$IFACE \
            xyz.openbmc_project.Network.EthernetInterface \
            StaticNTPServers as 0
    fi
done

# Set static NTP server to peer
busctl set-property xyz.openbmc_project.Network \
/xyz/openbmc_project/network/@PEER_IFACE@ \
xyz.openbmc_project.Network.EthernetInterface \
StaticNTPServers as 1 "$PEER_IP"


timedatectl set-ntp true
