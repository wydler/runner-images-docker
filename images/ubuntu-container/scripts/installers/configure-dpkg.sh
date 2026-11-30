#!/bin/bash -e

source "$HELPER_SCRIPTS/etc-environment.sh"
source "$HELPER_SCRIPTS/os.sh"

set_etc_environment_variable "DEBIAN_FRONTEND" "noninteractive"

cat <<EOF >> /etc/apt/apt.conf.d/10dpkg-options
Dpkg::Options {
  "--force-confdef";
  "--force-confold";
  "--force-unsafe-io";
}
EOF

cat <<EOF >> /etc/apt/apt.conf.d/10apt-autoremove
APT::Get::AutomaticRemove "0";
APT::Get::HideAutoRemove "1";
EOF

if is_ubuntu24 && is_x64; then
    package=libicu70_70.1-2_amd64.deb
    wget "https://archive.ubuntu.com/ubuntu/pool/main/i/icu/${package}"

    expected_sha512="a6315482d93606e375c272718d2458870b95e4ed4b672ea8640cf7bc2d2c2f41aea13b798b1e417e1ffc472a90c6aad150d3d293aa9bddec48e39106e4042807"
    actual_sha512="$(sha512sum "$package" | awk '{print $1}')"
    if [[ "$expected_sha512" != "$actual_sha512" ]]; then
        echo "libicu70 package checksum mismatch" >&2
        exit 1
    fi
    apt-get install -y "./${package}"
    rm -f "$package"
fi
