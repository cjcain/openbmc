#!/bin/sh
set -e
CONF_FILE="/etc/ntp-server-sync.conf"

boot() {
    
    # enable DHCP NTP on all interfaces
    for IFACE in eth0 eth1 eth2; do
        if busctl introspect xyz.openbmc_project.Network \
            /xyz/openbmc_project/network/$IFACE >/dev/null 2>&1; then
            
            busctl set-property xyz.openbmc_project.Network \
                /xyz/openbmc_project/network/$IFACE/dhcp4 \
                xyz.openbmc_project.Network.DHCPConfiguration \
                NTPEnabled b true

            busctl set-property xyz.openbmc_project.Network \
                /xyz/openbmc_project/network/$IFACE/dhcp6 \
                xyz.openbmc_project.Network.DHCPConfiguration \
                NTPEnabled b true
        fi
    done

    busctl set-property xyz.openbmc_project.Network \
        /xyz/openbmc_project/network/@PEER_IFACE@ \
        xyz.openbmc_project.Network.EthernetInterface \
        StaticNTPServers as 0

    # applying config
    if [ -s "$CONF_FILE" ]; then
        while read -r line; do
            IFACE=${line%%=*}
            SERVERS=${line#*=}
            set -- $SERVERS
            COUNT=$#
            busctl set-property xyz.openbmc_project.Network \
                /xyz/openbmc_project/network/$IFACE \
                xyz.openbmc_project.Network.EthernetInterface \
                StaticNTPServers as $COUNT $SERVERS
        done < "$CONF_FILE"
    fi

}

sync() {
    
    > "$CONF_FILE"
    for IFACE in eth0 eth1 eth2; do
        NETWORK_FILE="/etc/systemd/network/00-bmc-${IFACE}.network"
        if [ -f "$NETWORK_FILE" ]; then
            NTP_LINE=$(grep '^NTP=' "$NETWORK_FILE" | cut -d'=' -f2 | tr '\n' ' ' | xargs)
            if [ -n "$NTP_LINE" ]; then
                echo "$IFACE=$NTP_LINE" >> "$CONF_FILE"
            fi
        fi
    done
}

"$1"