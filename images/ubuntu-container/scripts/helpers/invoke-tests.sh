#!/bin/bash -e

if [[ "${RUNNER_IMAGE_CONTAINER_BUILD:-false}" == "true" ]]; then
    case "${1:-}:${2:-}" in
        "Databases:PostgreSQL"|"Databases:MySQL")
            exec bash "$HELPER_SCRIPTS/invoke-tests-upstream.sh" "Container.Databases" "$2"
            ;;
        "WebServers:Apache"|"WebServers:Nginx")
            exec bash "$HELPER_SCRIPTS/invoke-tests-upstream.sh" "Container.WebServers" "$2"
            ;;
        "Tools:Containers")
            exec bash "$HELPER_SCRIPTS/invoke-tests-upstream.sh" "Container.Containers" "Container CLI"
            ;;
        "Tools:Docker"|"Tools:Homebrew")
            exec bash "$HELPER_SCRIPTS/invoke-tests-upstream.sh" "Container.${2}" "${2} CLI"
            ;;
    esac
fi

exec bash "$HELPER_SCRIPTS/invoke-tests-upstream.sh" "$@"
