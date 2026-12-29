#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 1

log="build/xcodebuild.log"
if [[ ! -f "${log}" ]]; then
    echo "analyze: FAILED, ${log} is missing: run make build first" >&2
    exit 1
fi

output="$(mise exec -- swiftlint analyze --quiet --compiler-log-path "${log}" 2>&1)"
status=$?
diagnostics="$(grep -E ': (error|warning): ' <<< "${output}" | sed "s|^${root}/||" | sort -u || true)"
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
    echo "analyze: ok"
    exit 0
fi

if [[ -n "${AI_AGENT:-}" && -z "${diagnostics}" ]]; then
    printf '%s\n' "${output}" | tail -n 20
fi
echo "analyze: FAILED (${count} diagnostics)" >&2
exit 1
