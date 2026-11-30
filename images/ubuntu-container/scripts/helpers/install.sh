source "$HELPER_SCRIPTS/install-upstream.sh"

get_github_api_json() {
    local api_path=$1
    local url="https://api.github.com/${api_path}"
    local auth_header=()
    local response_path
    local http_code

    if [[ -n "${API_PAT:-}" ]]; then
        auth_header=(-H "Authorization: token ${API_PAT}")
    fi

    response_path=$(mktemp)
    interval=15

    for ((retries=5; retries>0; retries--)); do
        if http_code=$(curl "${auth_header[@]}" -sSL -o "$response_path" -w '%{http_code}' "$url"); then
            if [ "$http_code" -eq 200 ]; then
                cat "$response_path"
                rm -f "$response_path"
                return 0
            fi
            echo "Request to ${url} returned HTTP status code ${http_code}: $(head -c 500 "$response_path")" >&2
            if [[ "$http_code" =~ ^(401|403)$ ]] && [ ${#auth_header[@]} -gt 0 ]; then
                echo "API_PAT was rejected with HTTP ${http_code}, falling back to unauthenticated requests" >&2
                auth_header=()
                retries=$((retries + 1))
                continue
            fi
            if [[ ! "$http_code" =~ ^(403|429|5[0-9][0-9])$ ]]; then
                rm -f "$response_path"
                return 1
            fi
        else
            echo "Request to ${url} failed" >&2
        fi

        if [[ "$retries" -le 1 ]]; then
            echo "Request to ${url} failed after all attempts" >&2
            rm -f "$response_path"
            return 1
        fi

        echo "Waiting ${interval} seconds before retrying (retries left: ${retries})..." >&2
        sleep "$interval"
    done
}
