#!/bin/bash
set -euo pipefail

source "$HELPER_SCRIPTS/install.sh"

common_packages=$(get_toolset_value .apt.common_packages[])
cmd_packages=$(get_toolset_value .apt.cmd_packages[])

for package in $common_packages $cmd_packages; do
    apt_package="$package"
    if [[ "$package" == "netcat" ]]; then
        apt_package="netcat-traditional"
    fi

    echo "Install ${package} using ${apt_package}"
    apt-get install --no-install-recommends "$apt_package"
done

invoke_tests "Apt"
