#!/usr/bin/env bash
set -uo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}" || exit 1
mkdir -p build
log="build/xcodebuild.log"

build=(
    xcodebuild
    -project YouMadeIt.xcodeproj
    -scheme YouMadeIt
    -configuration Debug
    -destination 'generic/platform=iOS Simulator'
    -derivedDataPath build/DerivedData
    CODE_SIGNING_ALLOWED=NO
    clean build
)

if [[ -n "${AI_AGENT:-}" ]]; then
    "${build[@]}" > "${log}" 2>&1
    status=$?
else
    "${build[@]}" 2>&1 | tee "${log}"
    status=${PIPESTATUS[0]}
fi

diagnostics="$(grep -E ': (error|warning): ' "${log}" | sort -u || true)"
count=0
if [[ -n "${diagnostics}" ]]; then
    count="$(printf '%s\n' "${diagnostics}" | wc -l | tr -d ' ')"
fi

if [[ -n "${AI_AGENT:-}" && -n "${diagnostics}" ]]; then
    printf '%s\n' "${diagnostics}"
fi

if [[ ${status} -eq 0 ]]; then
    echo "build: ok (${count} diagnostics)"
    exit 0
fi

if [[ -n "${AI_AGENT:-}" && -z "${diagnostics}" ]]; then
    tail -n 20 "${log}"
fi
echo "build: FAILED (${count} diagnostics, log in ${log})" >&2
exit 1
