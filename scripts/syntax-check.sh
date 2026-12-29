#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 1

output="$(NO_COLOR=1 swift run --quiet --package-path SyntaxChecker syntax-checker \
    YouMadeIt SyntaxChecker --exclude build --exclude .build 2>&1)"
status=$?
findings="$(grep -E '^[^ ]+:[0-9]+: ' <<< "${output}" || true)"
count=0
if [[ -n "${findings}" ]]; then
    count="$(printf '%s\n' "${findings}" | wc -l | tr -d ' ')"
fi

if [[ -n "${AI_AGENT:-}" ]]; then
    [[ -n "${findings}" ]] && printf '%s\n' "${findings}"
else
    printf '%s\n' "${output}"
fi

if [[ ${status} -eq 0 ]]; then
    echo "syntax-check: ok"
    exit 0
fi

if [[ -n "${AI_AGENT:-}" && -z "${findings}" ]]; then
    printf '%s\n' "${output}" | tail -n 20
fi
echo "syntax-check: FAILED (${count} findings)" >&2
exit 1
