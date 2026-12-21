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

You can read the [full announcement from .NET team here](https://github.com/dotnet/core/discussions/9258). We'll briefly summarize how this change may impact users of the image.

New Ubuntu 24.04 image builds no longer preinstall .NET 9 on x64 or arm64. If your workflow still needs it, use [`setup-dotnet`](https://github.com/actions/setup-dotnet) with `dotnet-version: '9.0.x'`.

### [`Feature Bands`](https://learn.microsoft.com/dotnet/core/porting/versioning-sdk-msbuild-vs)

Going forward only the `1xx` feature band will be present in the image as Ubuntu only build and publish this band.

> Most distros, including Ubuntu, stick to the .1xx feature band for the lifetime of a major .NET version. They make this choice because .1xx is (effectively) the "compatibility band". Higher bands can have breaking changes.
> This means there will no longer be packages available for .2xx and later feature bands. Such packages have been exclusively available from Microsoft. If users see an incompatibility between .1xx and higher feature bands, we ask that you please report it in the dotnet/sdk repo. [link: dotnet/core discussion](https://github.com/dotnet/core/discussions/9258)

If you need a higher feature band for your Actions the recommendation is to use the [`setup-dotnet`](https://github.com/actions/setup-dotnet) action to install the desired version.

### .NET MAUI

.NET MAUI is [not included](https://github.com/dotnet/core/discussions/9258#discussioncomment-9548857) in the Ubuntu .NET package. There is work [ongoing to fix.](https://github.com/dotnet/core/discussions/9258#discussioncomment-9548857)

You should be able to resolve this by using the [`setup-dotnet`](https://github.com/actions/setup-dotnet) action to install the desired version.
