#!/bin/bash -e

source "$HELPER_SCRIPTS/os.sh"
source "$HELPER_SCRIPTS/install.sh"

repo_url="https://apt.postgresql.org/pub/repos/apt/"
wget -qO - https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor > /usr/share/keyrings/postgresql.gpg
echo "deb [signed-by=/usr/share/keyrings/postgresql.gpg] $repo_url $(lsb_release -cs)-pgdg main" > /etc/apt/sources.list.d/pgdg.list

toolset_version=$(get_toolset_value '.postgresql.version')
apt-get update
apt-get install "postgresql-${toolset_version}"
apt-get install libpq-dev

rm /etc/apt/sources.list.d/pgdg.list
rm /usr/share/keyrings/postgresql.gpg
echo "postgresql $repo_url" >> "$HELPER_SCRIPTS/apt-sources.txt"

invoke_tests "Databases" "PostgreSQL"
