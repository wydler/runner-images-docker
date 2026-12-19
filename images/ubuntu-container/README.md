# Ubuntu runner container

The container build copies the Ubuntu image installers, helpers, tests, toolsets, and Packer build templates directly from `images/ubuntu/`. It selects the same build sequence for each Ubuntu version and architecture from the matching upstream template. Review newly cherry-picked template steps for VM-specific assumptions before relying on them in a container build.

The [Ubuntu container test workflow](../../.github/workflows/docker-images.yml) builds and tests the Ubuntu version and architecture matrix on matching pull requests, except those from `releases/` branches.
When started manually, you can select one Ubuntu version or test all versions. The architectures are always taken from the `REGISTRY_PLATFORMS` repository variable.
Full-image tests use self-hosted Linux runners and enable QEMU for ARM64 builds; native architecture runners are preferable, particularly for ARM64.
The separate [Ubuntu Slim test workflow](../../.github/workflows/docker-images-slim.yml) runs on matching pull requests and can also be started manually. It uses a GitHub-hosted Ubuntu runner and the same `REGISTRY_PLATFORMS` repository variable.

Container-specific replacements and Pester tests live under `scripts/installers/`, `scripts/helpers/`, and `scripts/tests/`. Docker overlays installer/helper replacements on the copied Ubuntu files.
Container Pester tests replace only checks that need container-specific service startup, Docker or Podman runtime, or a non-root Homebrew user.
Docker daemon and Podman runtime tests run in the privileged smoke test because nested container operations are not permitted during a Docker build.

The apt installer overlay maps the virtual `netcat` package in the toolset to `netcat-traditional`, which provides the `netcat` command expected by the upstream apt test.
For Ubuntu 22.04 amd64, the container build installs `iptables` before the upstream container-tools installer uses `dpkg` to install CNI plugins. The installer runs with its intended error handling so dependency failures stop the build.

VM-only steps such as Azure-specific apt mock/mirror setup, systemd limit and snap configuration, VM cleanup, and post-build validation are intentionally not run in containers. A container-safe apt mirror configuration and service checks replace the relevant behavior without modifying upstream files.

When an upstream change affects a replaced script or test, cherry-pick the upstream change as usual, then port relevant behavior into the matching container overlay. Changes to other Ubuntu installers, tests, templates, and toolsets flow into the container build automatically.

The image installs the same toolset selected from `images/ubuntu/toolsets/`. Rootful Docker-in-Docker starts at container runtime; run the image with `--privileged`.
Ubuntu 24.04 and 26.04 also pull the same Docker images cached by the VM build, so those container starts require registry access and take longer.
Runner registration is intentionally separate and can be added through a runtime entrypoint integration later.

Docker and containerd use volumes at `/var/lib/docker` and `/var/lib/containerd` so nested image layers do not depend on creating whiteouts on the container's overlay filesystem. Docker creates anonymous volumes by default; `docker run --rm` removes them when the container exits. Use dedicated named volumes if Docker-in-Docker data must persist, and allow additional disk space for pulled images.

Each successful image build writes the Docker-reported local image size, in human-readable units and bytes, to that matrix job's GitHub Actions summary. This is the size of the uncompressed image layers, not the compressed size used for registry storage or transfer.

The test workflow does not generate or upload software reports. The release workflow uses the Ubuntu VM report generator to produce `Ubuntu2604-Readme.md` and `Ubuntu2604-Report.json` for Ubuntu 26.04 amd64.
Container-specific report modules replace VM service status and startup notes; review these overlays when updating the upstream generator.
The report describes the container, not the host VM: its kernel is the host kernel, and systemd services do not run as they do on the VM image.
Ubuntu Slim uses `ubuntu-slim-Readme.md` and `ubuntu-slim-Report.json` for amd64; ARM64 reports use `ubuntu-slim-arm64-Readme.md` and `ubuntu-slim-arm64-Report.json`. This keeps the architecture inventories separate while preserving the default amd64 filenames.

## Publishing a container release

