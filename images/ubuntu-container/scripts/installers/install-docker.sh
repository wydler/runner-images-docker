#!/bin/bash -e

source "$HELPER_SCRIPTS/install.sh"
source "$HELPER_SCRIPTS/os.sh"

if is_x64; then
    docker_arch=amd64
elif is_arm64; then
    docker_arch=arm64
else
    echo "Unsupported architecture" >&2
    exit 1
fi

repo_url="https://download.docker.com/linux/ubuntu"
gpg_key="/usr/share/keyrings/docker.gpg"
repo_path="/etc/apt/sources.list.d/docker.list"
os_codename=$(lsb_release -cs)

curl -fsSL "${repo_url}/gpg" | gpg --dearmor -o "$gpg_key"
echo "deb [arch=${docker_arch} signed-by=${gpg_key}] ${repo_url} ${os_codename} stable" > "$repo_path"
apt-get update

components=$(get_toolset_value '.docker.components[] .package')
for package in $components; do
    version=$(get_toolset_value ".docker.components[] | select(.package == \"$package\") | .version")
    if [[ "$version" == "latest" ]]; then
        apt-get install --no-install-recommends "$package"
    else
        version_string=$(apt-cache madison "$package" | awk '{ print $3 }' | grep "$version" | grep "$os_codename" | head -1)
        if [[ -z "$version_string" ]]; then
            echo "Unable to resolve ${package} version ${version} for ${os_codename}" >&2
            exit 1
        fi
        apt-get install --no-install-recommends "${package}=${version_string}"
    fi
done

case "$docker_arch" in
    amd64) arch_pattern="amd64|x86_64" ;;
    arm64) arch_pattern="arm64|aarch64" ;;
esac

plugins=$(get_toolset_value '.docker.plugins[] .plugin')
for plugin in $plugins; do
    version=$(get_toolset_value ".docker.plugins[] | select(.plugin == \"$plugin\") | .version")
    filter=$(get_toolset_value ".docker.plugins[] | select(.plugin == \"$plugin\") | .asset")
    if ! [[ "$filter" =~ ($arch_pattern) ]]; then
        echo "Toolset asset '$filter' for '$plugin' does not match '$docker_arch'" >&2
        exit 1
    fi

    url=$(resolve_github_release_asset_url "docker/$plugin" "endswith(\"$filter\")" "$version")
    binary_path=$(download_with_retry "$url" "/tmp/docker-$plugin")
    mkdir -p /usr/libexec/docker/cli-plugins
    install "$binary_path" "/usr/libexec/docker/cli-plugins/docker-$plugin"
done

gid=$(cut -d ":" -f 3 /etc/group | grep "^1..$" | sort -n | tail -n 1 | awk '{ print $1+1 }')
groupmod -g "$gid" docker

aws_helper_release=$(get_github_api_json "repos/awslabs/amazon-ecr-credential-helper/releases/latest")
aws_helper_url=$(jq -r '.body' <<< "$aws_helper_release" | awk -F'[()]' '/linux-'"${docker_arch}"'/ {print $2}')
if [[ -z "$aws_helper_url" ]]; then
    echo "Unable to resolve the Amazon ECR credential helper download URL" >&2
    exit 1
fi
aws_helper_binary_path=$(download_with_retry "$aws_helper_url")
aws_helper_external_hash=$(get_checksum_from_url "${aws_helper_url}.sha256" "docker-credential-ecr-login" "SHA256")
use_checksum_comparison "$aws_helper_binary_path" "$aws_helper_external_hash"
install "$aws_helper_binary_path" /usr/bin/docker-credential-ecr-login

rm -f "$gpg_key" "$repo_path"
invoke_tests "Tools" "Docker"
