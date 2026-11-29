# Ubuntu runner container

The container build copies the Ubuntu image installers, helpers, tests, toolsets, and Packer build templates directly from `images/ubuntu/`. It selects the same build sequence for each Ubuntu version and architecture from the matching upstream template. Review newly cherry-picked template steps for VM-specific assumptions before relying on them in a container build.

The [Test Docker Images workflow](../../.github/workflows/docker-images.yml) builds and tests the full Ubuntu version and architecture matrix on matching pushes and pull requests. When started manually, you can select one Ubuntu version or test all versions. The architectures are always taken from the `REGISTRY_ARCHITECTURES` repository variable. Full-image tests use self-hosted Linux runners and enable QEMU for ARM64 builds; native architecture runners are preferable, particularly for ARM64. The Slim test uses a GitHub-hosted Ubuntu runner.

Container-specific replacements and Pester tests live under `scripts/installers/`, `scripts/helpers/`, and `scripts/tests/`. Docker overlays installer/helper replacements on the copied Ubuntu files. Container Pester tests replace only checks that need container-specific service startup, Docker or Podman runtime, or a non-root Homebrew user. Docker daemon and Podman runtime tests run in the privileged smoke test because nested container operations are not permitted during a Docker build.

The apt installer overlay maps the virtual `netcat` package in the toolset to `netcat-traditional`, which provides the `netcat` command expected by the upstream apt test.
For Ubuntu 22.04 amd64, the container build installs `iptables` before the upstream container-tools installer uses `dpkg` to install CNI plugins. The installer runs with its intended error handling so dependency failures stop the build.

VM-only steps such as Azure-specific apt mock/mirror setup, systemd limit and snap configuration, VM cleanup, and post-build validation are intentionally not run in containers. A container-safe apt mirror configuration and service checks replace the relevant behavior without modifying upstream files.

When an upstream change affects a replaced script or test, cherry-pick the upstream change as usual, then port relevant behavior into the matching container overlay. Changes to other Ubuntu installers, tests, templates, and toolsets flow into the container build automatically.

The image installs the same toolset selected from `images/ubuntu/toolsets/`. Rootful Docker-in-Docker starts at container runtime; run the image with `--privileged`. Ubuntu 24.04 and 26.04 also pull the same Docker images cached by the VM build, so those container starts require registry access and take longer. Runner registration is intentionally separate and can be added through a runtime entrypoint integration later.

Docker and containerd use volumes at `/var/lib/docker` and `/var/lib/containerd` so nested image layers do not depend on creating whiteouts on the container's overlay filesystem. Docker creates anonymous volumes by default; `docker run --rm` removes them when the container exits. Use dedicated named volumes if Docker-in-Docker data must persist, and allow additional disk space for pulled images.

Each successful image build writes the Docker-reported local image size, in human-readable units and bytes, to that matrix job's GitHub Actions summary. This is the size of the uncompressed image layers, not the compressed size used for registry storage or transfer.

The test workflow does not generate or upload software reports. The release workflow generates reports using the Ubuntu VM report generator for each configured architecture and uploads them together as a workflow artifact. The reports include files such as `ubuntu-container-26.04-amd64-Readme.md` and `ubuntu-container-26.04-amd64-Readme.json`. Container-specific report modules replace VM service status and startup notes; review these overlays when updating the upstream generator. The report describes the container, not the host VM: its kernel is the host kernel, and systemd services do not run as they do on the VM image.

## Publishing a container release

Run the [Ubuntu Full publishing workflow](../../.github/workflows/ubuntu_build-template-for-full.yml) manually from the repository's default branch and select an Ubuntu version. It reads the comma-separated architecture list from `REGISTRY_ARCHITECTURES`, builds and pushes those platforms together with Buildx under a versioned tag, then runs runtime validation and generates software reports for each architecture. The workflow signs the image by digest, compares the reports, creates and merges a report-update pull request, creates a GitHub release with the JSON reports, and promotes the image to its OS-specific stable tag.

The release workflow commits the generated Markdown and JSON reports to its report-update branch. Merging report changes into `main` triggers the test workflow because it watches `images/ubuntu-container/**`.

