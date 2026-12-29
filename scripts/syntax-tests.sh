#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 1

output="$(NO_COLOR=1 swift test --package-path SyntaxChecker 2>&1)"
status=$?
diagnostics="$(grep -E '✘|error:' <<< "${output}" | sort -u || true)"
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
    echo "syntax-tests: ok"
    exit 0
fi

if [[ -n "${AI_AGENT:-}" && -z "${diagnostics}" ]]; then
    printf '%s\n' "${output}" | tail -n 20
fi
echo "syntax-tests: FAILED (${count} diagnostics)" >&2
exit 1
