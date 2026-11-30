# syntax=docker/dockerfile:1.7

ARG UBUNTU_VERSION=26.04

FROM ubuntu:${UBUNTU_VERSION}

ARG UBUNTU_VERSION
ARG TARGETARCH
ARG IMAGE_VERSION=dev
ARG IMAGE_OWNER=GitHub

ENV DEBIAN_FRONTEND=noninteractive \
    HELPER_SCRIPTS=/imagegeneration/helpers \
    INSTALLER_SCRIPT_FOLDER=/imagegeneration/installers \
    IMAGE_FOLDER=/imagegeneration \
    IMAGEDATA_FILE=/imagegeneration/imagedata.json \
    AGENT_TOOLSDIRECTORY=/opt/hostedtoolcache \
    IMAGE_VERSION=${IMAGE_VERSION} \
    IMAGE_OS=Linux \
    IMAGE_TARGET_PLATFORM=GitHub \
    IMAGE_OWNER=${IMAGE_OWNER} \
    IMAGE_UBUNTU_VERSION=${UBUNTU_VERSION} \
    IMAGE_ARCH=${TARGETARCH}

COPY ubuntu/toolsets/ /tmp/ubuntu-toolsets/
COPY ubuntu/scripts/build/ /imagegeneration/installers/
COPY ubuntu/scripts/helpers/ /imagegeneration/helpers/
COPY ubuntu/scripts/helpers/install.sh /imagegeneration/helpers/install-upstream.sh
COPY ubuntu/scripts/helpers/invoke-tests.sh /imagegeneration/helpers/invoke-tests-upstream.sh
COPY ubuntu/scripts/tests/ /imagegeneration/tests/
COPY ubuntu-container/scripts/install-runner-tools.sh /usr/local/lib/runner-image/
COPY ubuntu-container/scripts/configure-container-environment.sh /usr/local/lib/runner-image/
COPY ubuntu-container/scripts/installers/ /imagegeneration/installers/
COPY ubuntu-container/scripts/helpers/ /imagegeneration/helpers/
COPY ubuntu-container/scripts/tests/*.Tests.ps1 /imagegeneration/tests/
COPY ubuntu-container/scripts/tests/*.sh /usr/local/lib/runner-image/tests/
COPY ubuntu/templates/ /imagegeneration/templates/
COPY ubuntu-container/entrypoint.sh /usr/local/sbin/runner-entrypoint

# The official Ubuntu base has no runner-image build environment; bootstrap only what the
# existing Ubuntu installers need before handing off to their normal toolset-driven flow.
RUN --mount=type=secret,id=api_pat,required=false \
    mkdir -p /usr/local/share/runner-image /usr/sbin /etc/apt/apt.conf.d /etc/sudoers.d \
    && printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod +x /usr/sbin/policy-rc.d \
    && useradd --create-home --shell /bin/bash imagebuilder \
    && printf 'imagebuilder ALL=(ALL) NOPASSWD:ALL\n' > /etc/sudoers.d/imagebuilder \
    && chmod 0440 /etc/sudoers.d/imagebuilder \
    && printf 'APT::Get::Assume-Yes "true";\n' > /etc/apt/apt.conf.d/90assumeyes \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gnupg jq libicu-dev lsb-release sudo wget \
    && case "${UBUNTU_VERSION}" in \
         22.04) toolset_version=2204 ;; \
         24.04) toolset_version=2404 ;; \
         26.04) toolset_version=2604 ;; \
         *) echo "Unsupported Ubuntu version: ${UBUNTU_VERSION}" >&2; exit 1 ;; \
       esac \
    && case "${TARGETARCH}" in \
         amd64) toolset_arch_suffix="" ;; \
         arm64) toolset_arch_suffix="-arm64" ;; \
         *) echo "Unsupported target architecture: ${TARGETARCH}" >&2; exit 1 ;; \
       esac \
    && toolset="/tmp/ubuntu-toolsets/toolset-${toolset_version}${toolset_arch_suffix}.json" \
    && test -f "${toolset}" \
    && jq -e 'type == "object"' "${toolset}" >/dev/null \
    && cp "${toolset}" /usr/local/share/runner-image/toolset.json \
    && cp "${toolset}" /imagegeneration/installers/toolset.json \
    && chmod +x /imagegeneration/installers/*.sh /imagegeneration/helpers/*.sh /usr/local/lib/runner-image/*.sh /usr/local/lib/runner-image/tests/*.sh /usr/local/sbin/runner-entrypoint \
    && API_PAT="$(cat /run/secrets/api_pat 2>/dev/null || true)" SUDO_USER=root /usr/local/lib/runner-image/install-runner-tools.sh \
    && userdel --remove imagebuilder \
    && rm -f /etc/sudoers.d/imagebuilder \
    && rm -rf /tmp/ubuntu-toolsets /var/lib/apt/lists/*

VOLUME ["/var/lib/docker", "/var/lib/containerd"]

ENTRYPOINT ["/usr/local/sbin/runner-entrypoint"]
CMD ["bash"]