Each container release is independent. GitHub release tags follow `ubuntu-container26/YYYYMMDD.NNNN.1`; Docker Hub gets an immutable tag such as `ubuntu26-YYYYMMDD.NNNN.1` and a stable tag such as `ubuntu26-latest`. The immutable tag points to a multi-platform manifest containing every architecture in `REGISTRY_ARCHITECTURES`, so Docker selects the matching platform automatically. Ubuntu versions have separate stable tags, such as `ubuntu24-latest` and `ubuntu26-latest`; Ubuntu Slim uses `ubuntu-slim-latest`. Both publishing workflows use the same configured `REGISTRY_REPO`.

Configure these repository Actions variables:

| Variable | Example | Purpose |
| --- | --- | --- |
| `REGISTRY` | `docker.io` | Docker Hub registry used for image publishing and cleanup. |
| `REGISTRY_ACCOUNT` | `your-dockerhub-account` | Docker Hub account or organization. |
| `REGISTRY_REPO` | `runner-images-docker` | Docker Hub image repository. |
| `REGISTRY_ARCHITECTURES` | `amd64` | Comma-separated architectures to build and publish together, such as `amd64,arm64`. |
| `REGISTRY_REPO_TAG_CACHE_NAME` | `buildcache` | Docker Hub tag used by Buildx to import and export the shared build cache. |
| `COSIGN_OVERWRITE` | `0` | Prevents replacing an existing Cosign key pair. Set to `1` only when intentionally generating a replacement. |

Configure these repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `GH_APP_RID_ID` | GitHub App client ID used to create branches, pull requests, and releases. |
| `GH_APP_RID_PRIVATE_KEY` | Corresponding GitHub App private key. The App needs repository contents and pull-request write access. |
| `GH_APP_COS_ID` | GitHub App client ID used by the Cosign key-generation workflow. |
| `GH_APP_COS_PRIVATE_KEY` | Corresponding GitHub App private key. The App needs contents and pull-request write access, plus Actions read/write access for repository secrets and variables. |
| `DOCKERHUB_USERNAME` | Docker Hub account used to push and clean up image tags. |
| `DOCKERHUB_TOKEN` | Docker Hub access token with repository write access. |
| `COSIGN_PRIVATE_KEY` | Cosign private key matching the public key in the repository's `cosign.pub`. |
| `COSIGN_PUBLIC_KEY` | Public key secret created by the Cosign key-generation workflow. |
| `COSIGN_PASSWORD` | Password for the Cosign private key. |

Run the [Cosign key-generation workflow](../../.github/workflows/tools_cosign_generate-keys.yml) manually to create a key pair and open a pull request containing the public key. Keep `COSIGN_OVERWRITE` set to `0` during normal operation; set it to `1` only when intentionally rotating the key pair. The workflow resets the variable to `0` after generation.

Run the [Ubuntu Slim publishing workflow](../../.github/workflows/ubuntu_build-template-for-slim.yml) manually. Its base is currently fixed at Ubuntu `24.04`; it uses the same `REGISTRY_ARCHITECTURES` list as the full image workflow. It publishes an immutable tag such as `ubuntu-slim-YYYYMMDD.NNNN.1` and promotes the configured platforms to `ubuntu-slim-latest`.

The release workflow currently supports Docker Hub because its failure cleanup deletes image tags through the Docker Hub API. Full-image build and test jobs require self-hosted Linux runners labeled `ubuntu-22_04`, `ubuntu-24_04`, or `ubuntu-26_04`; the workflow selects the label matching the target image version. The Slim release build uses a self-hosted runner labeled `ubuntu-24_04`, matching its base image. Configure each label only on runners running that Ubuntu version. QEMU supports cross-architecture builds; native architecture runners are preferable, particularly for ARM64. Failures before release trigger cleanup of the temporary branch and image tag. A publish failure after a GitHub release leaves the signed immutable tag in place for investigation and retry.

To generate a report locally from an existing image, run `bash images/ubuntu-container/generate-software-report.sh ubuntu-container:26.04-amd64 /path/to/output` from the repository root. This starts the image with `--privileged` for Docker-in-Docker and may pull the images described above. Compare its Markdown report with the corresponding `images/ubuntu/Ubuntu*-Readme.md`, or use `helpers/software-report-base/Calculate-ImagesDifference.ps1` with JSON reports from both images. Matching generator structure supports comparison but does not itself prove tool parity; the VM source tree contains Markdown reports but not the corresponding JSON reports.
