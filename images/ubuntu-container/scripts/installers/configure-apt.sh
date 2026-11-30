#!/bin/bash -e

source "$HELPER_SCRIPTS/os.sh"

if is_ubuntu22_arm64 || is_ubuntu24_arm64; then
    apt_retries=3
    apt_timeout=30
else
    apt_retries=1
    apt_timeout=15
fi

cat <<EOF > /etc/apt/apt.conf.d/zz-retries
Acquire::Retries "$apt_retries";
Acquire::http::Timeout "$apt_timeout";
Acquire::https::Timeout "$apt_timeout";
EOF

cat <<EOF > /etc/apt/apt.conf.d/90assumeyes
APT::Get::Assume-Yes "true";
EOF

cat <<EOF > /etc/apt/apt.conf.d/99-phased-updates
APT::Get::Always-Include-Phased-Updates "true";
EOF

cat <<EOF > /etc/apt/apt.conf.d/90-index-targets
Acquire::IndexTargets::deb::DEP-11::DefaultEnabled "false";
EOF

cat <<EOF > /etc/apt/apt.conf.d/99bad_proxy
Acquire::http::Pipeline-Depth 0;
Acquire::http::No-Cache true;
Acquire::https::Pipeline-Depth 0;
Acquire::https::No-Cache true;
Acquire::BrokenProxy true;
EOF

apt-get purge unattended-upgrades
apt-get update
apt-get upgrade -y
apt-get install jq

if is_ubuntu22; then
    bash -c "$(curl -fsSL https://raw.githubusercontent.com/ilikenwf/apt-fast/master/quick-install.sh)"
fi
