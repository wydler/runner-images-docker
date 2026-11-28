Import-Module "$PSScriptRoot/Helpers.psm1"

Describe "PostgreSQL" {
    It "PostgreSQL service accepts queries without systemd" {
        "bash /usr/local/lib/runner-image/tests/probe-database.sh postgresql" | Should -ReturnZeroExitCode
    }

    It "PostgreSQL version should correspond to the version in the toolset" {
        $toolsetVersion = (Get-ToolsetContent).postgresql.version
        (psql --version).split()[-1] | Should -BeLike "$toolsetVersion*"
        (pg_config --version).split()[-1] | Should -BeLike "$toolsetVersion*"
    }
}

Describe "MySQL" {
    It "MySQL CLI" {
        "mysql -V" | Should -ReturnZeroExitCode
    }

    It "MySQL service accepts queries without systemd" {
        "bash /usr/local/lib/runner-image/tests/probe-database.sh mysql" | Should -ReturnZeroExitCode
    }
}
