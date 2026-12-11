Import-Module "$PSScriptRoot/Helpers.psm1"

Describe "Container CLI" {
    It "Podman, Buildah, and Skopeo are installed" {
        "podman -v" | Should -ReturnZeroExitCode
        "buildah -v" | Should -ReturnZeroExitCode
        "skopeo -v" | Should -ReturnZeroExitCode
    }

    It "Podman is installed from the Ubuntu package" {
        (Get-Command podman).Source | Should -BeExactly "/usr/bin/podman"
        "dpkg-query --show podman" | Should -ReturnZeroExitCode
    }

    It "Podman registries configuration includes expected registries" {
        $registries = Get-Content "/etc/containers/registries.conf" -Raw
        $registries | Should -Match 'unqualified-search-registries = \["docker.io", "quay.io"\]'
    }

    It "Podman uses the iptables firewall driver on Ubuntu 26.04" -Skip:($env:IMAGE_UBUNTU_VERSION -ne "26.04") {
        $containersConfig = Get-Content "/etc/containers/containers.conf.d/99-fix-firewall.conf" -Raw
        $containersConfig | Should -Match 'firewall_driver = "iptables"'
    }

    It "Pasta AppArmor profile lets podman stop pasta" -Skip:($env:IMAGE_UBUNTU_VERSION -ne "26.04") {
        "grep -q 'peer=podman' /etc/apparmor.d/usr.bin.pasta" | Should -ReturnZeroExitCode
    }
}

Describe "Podman Runtime" {
    It "Podman info reports configured registries" {
        $result = Get-CommandResult "podman info"
        $result.ExitCode | Should -BeExactly 0
        $output = $result.Output | Out-String
        $output | Should -Match "docker\.io"
        $output | Should -Match "quay\.io"
    }

    It "Podman creates and removes a bridge network" {
        $network = "runner-image-test-$([guid]::NewGuid().ToString('N'))"
        "podman network create -d bridge $network" | Should -ReturnZeroExitCode
        "podman network ls" | Should -OutputTextMatchingRegex ([regex]::Escape($network))
        "podman network rm $network" | Should -ReturnZeroExitCode
    }
}
