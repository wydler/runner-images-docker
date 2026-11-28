#!/bin/bash -e

source "$HELPER_SCRIPTS/etc-environment.sh"

build_user=imagebuilder
if ! id "$build_user" >/dev/null 2>&1; then
    echo "Homebrew requires a non-root build user" >&2
    exit 1
fi

installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
sudo -H -u "$build_user" env NONINTERACTIVE=1 /bin/bash -c "$installer"

brew_path="/home/linuxbrew/.linuxbrew/bin/brew"
if [[ ! -x "$brew_path" ]]; then
    echo "Homebrew installer did not create ${brew_path}" >&2
    exit 1
fi

eval "$(sudo -H -u "$build_user" "$brew_path" shellenv)"
prepend_etc_environment_path "/home/linuxbrew/.linuxbrew/bin"
prepend_etc_environment_path "/home/linuxbrew/.linuxbrew/sbin"
set_etc_environment_variable HOMEBREW_NO_AUTO_UPDATE 1
set_etc_environment_variable HOMEBREW_CLEANUP_PERIODIC_FULL_DAYS 3650
reload_etc_environment

gfortran="$(sudo -H -u "$build_user" "$brew_path" --prefix)/bin/gfortran"
if [[ -e "$gfortran" ]]; then
    rm "$gfortran"
fi

invoke_tests "Tools" "Homebrew"
