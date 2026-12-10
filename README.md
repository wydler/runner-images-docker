# GitHub Actions Runner Images

**Table of Contents**

- [About](#about)
- [Available Images](#available-images)
- [Announcements](#announcements)
- [Image Definitions](#image-definitions)
- [Image Releases](#image-releases)
- [Software and Image Support](#software-and-image-support)
- [How to Interact with the Repo](#how-to-interact-with-the-repo)
- [Cosign](#cosign)
- [FAQs](#faqs)

## About

This repository contains the source code and build workflows for Ubuntu runner container images. The current automated builds publish Ubuntu 22.04, 24.04, 26.04 and Ubuntu Slim images for the x64/amd64 architecture.
To build an Ubuntu container image locally or in a container-based workflow, see [the Ubuntu container documentation](images/ubuntu-container/README.md).

## Available Images

| Image | Architecture | Included Software | Build Status |
| --- | --- | --- | --- |
| Ubuntu 26.04<br>[![Latest Ubuntu 26.04 image release version](https://img.shields.io/github/v/release/wydler/runner-images-docker?filter=ubuntu26/*)](https://github.com/wydler/runner-images-docker/releases) | x64 | [ubuntu-26.04] | [![Build status of Ubuntu 26.04 image workflow](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-26.04.yml/badge.svg)](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-26.04.yml) |
| Ubuntu 24.04<br>[![Latest Ubuntu 24.04 image release version](https://img.shields.io/github/v/release/wydler/runner-images-docker?filter=ubuntu24/*)](https://github.com/wydler/runner-images-docker/releases) | x64 | [ubuntu-24.04] | [![Build status of Ubuntu 24.04 image workflow](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-24.04.yml/badge.svg)](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-24.04.yml) |
| Ubuntu 22.04<br>[![Latest Ubuntu 22.04 image release version](https://img.shields.io/github/v/release/wydler/runner-images-docker?filter=ubuntu22/*)](https://github.com/wydler/runner-images-docker/releases) | x64 | [ubuntu-22.04] | [![Build status of Ubuntu 22.04 image workflow](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-22.04.yml/badge.svg)](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-22.04.yml) |
| Ubuntu Slim<br>[![Latest Ubuntu Slim image release version](https://img.shields.io/github/v/release/wydler/runner-images-docker?filter=ubuntu-slim*)](https://github.com/wydler/runner-images-docker/releases) | x64 | [ubuntu-slim] | [![Build status of Ubuntu Slim container workflow](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-slim.yml/badge.svg)](https://github.com/wydler/runner-images-docker/actions/workflows/ubuntu_build-image-for-slim.yml) |

### Label scheme

- Versioned tags use the format `ubuntu26-YYYYMMDD.NNNN.1`, `ubuntu24-YYYYMMDD.NNNN.1`, `ubuntu22-YYYYMMDD.NNNN.1`, or `ubuntu-slim-YYYYMMDD.NNNN.1`.
- Stable tags use `ubuntu26-latest`, `ubuntu24-latest`, `ubuntu22-latest`, or `ubuntu-slim-latest`.
- The current automated builds publish x64/amd64 container images.

[ubuntu-26.04]: ./images/ubuntu-container/Ubuntu2604-Readme.md
[ubuntu-24.04]: ./images/ubuntu-container/Ubuntu2404-Readme.md
[ubuntu-22.04]: ./images/ubuntu-container/Ubuntu2204-Readme.md
[ubuntu-slim]: ./images/ubuntu-slim/ubuntu-slim-Readme.md

## Announcements

See notable upcoming changes and image updates in the repository [releases](https://github.com/wydler/runner-images-docker/releases).

## Image Definitions

The images listed above are container images built by this repository, not GitHub-hosted runner VM images. Each Ubuntu version has its own stable `-latest` tag; use a versioned tag or digest to select a specific image.

## Image Releases

*How to best follow along with changes*

1. Find the [latest releases](https://github.com/wydler/runner-images-docker/releases) for this repository.
2. Subscribe to the releases coming out of this repository. See the [notification configuration instructions](https://docs.github.com/en/account-and-profile/managing-subscriptions-and-notifications-on-github/setting-up-notifications/configuring-notifications#configuring-your-watch-settings-for-an-individual-repository).
3. Track builds using the [Ubuntu image workflows](https://github.com/wydler/runner-images-docker/actions).

Publishing workflows are started manually. They create a release with a software report, then promote the versioned image to the corresponding stable tag.

## Software and Image Support

### Support Policy

The Ubuntu images use upstream installers and toolsets with container-specific adaptations. Consult the [software reports](#available-images) for installed versions and the [build documentation](docs/build-container-images.md) for the build and validation process. See the [.NET SDK documentation](docs/dotnet-ubuntu.md) for its installation details.

### Package managers usage

The installers use package managers and third-party repositories as well as direct downloads. See the [Ubuntu installers](images/ubuntu/scripts/build/) and [Ubuntu Slim installers](images/ubuntu-slim/scripts/build/) for the sources used by each image.

### Image Deprecation Policy

Follow the [repository releases](https://github.com/wydler/runner-images-docker/releases) and issues for changes to available container images.

### Preinstallation Policy

Consider these factors when proposing preinstalled software:

- Popularity: widely-used tools and ecosystems will be given priority.
- Latest Technology: recent versions of tools will be given priority.
- Deprecation: end-of-life tools and versions will not be added.
- Licensing: review the tool's license and redistribution requirements.
- Time & Space on the Image: we will evaluate how much time is saved and how much space is used by having the tool pre-installed.
- Support: If a tool requires the support of more than one version, we will consider the cost of this maintenance.

## How to Interact with the Repo

- **Issues**: To file a bug report or request tools to be added or updated, [open an issue](https://github.com/wydler/runner-images-docker/issues/new/choose).
- **Discussions**: If you want to share your thoughts about image configuration, installed software, or bring a new idea, please create a [new discussion](https://github.com/orgs/community/discussions/new?category=actions). Before making a new discussion, please make sure no similar topics were created earlier in the [actions category](https://github.com/orgs/community/discussions/categories/actions).
- For general questions about using the runner images or writing your Actions workflow, please open requests in the [GitHub Community discussion Actions category](https://github.com/orgs/community/discussions/categories/actions).

## Cosign

Cosign is a command-line tool from the [Sigstore](https://www.sigstore.dev/) project used to sign and verify software artifacts such as container images. It enables the digital signing of artifacts to guarantee their origin and integrity. Signed artifacts can be stored in the registry, and verification is possible using public-key/private-key cryptography.

### Installation

```bash
# Install Cosign via package manager (Ubuntu/Debian)
LATEST_VERSION=$(curl https://api.github.com/repos/sigstore/cosign/releases/latest | grep tag_name | cut -d : -f2 | tr -d "v\", ")
curl -O -L "https://github.com/sigstore/cosign/releases/latest/download/cosign_${LATEST_VERSION}_amd64.deb"
sudo dpkg -i cosign_${LATEST_VERSION}_amd64.deb
```

For other installation methods and operating systems, see the [Cosign documentation](https://docs.sigstore.dev/cosign/system_config/installation/).

### Verifying Signatures

To verify the signature of a Docker image, you can use the public key stored in this repository:

```bash
# Download the latest public key
curl -O https://raw.githubusercontent.com/wydler/runner-images-docker/main/cosign.pub

# Verify the signature of a specific image
cosign verify --key cosign.pub docker.io/wydler/runner-images-docker:<IMAGE_TAG> | jq .

# Clean up
rm cosign.pub
```

**Example output of a valid signature:**
```json
{
  "critical": {
    "identity": {
      "docker-reference": "docker.io/wydler/runner-images-docker:ubuntu26-<VERSION>"
    },
    "image": {
      "docker-manifest-digest": "sha256:..."
    },
    "type": "cosign container image signature"
  },
  "optional": null
}
```

**Verification steps performed:**
- The cosign claims were validated
- Existence of the claims in the transparency log was verified offline
- The signatures were verified against the specified public key

For more information about Cosign and signature verification, see the [Sigstore documentation](https://docs.sigstore.dev/cosign/).

## FAQs

<details>
   <summary><b><i>Which container images are currently available?</b></i></summary>

The automated builds currently publish Ubuntu 22.04, 24.04, 26.04 and Ubuntu Slim container images for x64/amd64. Versioned tags and stable `-latest` tags are listed in [Available Images](#available-images).

</details>

<details>
   <summary><b><i>What image version is used in my build?</b></i></summary>

   Pin an image digest for reproducible image selection. Current software inventories are available in the [Ubuntu container reports](images/ubuntu-container/) and the [Ubuntu Slim report](images/ubuntu-slim/ubuntu-slim-Readme.md); published versions and their reports are listed in [GitHub Releases](https://github.com/wydler/runner-images-docker/releases).
</details>

<details>
   <summary><b><i>Looking for other Linux distributions?</b></i></summary>

   The automated container builds support Ubuntu releases only. Create a custom container from [the Ubuntu Slim Dockerfile](images/ubuntu-slim/Dockerfile) or the container documentation if you need additional distributions or packages.
</details>

<details>
   <summary><b><i>Does this repository build macOS or Windows container images?</b></i></summary>

   No. This repository builds and publishes Ubuntu-based container images only.
</details>

<details>
   <summary><b><i>How are tools selected for the images?</b></i></summary>

Some tools are resolved at build time; others are pinned in the toolset. See the [Preinstallation Policy](#preinstallation-policy) and the image reports for details.
</details>

<details>
   <summary><b><i>How do I request that a new tool be pre-installed on the image?</b></i></summary>
Please create an issue and get an approval from us to add this tool to the image before creating the pull request.
</details>

<details>
   <summary><b><i>What branch should I use to build custom image?</b></i></summary>
We strongly encourage customers to build their own images using the main branch.
This repository contains multiple branches and releases that serve as document milestones to reflect what software is installed in the images at certain point of time. Current builds are not idempotent and if one tries to build a runner image using the specific tag it is not guaranteed that the build will succeed.
</details>
