#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 && $# -ne 4 ]]; then
    echo "Usage: $0 IMAGE_NAME OUTPUT_DIRECTORY [MARKDOWN_FILENAME JSON_FILENAME]" >&2
    exit 2
fi

image_name="$1"
output_dir="$2"
report_name="${image_name//[^a-zA-Z0-9._-]/-}-Readme"
markdown_filename="${report_name}.md"
json_filename="${report_name}.json"
if [[ $# -eq 4 ]]; then
    markdown_filename="$3"
    json_filename="$4"
    if [[ "$markdown_filename" != *.md || "$json_filename" != *.json ||
          "$markdown_filename" == */* || "$json_filename" == */* ]]; then
        echo "Report filenames must be filenames ending in .md and .json" >&2
        exit 2
    fi
fi
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_dir="$(cd "$script_dir/../.." && pwd)"
stage_dir="$(mktemp -d)"
container_id=""

cleanup() {
    if [[ -n "$container_id" ]]; then
        docker rm -f "$container_id" >/dev/null
    fi
    rm -rf "$stage_dir"
}
trap cleanup EXIT

cp -R "$repo_dir/images/ubuntu/scripts/docs-gen/." "$stage_dir/"
cp -R "$repo_dir/helpers/software-report-base" "$stage_dir/software-report-base"
cp "$script_dir/scripts/docs-gen/"*.psm1 "$stage_dir/"

container_id="$(docker create --privileged \
    --env USER=root \
    --env IMAGE_BUILD_TARGET=docker \
    --mount "type=bind,source=${stage_dir},target=/imagegeneration/SoftwareReport,readonly" \
    "$image_name" \
    bash -euo pipefail -c 'mkdir -p /tmp/software-report; pwsh -NoLogo -NoProfile -File /imagegeneration/SoftwareReport/Generate-SoftwareReport.ps1 -OutputDirectory /tmp/software-report')"

docker start --attach "$container_id"
exit_code="$(docker inspect --format '{{.State.ExitCode}}' "$container_id")"
if [[ "$exit_code" != "0" ]]; then
    echo "Software report generation failed with exit code ${exit_code}" >&2
    exit 1
fi

mkdir -p "$output_dir"
docker cp "$container_id:/tmp/software-report/software-report.md" "$output_dir/$markdown_filename"
docker cp "$container_id:/tmp/software-report/software-report.json" "$output_dir/$json_filename"
test -s "$output_dir/$markdown_filename"
test -s "$output_dir/$json_filename"
echo "Software reports written to ${output_dir}"
