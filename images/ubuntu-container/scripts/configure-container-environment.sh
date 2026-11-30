#!/bin/bash -e

source "$HELPER_SCRIPTS/etc-environment.sh"

mkdir -p "$IMAGE_FOLDER" "$AGENT_TOOLSDIRECTORY"
mkdir -p /etc/skel/.config/configstore
touch /etc/environment

if ! grep -q '^PATH=' /etc/environment; then
    set_etc_environment_variable "PATH" "$PATH"
fi

set_etc_environment_variable "ImageVersion" "$IMAGE_VERSION"
set_etc_environment_variable "ImageOS" "$IMAGE_OS"
set_etc_environment_variable "ACCEPT_EULA" "Y"
set_etc_environment_variable "XDG_CONFIG_HOME" '$HOME/.config'
set_etc_environment_variable "AGENT_TOOLSDIRECTORY" "$AGENT_TOOLSDIRECTORY"
set_etc_environment_variable "RUNNER_TOOL_CACHE" "$AGENT_TOOLSDIRECTORY"

chmod -R a+rwx "$AGENT_TOOLSDIRECTORY"
chmod +x "$HELPER_SCRIPTS/invoke-tests.sh"
ln -sf "$HELPER_SCRIPTS/invoke-tests.sh" /usr/local/bin/invoke_tests
