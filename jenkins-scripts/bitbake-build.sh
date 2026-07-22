#!/bin/bash
# bitbake-build.sh - Run a Bitbake build inside the target container.
#
# Required environment variables (passed in from the Jenkins pipeline):
#   TARGET     - the MACHINE name (e.g. huygens)
#   BUILD_BASE - absolute path to the openbmc checkout inside the container

set -e

JOBS=$(nproc --all | awk '{print int($1/4)}')
[ "$JOBS" -lt 2 ] && JOBS=2

cd "${BUILD_BASE}"
# shellcheck source=/dev/null
. ./setup "${TARGET}"

{
    echo BB_SIGNATURE_HANDLER = '"OEBasicHash"'
    echo SSTATE_MIRRORS = '"file://.* file:///var/lib/openbmc/sstate-cache/PATH"'
    echo BB_NUMBER_THREADS = '"'"${JOBS}"'"'
    echo PARALLEL_MAKE = '"-j '"${JOBS}"'"'
} >> conf/local.conf

MACHINE="${TARGET}" bitbake obmc-phosphor-image
