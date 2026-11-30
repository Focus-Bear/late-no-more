#!/bin/bash
# Unit tests for FocusBearMeetingStart, the last section of swift-app/Late No More/customAlertVc.swift: compiles
# that section on its own with swiftc and runs swift-app/Tests/FocusBearMeetingStart. No Xcode test target needed.
set -euo pipefail
repo_root="$(cd "$(dirname "$0")/.." && pwd)"
source_file="$repo_root/swift-app/Late No More/customAlertVc.swift"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

{ echo "import AppKit"; sed -n '/^\/\/ MARK: - FocusBearMeetingStart/,$p' "$source_file"; } > "$work_dir/FocusBearMeetingStart.swift"
xcrun swiftc "$work_dir/FocusBearMeetingStart.swift" "$repo_root/swift-app/Tests/FocusBearMeetingStart/main.swift" \
  -o "$work_dir/test-focus-bear-meeting-start"
"$work_dir/test-focus-bear-meeting-start"
