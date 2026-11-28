#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 [UBUNTU_VERSION] [ARCH] [IMAGE_NAME]" >&2
    echo "Example: $0 26.04 amd64 ubuntu-container:26.04-amd64" >&2
}

ubuntu_version="${1:-26.04}"
image_arch="${2:-amd64}"
image_name="${3:-ubuntu-container:${ubuntu_version}-${image_arch}}"

case "$ubuntu_version" in
    22.04|24.04|26.04) ;;
    *)
        usage
        echo "Unsupported Ubuntu version: $ubuntu_version" >&2
        exit 2
        ;;
esac

case "$image_arch" in
    amd64|arm64) ;;
    *)
        usage
        echo "Unsupported architecture: $image_arch" >&2
        exit 2
        ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
images_dir="$(cd "$script_dir/.." && pwd)"
platform="linux/${image_arch}"

echo "Building ${image_name} for ${platform} on Ubuntu ${ubuntu_version}"
docker buildx build \
    --load \
    --platform "$platform" \
    --build-arg "UBUNTU_VERSION=${ubuntu_version}" \
    --tag "$image_name" \
    --file "$script_dir/Dockerfile" \
    "$images_dir"

echo "Validating operating system, architecture, and selected toolset"
docker run --rm \
    --platform "$platform" \
    --env "EXPECTED_UBUNTU_VERSION=${ubuntu_version}" \
    --env "EXPECTED_ARCH=${image_arch}" \
    "$image_name" \
    bash -euo pipefail -c '
        source /etc/os-release
        test "$VERSION_ID" = "$EXPECTED_UBUNTU_VERSION"
        test "$(dpkg --print-architecture)" = "$EXPECTED_ARCH"
        jq -e "type == \"object\"" /usr/local/share/runner-image/toolset.json >/dev/null
    '

echo "PASS: ${image_name}"
