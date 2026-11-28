#!/bin/bash
set -euo pipefail

server="${1:?Specify apache or nginx}"

case "$server" in
    apache)
        apache2ctl -t
        # Apache's envvars reads optional variables before assigning their defaults.
        set +u
        source /etc/apache2/envvars
        set -u
        start_command=(apache2 -DFOREGROUND)
        url="http://127.0.0.1/"
        ;;
    nginx)
        nginx -t
        start_command=(nginx -g "daemon off;")
        url="http://127.0.0.1/"
        ;;
    *)
        echo "Unsupported web server: ${server}" >&2
        exit 2
        ;;
esac

"${start_command[@]}" >"/tmp/${server}.log" 2>&1 &

server_pid=$!
cleanup() {
    kill -TERM "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
}
trap cleanup EXIT

for attempt in $(seq 1 30); do
    if curl --fail --silent "$url" >/dev/null; then
        echo "${server} served an HTTP response"
        exit 0
    fi
    if ! kill -0 "$server_pid" 2>/dev/null; then
        cat "/tmp/${server}.log" >&2
        exit 1
    fi
    sleep 1
done

cat "/tmp/${server}.log" >&2
echo "${server} did not become ready" >&2
exit 1
