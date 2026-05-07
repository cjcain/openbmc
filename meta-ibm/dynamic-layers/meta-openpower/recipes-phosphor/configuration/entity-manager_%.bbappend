do_install:append() {
    cd ${D}${datadir}/entity-manager/configurations

    # Skip the schemas subdirectory.  Also, this moved somewhere else in master.
    for f in $(find . -path "./schemas" -prune -o -type f -name "*.json" -print); do
        # Remove files that don't probe a com.ibm.ipzvpd interface or xyz.openbmc_project.Network.LLDP.TLVs.
        if ! grep -q "com.ibm.ipzvpd" "${f}" && ! grep -q "xyz.openbmc_project.Network.LLDP.TLVs" "${f}";
        then
            echo No ipzvpd or LLDP.TLVs in ${f}. Removing.
            rm ${f}
        fi
    done
}