Run the [Ubuntu 26.04 container publishing workflow](../../.github/workflows/ubuntu_build-image-for-26.04.yml) manually from the repository's default branch.
It builds and pushes an amd64 image, runs runtime validation, generates a software report, signs the image by digest, compares reports, creates and merges a report-update pull request,
creates a GitHub release with the JSON report, and promotes the image to a stable tag.
The metadata workflow derives the Ubuntu version from the selected OS and passes it to the Docker build.
After promoting the stable tag, the shared publish workflow updates the Docker Hub repository description from [`docs/dockerhub-readme.md`](../../docs/dockerhub-readme.md).

The release workflow commits the generated Markdown and JSON reports to its report-update branch. The test jobs skip pull requests from `releases/` branches, and merging the reports does not trigger the test workflow.

GitHub release tags follow `ubuntu26/YYYYMMDD.NNNN.1`.
Docker Hub gets a versioned tag such as `ubuntu26-YYYYMMDD.NNNN.1` and the stable tag `ubuntu26-latest`.
Ubuntu Slim uses a versioned tag such as `ubuntu-slim-YYYYMMDD.NNNN.1` and stable tags `ubuntu-slim-latest` for amd64 and `ubuntu-slim-arm64-latest` for arm64.
For arm64, versioned tags include the architecture, for example `ubuntu26-arm64-YYYYMMDD.NNNN.1` and `ubuntu-slim-arm64-YYYYMMDD.NNNN.1`.

Configure these repository Actions variables:

| Variable | Example | Purpose |
| --- | --- | --- |
| `REGISTRY` | `docker.io` | Docker Hub registry used for image publishing. |
| `REGISTRY_ACCOUNT` | `your-dockerhub-account` | Docker Hub account or organization. |
| `REGISTRY_REPO` | `runner-images-docker` | Docker Hub image repository. |
| `REGISTRY_PLATFORMS` | `amd64` | Architectures used by the test and release workflows. The test workflow accepts a comma-separated list such as `amd64,arm64`, but release metadata accepts only one architecture. Set this to `amd64` for the 26.04 release. |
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
| `DOCKERHUB_TOKEN` | Docker Hub access token with read, write, and delete permissions for the repository; the publishing workflow also uses it to update the Docker Hub description. |
| `COSIGN_PRIVATE_KEY` | Cosign private key matching the public key in the repository's `cosign.pub`. |
| `COSIGN_PUBLIC_KEY` | Public key secret created by the Cosign key-generation workflow. |
| `COSIGN_PASSWORD` | Password for the Cosign private key. |

Run the [Cosign key-generation workflow](../../.github/workflows/tools_cosign_generate-keys.yml) manually to create a key pair and open a pull request containing the public key. Keep `COSIGN_OVERWRITE` set to `0` during normal operation; set it to `1` only when intentionally rotating the key pair. The workflow resets the variable to `0` after generation.

The separate [Ubuntu Slim publishing workflow](../../.github/workflows/ubuntu_build-image-for-slim.yml) uses Ubuntu `24.04` as its base.

The release workflow currently supports Docker Hub because its failure cleanup deletes image tags through the Docker Hub API.
The 26.04 release build requires an amd64 self-hosted Linux runner labeled `ubuntu-26.04`, with Docker and enough disk space for the full image and Docker-in-Docker tests.
Failures before release trigger cleanup of the temporary branch and image tag. A publish failure after a GitHub release leaves the signed versioned tag in place for investigation and retry.

To generate a report locally from an existing image, run `bash images/ubuntu-container/generate-software-report.sh ubuntu-container:26.04-amd64 /path/to/output` from the repository root.
This starts the image with `--privileged` for Docker-in-Docker and may pull the images described above.
Compare its Markdown report with the corresponding `images/ubuntu-container/Ubuntu*-Readme.md`, or use `helpers/software-report-base/Calculate-ImagesDifference.ps1` with JSON reports from both images.
Matching generator structure supports comparison but does not itself prove tool parity; the VM source tree contains Markdown reports but not the corresponding JSON reports.
