#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
pinned="$(tr -d '[:space:]' < "${root}/.xcode-version")"
selected="$(xcodebuild -version 2>/dev/null | awk 'NR == 1 {print $2}')" || selected=""

if [[ "${selected}" == "${pinned}" || "${selected}" == "${pinned}."* ]]; then
    echo "xcode: ok (${selected})"
    exit 0
fi

echo "xcode: FAILED, the selected Xcode is ${selected:-none} but .xcode-version pins ${pinned}." >&2
echo "Install Xcode ${pinned}, then select it: sudo xcode-select -s /Applications/Xcode-${pinned}.app" >&2
exit 1
