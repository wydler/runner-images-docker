# Building Ubuntu Container Images

The automated builds in this repository create Docker images for Ubuntu 22.04, 24.04, and 26.04. Ubuntu Slim is built separately.

The primary container build is defined by [Dockerfile](../images/ubuntu-container/Dockerfile). It copies the Ubuntu toolsets, installers, helpers, tests, templates, and container-specific overlays into an Ubuntu base image.

## Prerequisites

Install Docker with Buildx support:

- Docker Engine or Docker Desktop
- Docker Buildx
- Git
- Bash
- Optional: a GitHub App token for authenticated GitHub API requests

Enable Docker BuildKit features before building. The Dockerfiles use BuildKit secrets and mounts.

## Build and Test an Ubuntu Container

From the repository root, run:

```bash
bash ./images/ubuntu-container/test.sh 26.04 amd64 ubuntu-container:26.04-amd64
```

Supported Ubuntu versions are `22.04`, `24.04`, and `26.04`. Supported architectures are `amd64` and `arm64`.

For example, build Ubuntu 24.04 for ARM64:

```bash
bash ./images/ubuntu-container/test.sh 24.04 arm64 ubuntu-container:24.04-arm64
```

The test script:

1. Builds the image with Docker Buildx.
2. Reports the local image size.
3. Starts the container and validates installed software.
4. Checks Docker-in-Docker and Podman runtime behavior in a privileged container.

To build without running the test script, use Docker Buildx directly:

```bash
docker buildx build \
  --load \
  --platform linux/amd64 \
  --build-arg UBUNTU_VERSION=26.04 \
  --build-arg IMAGE_VERSION=dev \
  --build-arg IMAGE_OWNER=GitHub \
  --tag ubuntu-container:26.04-amd64 \
  --file ./images/ubuntu-container/Dockerfile \
  ./images
```

The container entrypoint starts Docker-in-Docker, which requires a privileged container:

```bash
docker run --rm --privileged ubuntu-container:26.04-amd64 bash
```

> [!WARNING]
> A privileged container has extensive access to the host. Run it only on a trusted host.

The container exposes anonymous volumes for `/var/lib/docker` and `/var/lib/containerd`. Use named volumes for Docker-in-Docker data that must persist.

## GitHub API Authentication

Set `GITHUB_TOKEN` to pass a token to the build as the `api_pat` BuildKit secret:

```bash
export GITHUB_TOKEN="<token>"
bash ./images/ubuntu-container/test.sh 26.04 amd64
```

Do not pass the token as a build argument or commit it to a Dockerfile. The build script supplies it only as a mounted secret.

## Build Ubuntu Slim

From the repository root, build and test Ubuntu Slim with its directory as the working directory:

```bash
(cd images/ubuntu-slim && bash ./test.sh)
```

The Slim Dockerfile uses Ubuntu 24.04 and produces the smaller software set documented in [ubuntu-slim-Readme.md](../images/ubuntu-slim/ubuntu-slim-Readme.md).

## Automated Tests

Pull requests build and test image changes with separate workflows:

- [Ubuntu container tests](../.github/workflows/docker-images.yml) cover Ubuntu 22.04, 24.04, and 26.04. Manually start this workflow to test one version or all versions.
- [Ubuntu Slim tests](../.github/workflows/docker-images-slim.yml) run independently and can also be started manually.

Both workflows use the architectures configured in the `REGISTRY_PLATFORMS` repository variable. ARM64 builds use Docker Buildx and QEMU for the Ubuntu containers; Slim tests use QEMU on a GitHub-hosted Ubuntu runner.

## Publishing

Publishing workflows create versioned tags, software reports, signed container digests, GitHub releases, and stable `*-latest` tags.

Run the Ubuntu publishing workflow manually from the repository's default branch:

- [Ubuntu 22.04](../.github/workflows/ubuntu_build-image-for-22.04.yml)
- [Ubuntu 24.04](../.github/workflows/ubuntu_build-image-for-24.04.yml)
- [Ubuntu 26.04](../.github/workflows/ubuntu_build-image-for-26.04.yml)
- [Ubuntu Slim](../.github/workflows/ubuntu_build-image-for-slim.yml)

Configure the registry and cache variables documented in [Ubuntu container README](../images/ubuntu-container/README.md).

## Toolset Configuration

Tool versions come from `images/ubuntu/toolsets/toolset-<version>.json`. Container builds select the matching toolset for the Ubuntu version and architecture.

Changes to these files may require:

- Corresponding installer or validation updates.
- Container-specific overlays for service or runtime differences.
- Regenerated software reports.
- Focused tests with the Docker test workflow.
