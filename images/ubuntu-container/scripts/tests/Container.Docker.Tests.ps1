Import-Module "$PSScriptRoot/Helpers.psm1"

Describe "Docker CLI" {
    It "Docker client is installed" {
        $version = (Get-ToolsetContent).docker.components | Where-Object { $_.package -eq "docker-ce-cli" } | Select-Object -ExpandProperty version
        $result = Get-CommandResult "docker --version"
        $result.ExitCode | Should -BeExactly 0
        if ($version -ne "latest") {
            $result.Output | Should -BeLike "*$version*"
        }
    }

    It "Docker daemon binary is installed" {
        $version = (Get-ToolsetContent).docker.components | Where-Object { $_.package -eq "docker-ce" } | Select-Object -ExpandProperty version
        $result = Get-CommandResult "dockerd --version"
        $result.ExitCode | Should -BeExactly 0
        if ($version -ne "latest") {
            $result.Output | Should -BeLike "*$version*"
        }
    }

    It "Docker buildx is installed" {
        $version = (Get-ToolsetContent).docker.plugins | Where-Object { $_.plugin -eq "buildx" } | Select-Object -ExpandProperty version
        $result = Get-CommandResult "docker buildx version"
        $result.ExitCode | Should -BeExactly 0
        if ($version -ne "latest") {
            $result.Output | Should -BeLike "*$version*"
        }
    }

    It "Docker Compose is installed" {
        $version = (Get-ToolsetContent).docker.plugins | Where-Object { $_.plugin -eq "compose" } | Select-Object -ExpandProperty version
        $result = Get-CommandResult "docker compose version --short"
        $result.ExitCode | Should -BeExactly 0
        if ($version -ne "latest") {
            $result.Output | Should -BeLike "*$version*"
        }
    }

    It "Amazon ECR credential helper is installed" {
        "docker-credential-ecr-login -v" | Should -ReturnZeroExitCode
    }
}

Describe "Docker Runtime" {
    It "Docker-in-Docker daemon runs containers" {
        "bash /usr/local/lib/runner-image/tests/probe-docker-runtime.sh" | Should -ReturnZeroExitCode
    }
}
