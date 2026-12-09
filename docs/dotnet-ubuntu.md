# Ubuntu .NET SDK Versions

Ubuntu 22.04, 24.04, and 26.04 use the same .NET SDK installation process. The image installer reads the versions from the matching Ubuntu toolset and downloads the SDK releases from the official `.NET` release metadata and installer.

The installed SDK versions are listed in the software reports:

- [Ubuntu 22.04](../images/ubuntu-container/Ubuntu2204-Readme.md)
- [Ubuntu 24.04](../images/ubuntu-container/Ubuntu2404-Readme.md)
- [Ubuntu 26.04](../images/ubuntu-container/Ubuntu2604-Readme.md)

To list installed runtime versions, run `dotnet --list-runtimes` inside the container.

## Installation Source

The [dotnet-install script](https://dot.net/v1/dotnet-install.sh) installs the SDKs under `/usr/share/dotnet`. The executable is then linked to `/usr/bin/dotnet`.

This repository does not install Ubuntu distribution .NET packages. If you need a specific SDK or feature band that is not present in the image, use the [`setup-dotnet`](https://github.com/actions/setup-dotnet) action.

## Feature Bands

The installer selects the latest stable SDK patch from the available feature bands for each configured major/minor .NET version. Preview and release-candidate SDKs are excluded. The installer also applies a compatibility workaround for SDK 10.0.103.
