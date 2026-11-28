#!/bin/bash -e

source "$HELPER_SCRIPTS/os.sh"

if is_ubuntu22; then
    sources_file="/etc/apt/sources.list"
else
    sources_file="/etc/apt/sources.list.d/ubuntu.sources"
fi

touch /etc/apt/apt-mirrors.txt

if grep -Eq 'http://azure\.archive\.ubuntu\.com/ubuntu/?([[:space:]]|$)' "$sources_file"; then
    printf "http://azure.archive.ubuntu.com/ubuntu/\tpriority:1\n" >> /etc/apt/apt-mirrors.txt
elif grep -Eq 'http://us-east-2\.ec2\.archive\.ubuntu\.com/ubuntu/?([[:space:]]|$)' "$sources_file"; then
    printf "http://us-east-2.ec2.archive.ubuntu.com/ubuntu/\tpriority:1\n" >> /etc/apt/apt-mirrors.txt
fi

printf "https://archive.ubuntu.com/ubuntu/\tpriority:2\n" >> /etc/apt/apt-mirrors.txt
printf "https://security.ubuntu.com/ubuntu/\tpriority:3\n" >> /etc/apt/apt-mirrors.txt

if ! is_ubuntu22; then
    sed -i -E 's#http://(azure\.archive|archive|security|us-east-2\.ec2\.archive)\.ubuntu\.com/ubuntu/?([[:space:]]|$)#mirror+file:/etc/apt/apt-mirrors.txt\2#' "$sources_file"
else
    sed -i -E 's#http://(azure\.archive|archive|security)\.ubuntu\.com/ubuntu/?([[:space:]]|$)#mirror+file:/etc/apt/apt-mirrors.txt\2#' "$sources_file"
fi

echo "Configured container APT repositories"
cat "$sources_file"
cat /etc/apt/apt-mirrors.txt
apt-get update
