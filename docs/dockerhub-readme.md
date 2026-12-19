# GitHub Actions Runner Container Images

Ubuntu-based container images with tools commonly used in GitHub Actions workflows. These images are built from the toolsets and installers in the [runner-images-docker repository](https://github.com/wydler/runner-images-docker).

> These are **container images, not GitHub-hosted runner virtual machines**. They do not register themselves as GitHub Actions runners. Add your own runner integration if you need to connect a container to GitHub Actions.

## Available images

The currently published images target `linux/amd64`.

| Image | Stable tag | Software inventory |
| --- | --- | --- |
| Ubuntu 26.04 | `ubuntu26-latest` | [Ubuntu 26.04 software](https://github.com/wydler/runner-images-docker/blob/main/images/ubuntu-container/Ubuntu2604-Readme.md) |
| Ubuntu 24.04 | `ubuntu24-latest` | [Ubuntu 24.04 software](https://github.com/wydler/runner-images-docker/blob/main/images/ubuntu-container/Ubuntu2404-Readme.md) |
| Ubuntu 22.04 | `ubuntu22-latest` | [Ubuntu 22.04 software](https://github.com/wydler/runner-images-docker/blob/main/images/ubuntu-container/Ubuntu2204-Readme.md) |
| Ubuntu Slim | `ubuntu-slim-latest` | [Ubuntu Slim software](https://github.com/wydler/runner-images-docker/blob/main/images/ubuntu-slim/ubuntu-slim-Readme.md) |

Replace `<tag>` in the commands below with one of these tags. Each image also has a versioned tag, such as `ubuntu26-YYYYMMDD.NNNN.1`. See the [GitHub releases](https://github.com/wydler/runner-images-docker/releases) for published versions and their software reports. For reproducible deployments, pin an image digest instead of relying on a moving `-latest` tag.

## Pull an image

```bash
docker pull wydler/runner-images-docker:ubuntu26-latest
```

## Run a container

The Ubuntu container images start Docker-in-Docker when the container starts. Use `--privileged` to run the included Docker daemon:

```bash
docker run --rm -it --privileged \
  wydler/runner-images-docker:ubuntu26-latest \
  bash
```

> [!WARNING]
> `--privileged` grants a container extensive access to its host. Run this command only on a trusted host.

Docker and containerd store data in `/var/lib/docker` and `/var/lib/containerd`. Docker creates anonymous volumes for these paths; `--rm` removes them when the container exits. To keep Docker data between runs, use named volumes:

```bash
docker run --rm -it --privileged \
  --volume docker-data:/var/lib/docker \
  --volume containerd-data:/var/lib/containerd \
  wydler/runner-images-docker:ubuntu26-latest \
  bash
```

Ubuntu 24.04 and 26.04 images pull additional container images during startup, so they need registry access and additional disk space.

## Verify image signatures

Published image digests are signed with Cosign. Follow the [signature verification instructions](https://github.com/wydler/runner-images-docker#cosign) and use the exact image tag or digest you intend to run.

## More information

- [Source repository](https://github.com/wydler/runner-images-docker)
- [Build and test documentation](https://github.com/wydler/runner-images-docker/blob/main/docs/build-container-images.md)
- [GitHub releases and software reports](https://github.com/wydler/runner-images-docker/releases)
