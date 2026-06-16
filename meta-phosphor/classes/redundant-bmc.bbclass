inherit obmc-phosphor-utils
DEPENDS += "phosphor-state-manager-rbmc"

python() {

    def add_active_bmc_only_service(d, service, pkg):
        # obmc-bmc-active.target.wants/<service>
        unit_dir = d.getVar('systemd_system_unitdir')
        linked_service = f"{unit_dir}/obmc-bmc-active.target.wants/{service}"
        set_doappend(d, f"FILES:{pkg}", linked_service)

        # <service file>.d
        override_dir = f"{unit_dir}/{service}.d"
        set_doappend(d, f"FILES:{pkg}", override_dir)

        # <service file>.d/active-bmc-only.conf
        override_file = f"{unit_dir}/{service}.d/active-bmc-only.conf"
        set_doappend(d, f"FILES:{pkg}", override_file)

        # add to _ACTIVE_ONLY_SERVICES to process during rbmc_do_postinst()
        set_doappend(d, '_ACTIVE_ONLY_SERVICES', service)

    def process_rbmc_active_only_services(d, pkg):
        active_services = listvar_to_list(d, f"RBMC_ACTIVE_ONLY_SERVICES:{pkg}")

        for active_service in active_services:
            add_active_bmc_only_service(d, active_service, pkg)


    rbmc = bb.utils.contains('MACHINE_FEATURES', 'redundant-bmc', True, False, d)
    if rbmc:
        d.appendVarFlag('do_install', 'postfuncs', ' rbmc_do_postinst')

        for pkg in listvar_to_list(d, 'SYSTEMD_PACKAGES'):
            process_rbmc_active_only_services(d, pkg)
}

python rbmc_do_postinst() {

    import shutil
    install_dir = d.getVar('D')
    install_dir += d.getVar('systemd_system_unitdir')
    bmc_active_wants_dir = os.path.join(install_dir, 'obmc-bmc-active.target.wants')
    rbmc_services = listvar_to_list(d, '_ACTIVE_ONLY_SERVICES')

    if rbmc_services:
        if not os.path.exists(bmc_active_wants_dir):
            os.makedirs(bmc_active_wants_dir)

        staging_dir = d.getVar('STAGING_DIR_TARGET') + d.getVar('datadir')
        conf_file = os.path.join(staging_dir, 'redundant-bmc/active-bmc-only.conf')

    for service in rbmc_services:

        # The link target is <name>@.service, not <name>@<instance>.service
        # There are cases with and without <instance>, so extract the base unit
        # Handle .service, .target, and other systemd unit types
        if '@' in service:
            split = service.find('@')
            base_unit = service[:split + 1]
            # Find the extension (.service, .target, etc.) after the @ symbol
            ext_start = service.rfind('.')
            if ext_start <= split:
                bb.fatal(f"Invalid systemd unit name '{service}': template units must have an extension (e.g., .service, .target)")
            base_unit += service[ext_start:]
            target = f"../{base_unit}"
        else:
            target = f"../{service}"

        linkname = os.path.join(bmc_active_wants_dir, service)
        os.symlink(target, linkname)

        override_dir = os.path.join(install_dir, f"{service}.d")
        if not os.path.exists(override_dir):
            os.makedirs(override_dir)

        override_file = os.path.join(override_dir, "active-bmc-only.conf")
        shutil.copyfile(conf_file, override_file)
}
