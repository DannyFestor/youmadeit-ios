#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 1

output="$(mise exec -- swiftformat . --lint --relative-paths 2>&1)"
status=$?
diagnostics="$(grep -E ': (error|warning): ' <<< "${output}" | sort -u || true)"
count=0
if [[ -n "${diagnostics}" ]]; then
    count="$(printf '%s\n' "${diagnostics}" | wc -l | tr -d ' ')"
fi

if [[ -n "${AI_AGENT:-}" ]]; then
    [[ -n "${diagnostics}" ]] && printf '%s\n' "${diagnostics}"
else
    printf '%s\n' "${output}"
fi

if [[ ${status} -eq 0 ]]; then
    echo "format: ok"
    exit 0
fi

if [[ -n "${AI_AGENT:-}" && -z "${diagnostics}" ]]; then
    printf '%s\n' "${output}" | tail -n 20
fi
echo "format: FAILED (${count} diagnostics, run make format)" >&2
exit 1
