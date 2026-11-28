# Ubuntu runner container

The container build copies the Ubuntu image installers, helpers, tests, toolsets, and Packer build templates directly from `images/ubuntu/`. It selects the same build sequence for each Ubuntu version and architecture from the matching upstream template. Review newly cherry-picked template steps for VM-specific assumptions before relying on them in a container build.

The `Test Ubuntu Container Images` workflow builds the full version and architecture matrix on pushes and pull requests. When started manually, the defaults are also the full matrix; choose one Ubuntu version and architecture to build only that image. Self-hosted runners must have the default `X64` or `ARM64` architecture label so jobs run on a matching native runner.

Container-specific replacements and Pester tests live under `scripts/installers/`, `scripts/helpers/`, and `scripts/tests/`. Docker overlays installer/helper replacements on the copied Ubuntu files. Container Pester tests replace only checks that need container-specific service startup, Docker or Podman runtime, or a non-root Homebrew user. Docker daemon and Podman runtime tests run in the privileged smoke test because nested container operations are not permitted during a Docker build.

The apt installer overlay maps the virtual `netcat` package in the toolset to `netcat-traditional`, which provides the `netcat` command expected by the upstream apt test.
For Ubuntu 22.04 amd64, the container build installs `iptables` before the upstream container-tools installer uses `dpkg` to install CNI plugins. The installer runs with its intended error handling so dependency failures stop the build.

VM-only steps such as Azure-specific apt mock/mirror setup, systemd limit and snap configuration, VM cleanup, and post-build validation are intentionally not run in containers. A container-safe apt mirror configuration and service checks replace the relevant behavior without modifying upstream files.

When an upstream change affects a replaced script or test, cherry-pick the upstream change as usual, then port relevant behavior into the matching container overlay. Changes to other Ubuntu installers, tests, templates, and toolsets flow into the container build automatically.

The image installs the same toolset selected from `images/ubuntu/toolsets/`. Rootful Docker-in-Docker starts at container runtime; run the image with `--privileged`. Ubuntu 24.04 and 26.04 also pull the same Docker images cached by the VM build, so those container starts require registry access and take longer. Runner registration is intentionally separate and can be added through a runtime entrypoint integration later.

Each successful image build writes the Docker-reported local image size, in human-readable units and bytes, to that matrix job's GitHub Actions summary. This is the size of the uncompressed image layers, not the compressed size used for registry storage or transfer.
