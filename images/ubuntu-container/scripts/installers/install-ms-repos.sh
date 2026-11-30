#!/bin/bash -e

os_label=$(lsb_release -rs)
package_path="/tmp/packages-microsoft-prod.deb"

wget -O "$package_path" "https://packages.microsoft.com/config/ubuntu/${os_label}/packages-microsoft-prod.deb"
dpkg -i "$package_path"
rm -f "$package_path"

apt-get install apt-transport-https ca-certificates curl software-properties-common
apt-get update
apt-get dist-upgrade
