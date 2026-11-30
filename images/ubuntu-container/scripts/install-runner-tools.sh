#!/usr/bin/env bash
set -euo pipefail

export RUNNER_IMAGE_CONTAINER_BUILD=true
export SUDO_USER=root

source_environment() {
    if [[ -f /etc/environment ]]; then
        set -a
        source /etc/environment
        set +a
    fi
}

run_shell_script() {
    local script="$1"
    echo "Running Ubuntu image installer: ${script}"
    bash "${INSTALLER_SCRIPT_FOLDER}/${script}"
    source_environment
}

run_powershell_script() {
    local script="$1"
    echo "Running Ubuntu PowerShell installer: ${script}"
    pwsh -NoLogo -NoProfile -File "${INSTALLER_SCRIPT_FOLDER}/${script}"
    source_environment
}

template_version="${IMAGE_UBUNTU_VERSION//./_}"
template_arch_suffix=""
if [[ "${IMAGE_ARCH}" == "arm64" ]]; then
    template_arch_suffix="-arm64"
elif [[ "${IMAGE_ARCH}" != "amd64" ]]; then
    echo "Unsupported image architecture: ${IMAGE_ARCH}" >&2
    exit 1
fi

build_template="${IMAGE_FOLDER}/templates/build.ubuntu-${template_version}${template_arch_suffix}.pkr.hcl"
if [[ ! -f "$build_template" ]]; then
    echo "Ubuntu Packer build template not found: ${build_template}" >&2
    exit 1
fi

mapfile -t build_scripts < <(
    grep -oE '\.\./scripts/build/[[:alnum:]_.-]+' "$build_template" |
        sed 's#^\.\./scripts/build/##'
)
if [[ "${#build_scripts[@]}" -eq 0 ]]; then
    echo "No installer scripts found in ${build_template}" >&2
    exit 1
fi

source_environment

for script in "${build_scripts[@]}"; do
    case "$script" in
        configure-apt-mock.sh|configure-limits.sh|configure-snap.sh|cleanup.sh|configure-system.sh|post-build-validation.sh)
            echo "Skipping VM-only provisioning step: ${script}"
            ;;
        configure-environment.sh)
            echo "Running container environment configuration"
            bash /usr/local/lib/runner-image/configure-container-environment.sh
            source_environment
            ;;
        install-container-tools.sh)
            if [[ "${IMAGE_UBUNTU_VERSION}" == "22.04" && "${IMAGE_ARCH}" == "amd64" ]]; then
                # The upstream CNI package is installed with dpkg, which does not resolve dependencies.
                apt-get update
                apt-get install -y --no-install-recommends iptables
                echo "Running Ubuntu image installer: ${script}"
                bash -e "${INSTALLER_SCRIPT_FOLDER}/${script}"
                source_environment
            else
                run_shell_script "$script"
            fi
            ;;
        *.ps1)
            run_powershell_script "$script"
            ;;
        *.sh)
            run_shell_script "$script"
            ;;
        *)
            echo "Unsupported installer entry in ${build_template}: ${script}" >&2
            exit 1
            ;;
    esac
done

cp "${INSTALLER_SCRIPT_FOLDER}/toolset.json" /usr/local/share/runner-image/toolset.json
rm -f /usr/sbin/policy-rc.d /usr/local/bin/invoke_tests
rm -rf /tmp/* /root/.cache
apt-get clean
rm -rf /var/lib/apt/lists/*
rm -rf "${IMAGE_FOLDER}/templates"
find "${INSTALLER_SCRIPT_FOLDER}" -maxdepth 1 -type f ! -name toolset.json -delete
find "${HELPER_SCRIPTS}" -maxdepth 1 -type f ! -name Common.Helpers.psm1 -delete
rm -rf /usr/local/lib/runner-image/installers /usr/local/lib/runner-image/helpers
rm -f /usr/local/lib/runner-image/install-runner-tools.sh /usr/local/lib/runner-image/configure-container-environment.sh
