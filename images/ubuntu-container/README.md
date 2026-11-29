# Ubuntu runner container

The container build copies the Ubuntu image installers, helpers, tests, toolsets, and Packer build templates directly from `images/ubuntu/`. It selects the same build sequence for each Ubuntu version and architecture from the matching upstream template. Review newly cherry-picked template steps for VM-specific assumptions before relying on them in a container build.

The `Test Ubuntu Container Images` workflow builds the full version and architecture matrix on pushes and pull requests. When started manually, the defaults are also the full matrix; choose one Ubuntu version and architecture to build only that image. The workflow runs on a self-hosted Linux runner and enables QEMU for cross-architecture builds; native architecture runners are preferable, particularly for ARM64.

Container-specific replacements and Pester tests live under `scripts/installers/`, `scripts/helpers/`, and `scripts/tests/`. Docker overlays installer/helper replacements on the copied Ubuntu files. Container Pester tests replace only checks that need container-specific service startup, Docker or Podman runtime, or a non-root Homebrew user. Docker daemon and Podman runtime tests run in the privileged smoke test because nested container operations are not permitted during a Docker build.

The apt installer overlay maps the virtual `netcat` package in the toolset to `netcat-traditional`, which provides the `netcat` command expected by the upstream apt test.
For Ubuntu 22.04 amd64, the container build installs `iptables` before the upstream container-tools installer uses `dpkg` to install CNI plugins. The installer runs with its intended error handling so dependency failures stop the build.

VM-only steps such as Azure-specific apt mock/mirror setup, systemd limit and snap configuration, VM cleanup, and post-build validation are intentionally not run in containers. A container-safe apt mirror configuration and service checks replace the relevant behavior without modifying upstream files.

When an upstream change affects a replaced script or test, cherry-pick the upstream change as usual, then port relevant behavior into the matching container overlay. Changes to other Ubuntu installers, tests, templates, and toolsets flow into the container build automatically.

The image installs the same toolset selected from `images/ubuntu/toolsets/`. Rootful Docker-in-Docker starts at container runtime; run the image with `--privileged`. Ubuntu 24.04 and 26.04 also pull the same Docker images cached by the VM build, so those container starts require registry access and take longer. Runner registration is intentionally separate and can be added through a runtime entrypoint integration later.

Docker and containerd use volumes at `/var/lib/docker` and `/var/lib/containerd` so nested image layers do not depend on creating whiteouts on the container's overlay filesystem. Docker creates anonymous volumes by default; `docker run --rm` removes them when the container exits. Use dedicated named volumes if Docker-in-Docker data must persist, and allow additional disk space for pulled images.

Each successful image build writes the Docker-reported local image size, in human-readable units and bytes, to that matrix job's GitHub Actions summary. This is the size of the uncompressed image layers, not the compressed size used for registry storage or transfer.

After a successful build and runtime test, the workflow generates a software report using the Ubuntu VM report generator. It writes files such as `ubuntu-container-26.04-amd64-Readme.md` and `ubuntu-container-26.04-amd64-Readme.json` directly to `images/ubuntu-container/` in the runner workspace, then uploads them as a version- and architecture-specific artifact. The test workflow does not commit these reports; the release workflow commits them to its temporary branch for the report-update pull request. Container-specific report modules replace VM service status and startup notes; review these overlays when updating the upstream generator. The report describes the container, not the host VM: its kernel is the host kernel, and systemd services do not run as they do on the VM image.

## Publishing a container release

Run the [`Ubuntu Container - Build and release` workflow](../../.github/workflows/ubuntu_build-template-for-container.yml) manually from the repository's default branch and select one Ubuntu version and architecture. It builds and pushes the image with Buildx, then runs the shared `test.sh` runtime validation against that prebuilt image. After validation, it signs the image by digest, generates and compares its software report, creates a report-update pull request, merges it, creates a GitHub release, and promotes the image to its version-and-architecture tag. The generated Markdown and JSON reports are committed only by this release workflow; the regular test workflow continues to upload reports as artifacts.

Each container release is independent. GitHub release tags follow `ubuntu-container26-amd64/YYYYMMDD.NNNN.1`; Docker Hub gets an immutable tag such as `26.04-amd64-YYYYMMDD.NNNN.1` and a moving version-and-architecture tag such as `26.04-amd64`. The container workflow intentionally does not publish a global `latest` tag, which could otherwise point at whichever Ubuntu version or architecture happened to finish last. The separate [Ubuntu Slim publishing workflow](../../.github/workflows/ubuntu_build-template-for-slim.yml) publishes the `latest` tag for Ubuntu Slim. Both publishing workflows use the same configured `REGISTRY_REPO`.

Configure these repository Actions variables:

| Variable | Example | Purpose |
| --- | --- | --- |
| `REGISTRY` | `docker.io` | Docker Hub registry used for image publishing and cleanup. |
| `REGISTRY_ACCOUNT` | `your-dockerhub-account` | Docker Hub account or organization. |
| `REGISTRY_REPO` | `ubuntu-container` | Docker Hub image repository. |
| `REGISTRY_REPO_TAG_CACHE_NAME` | `buildcache` | Docker Hub tag used by Buildx to import and export the shared build cache. |
| `REGISTRY_PLATFORMS` | `linux/amd64` | Single platform selected by the Ubuntu Slim publishing workflow. |

Configure these repository Actions secrets:

| Secret | Purpose |
| --- | --- |
| `GH_APP_RIHC_ID` | GitHub App client ID used to create branches, pull requests, and releases. |
| `GH_APP_RIHC_PRIVATE_KEY` | Corresponding GitHub App private key. The App needs repository contents and pull-request write access. |
| `DOCKERHUB_USERNAME` | Docker Hub account used to push and clean up image tags. |
| `DOCKERHUB_TOKEN` | Docker Hub access token with repository write access. |
| `COSIGN_PRIVATE_KEY` | Cosign private key matching the public key in the repository's `cosign.pub`. |
| `COSIGN_PASSWORD` | Password for the Cosign private key. |

The release workflow currently supports Docker Hub because its failure cleanup deletes image tags through the Docker Hub API. Build jobs use the configured self-hosted Linux runner and QEMU for cross-architecture builds; native architecture runners are preferable, particularly for ARM64. Failures before release trigger cleanup of the temporary branch and image tag. A publish failure after a GitHub release leaves the signed immutable tag in place for investigation and retry.

To generate a report locally from an existing image, run `bash images/ubuntu-container/generate-software-report.sh ubuntu-container:26.04-amd64 /path/to/output` from the repository root. This starts the image with `--privileged` for Docker-in-Docker and may pull the images described above. Compare its Markdown report with the corresponding `images/ubuntu/Ubuntu*-Readme.md`, or use `helpers/software-report-base/Calculate-ImagesDifference.ps1` with JSON reports from both images. Matching generator structure supports comparison but does not itself prove tool parity; the VM source tree contains Markdown reports but not the corresponding JSON reports.
