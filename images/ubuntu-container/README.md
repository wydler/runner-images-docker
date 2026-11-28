# Ubuntu runner container

The container build copies the Ubuntu image installers, helpers, tests, toolsets, and Packer build templates directly from `images/ubuntu/`. It selects the same build sequence for each Ubuntu version and architecture from the matching upstream template. Review newly cherry-picked template steps for VM-specific assumptions before relying on them in a container build.

The `Test Ubuntu Container Images` workflow builds the full version and architecture matrix on pushes and pull requests. When started manually, the defaults are also the full matrix; choose one Ubuntu version and architecture to build only that image. Self-hosted runners must have the default `X64` or `ARM64` architecture label so jobs run on a matching native runner.

Container-specific replacements and Pester tests live under `scripts/installers/`, `scripts/helpers/`, and `scripts/tests/`. Docker overlays installer/helper replacements on the copied Ubuntu files. Container Pester tests replace only checks that need container-specific service startup, Docker or Podman runtime, or a non-root Homebrew user. Docker daemon and Podman runtime tests run in the privileged smoke test because nested container operations are not permitted during a Docker build.

The apt installer overlay maps the virtual `netcat` package in the toolset to `netcat-traditional`, which provides the `netcat` command expected by the upstream apt test.
For Ubuntu 22.04 amd64, the container build installs `iptables` before the upstream container-tools installer uses `dpkg` to install CNI plugins. The installer runs with its intended error handling so dependency failures stop the build.

VM-only steps such as Azure-specific apt mock/mirror setup, systemd limit and snap configuration, VM cleanup, and post-build validation are intentionally not run in containers. A container-safe apt mirror configuration and service checks replace the relevant behavior without modifying upstream files.

When an upstream change affects a replaced script or test, cherry-pick the upstream change as usual, then port relevant behavior into the matching container overlay. Changes to other Ubuntu installers, tests, templates, and toolsets flow into the container build automatically.

The image installs the same toolset selected from `images/ubuntu/toolsets/`. Rootful Docker-in-Docker starts at container runtime; run the image with `--privileged`. Ubuntu 24.04 and 26.04 also pull the same Docker images cached by the VM build, so those container starts require registry access and take longer. Runner registration is intentionally separate and can be added through a runtime entrypoint integration later.

Docker and containerd use volumes at `/var/lib/docker` and `/var/lib/containerd` so nested image layers do not depend on creating whiteouts on the container's overlay filesystem. Docker creates anonymous volumes by default; `docker run --rm` removes them when the container exits. Use dedicated named volumes if Docker-in-Docker data must persist, and allow additional disk space for pulled images.

Each successful image build writes the Docker-reported local image size, in human-readable units and bytes, to that matrix job's GitHub Actions summary. This is the size of the uncompressed image layers, not the compressed size used for registry storage or transfer.

After a successful build and runtime test, the workflow generates a software report using the Ubuntu VM report generator. It writes files such as `ubuntu-container-26.04-amd64-Readme.md` and `ubuntu-container-26.04-amd64-Readme.json` directly to `images/ubuntu-container/` in the runner workspace, then uploads them as a version- and architecture-specific artifact. Reports are not committed; the runner workspace can be cleaned between jobs. Container-specific report modules replace VM service status and startup notes; review these overlays when updating the upstream generator. The report describes the container, not the host VM: its kernel is the host kernel, and systemd services do not run as they do on the VM image.

To generate a report locally from an existing image, run `bash images/ubuntu-container/generate-software-report.sh ubuntu-container:26.04-amd64 /path/to/output` from the repository root. This starts the image with `--privileged` for Docker-in-Docker and may pull the images described above. Compare its Markdown report with the corresponding `images/ubuntu/Ubuntu*-Readme.md`, or use `helpers/software-report-base/Calculate-ImagesDifference.ps1` with JSON reports from both images. Matching generator structure supports comparison but does not itself prove tool parity; the repository contains VM Markdown reports, not the corresponding generated JSON files.
