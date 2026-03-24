PACKAGECONFIG[phal] = "-Dphal_backend=legacy,,"
PACKAGECONFIG[phal-next] = "-Dphal_backend=next,,"

PACKAGECONFIG:append = " \
  ${@bb.utils.contains('MACHINE_FEATURES', 'phal-next', 'phal-next', \
     bb.utils.contains('MACHINE_FEATURES', 'phal', 'phal', '', d), d)}"

python () {
    feats = (d.getVar('MACHINE_FEATURES') or "").split()
    if 'phal' in feats and 'phal-next' in feats:
        bb.fatal("Machine enables both phal and phal-next - invalid configuration")
}
