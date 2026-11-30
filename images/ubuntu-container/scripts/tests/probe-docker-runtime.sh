#!/bin/bash
set -euo pipefail

docker info >/dev/null
client_version=$(docker version --format '{{.Client.Version}}')
server_version=$(docker version --format '{{.Server.Version}}')
if [[ "$client_version" != "$server_version" ]]; then
    echo "Docker client/server versions differ: ${client_version} != ${server_version}" >&2
    exit 1
fi

docker compose version
docker buildx version
docker run --rm hello-world | grep -q "Hello from Docker!"
