Import-Module "$PSScriptRoot/Helpers.psm1"

Describe "Apache" {
    It "Apache CLI" {
        "apache2 -v" | Should -ReturnZeroExitCode
    }

    It "Apache serves HTTP without systemd" {
        "bash /usr/local/lib/runner-image/tests/probe-webserver.sh apache" | Should -ReturnZeroExitCode
    }
}

Describe "Nginx" {
    It "Nginx CLI" {
        "nginx -v" | Should -ReturnZeroExitCode
    }

    It "Nginx serves HTTP without systemd" {
        "bash /usr/local/lib/runner-image/tests/probe-webserver.sh nginx" | Should -ReturnZeroExitCode
    }
}
