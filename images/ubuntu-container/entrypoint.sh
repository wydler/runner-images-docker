#!/usr/bin/env bash
set -euo pipefail

if [[ -f /etc/environment ]]; then
    set -a
    source /etc/environment
    set +a
fi

export DOCKER_HOST=unix:///var/run/docker.sock
mkdir -p /var/run
rm -f /var/run/docker.sock

dockerd --host="$DOCKER_HOST" > /var/log/dockerd.log 2>&1 &
dockerd_pid=$!
command_pid=""

cleanup() {
    trap '' TERM INT

    if [[ -n "$command_pid" ]]; then
        kill -TERM "$command_pid" 2>/dev/null || true
        wait "$command_pid" || echo "Runner command exited with status $?" >&2
    fi

    kill -TERM "$dockerd_pid" 2>/dev/null || true
    wait "$dockerd_pid" 2>/dev/null || true
}

trap cleanup EXIT
trap 'exit 143' TERM
trap 'exit 130' INT

for attempt in $(seq 1 120); do
    if docker info >/dev/null 2>&1; then
        break
    fi
    if ! kill -0 "$dockerd_pid" 2>/dev/null; then
        cat /var/log/dockerd.log >&2
        exit 1
    fi
    if [[ "$attempt" -eq 120 ]]; then
        echo "Docker daemon did not become ready in 120 seconds" >&2
        cat /var/log/dockerd.log >&2
        exit 1
    fi
    sleep 1
done

if [[ "${IMAGE_UBUNTU_VERSION:-}" != "22.04" ]]; then
    docker pull --platform linux/amd64 ghcr.io/dependabot/dependabot-updater-core:latest
    docker pull ghcr.io/github/gh-aw-mcpg:latest
    docker pull ghcr.io/github/gh-aw-firewall/agent:latest
    docker pull ghcr.io/github/gh-aw-firewall/api-proxy:latest
    docker pull ghcr.io/github/gh-aw-firewall/squid:latest
    docker pull ghcr.io/github/github-mcp-server:latest
fi

if [[ "$#" -eq 0 ]]; then
    set -- bash
fi

"$@" &
command_pid=$!
set +e
wait "$command_pid"
status=$?
set -e
exit "$status"
