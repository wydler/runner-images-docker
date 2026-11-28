ARG UBUNTU_VERSION=26.04

FROM ubuntu:${UBUNTU_VERSION}

ARG UBUNTU_VERSION
ARG TARGETARCH

ENV DEBIAN_FRONTEND=noninteractive \
    IMAGE_UBUNTU_VERSION=${UBUNTU_VERSION} \
    IMAGE_ARCH=${TARGETARCH}

COPY ubuntu/toolsets/ /tmp/ubuntu-toolsets/

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates jq \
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
    && mkdir -p /usr/local/share/runner-image \
    && cp "${toolset}" /usr/local/share/runner-image/toolset.json \
    && rm -rf /tmp/ubuntu-toolsets /var/lib/apt/lists/*

CMD ["bash"]
