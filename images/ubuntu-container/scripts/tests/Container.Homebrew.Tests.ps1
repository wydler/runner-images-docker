Import-Module "$PSScriptRoot/Helpers.psm1"

Describe "Homebrew CLI" {
    It "Homebrew is on PATH" {
        "command -v brew" | Should -OutputTextMatchingRegex "/home/linuxbrew/.linuxbrew/bin/brew"
    }

    It "Homebrew is installed for the non-root build user" {
        "sudo -H -u imagebuilder /home/linuxbrew/.linuxbrew/bin/brew --version" | Should -ReturnZeroExitCode
    }
}
