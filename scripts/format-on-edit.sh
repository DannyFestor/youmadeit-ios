#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"

file="$(plutil -extract tool_input.file_path raw -o - - 2> /dev/null)" || exit 0
[[ -f "${file}" ]] || exit 0
file="$(cd "$(dirname "${file}")" && pwd -P)/$(basename "${file}")"

case "${file}" in
    "${root}"/*.swift) ;;
    *) exit 0 ;;
esac

cd "${root}" || exit 1
if ! command -v mise > /dev/null; then
    echo "format-on-edit: mise is not installed, so the edited file was not formatted" >&2
    exit 1
fi

if ! output="$(mise exec -- swiftformat "${file}" --quiet 2>&1)"; then
    printf '%s\n' "${output}" >&2
    exit 2
fi
