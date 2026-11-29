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
image_version="${IMAGE_VERSION:-dev}"
image_owner="${IMAGE_OWNER:-GitHub}"

echo "Preparing ${image_name} for ${platform} on Ubuntu ${ubuntu_version}"
api_pat_args=()
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
    api_pat_args+=(--secret "id=api_pat,env=GITHUB_TOKEN")
fi

build_args=(
    --build-arg "UBUNTU_VERSION=${ubuntu_version}"
    --build-arg "IMAGE_VERSION=${image_version}"
    --build-arg "IMAGE_OWNER=${image_owner}"
)
if [[ -n "${BUILD_CACHE_FROM:-}" ]]; then
    build_args+=(--cache-from "type=registry,ref=${BUILD_CACHE_FROM}")
fi
if [[ -n "${BUILD_CACHE_TO:-}" ]]; then
    build_args+=(--cache-to "type=registry,ref=${BUILD_CACHE_TO},mode=max")
fi

case "${SKIP_BUILD:-false}" in
    true)
        if ! docker image inspect "$image_name" >/dev/null 2>&1; then
            echo "SKIP_BUILD=true, but image ${image_name} is not available locally" >&2
            exit 1
        fi
        echo "Using prebuilt image ${image_name}"
        ;;
    false)
        docker buildx build \
            --load \
            --progress plain \
            --platform "$platform" \
            "${build_args[@]}" \
            "${api_pat_args[@]}" \
            --tag "$image_name" \
            --file "$script_dir/Dockerfile" \
            "$images_dir"
        ;;
    *)
        echo "SKIP_BUILD must be either true or false" >&2
        exit 2
        ;;
esac

image_size="$(docker image ls --format '{{.Size}}' "$image_name")"
image_size_bytes="$(docker image inspect --format '{{.Size}}' "$image_name")"
if [[ -z "$image_size" || -z "$image_size_bytes" ]]; then
    echo "Could not determine the size of ${image_name}" >&2
    exit 1
fi

echo "Built image size: ${image_size} (${image_size_bytes} bytes)"
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
    {
        echo "## Built Ubuntu container image"
        echo
        echo "| Image | Platform | Size | Bytes |"
        echo "|---|---|---:|---:|"
        printf '| `%s` | `%s` | %s | %s |\n' "$image_name" "$platform" "$image_size" "$image_size_bytes"
        echo
        echo "> Docker reports local image size from uncompressed layers; compressed registry size will differ."
    } >> "$GITHUB_STEP_SUMMARY"
fi

echo "Validating the image and Docker-in-Docker runtime"
docker run --rm --privileged \
    --platform "$platform" \
    --env "EXPECTED_UBUNTU_VERSION=${ubuntu_version}" \
    --env "EXPECTED_ARCH=${image_arch}" \
    "$image_name" \
    bash -euo pipefail -c '
        source /etc/os-release
        test "$VERSION_ID" = "$EXPECTED_UBUNTU_VERSION"
        test "$(dpkg --print-architecture)" = "$EXPECTED_ARCH"
        jq -e "type == \"object\"" /usr/local/share/runner-image/toolset.json >/dev/null
        test -f /imagegeneration/imagedata.json
        apache2 -v >/dev/null 2>&1
        mysql --version >/dev/null
        nginx -v >/dev/null 2>&1
        psql --version >/dev/null
        docker info >/dev/null
        client_version=$(docker version --format "{{.Client.Version}}")
        server_version=$(docker version --format "{{.Server.Version}}")
        test "$client_version" = "$server_version"
        docker compose version
        docker buildx version
        INSTALLER_SCRIPT_FOLDER=/usr/local/share/runner-image pwsh -NoLogo -NoProfile -Command "Import-Module /imagegeneration/tests/Helpers.psm1; Invoke-PesterTests -TestFile Container.Docker -TestName \"Docker Runtime\""
        INSTALLER_SCRIPT_FOLDER=/usr/local/share/runner-image pwsh -NoLogo -NoProfile -Command "Import-Module /imagegeneration/tests/Helpers.psm1; Invoke-PesterTests -TestFile Container.Containers -TestName \"Podman Runtime\""
    '

echo "PASS: ${image_name}"
