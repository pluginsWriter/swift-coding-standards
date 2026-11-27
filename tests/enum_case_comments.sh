#!/usr/bin/env bash
# 回归：枚举行尾简短注释须与 case 隔两个空格；一行多成员不是 swift-format 的有效检测项。
set -euo pipefail
SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/good.swift" <<'SWIFT'
enum Stage: Equatable {
    case idle
    case writingStart  // 等待底层写入完成回调，不表示设备已确认。
    case awaitingStart  // 启动帧写入完成，等待设备应答。
    case writingBlock
}
SWIFT
swift format lint --strict --configuration "$SKILL_DIR/assets/swift-format.json" "$TMP/good.swift" >"$TMP/good.out" 2>&1
cat > "$TMP/bad.swift" <<'SWIFT'
enum Stage: Equatable {
    case idle // 尚未开始。
    case writingStart
}
SWIFT
if swift format lint --strict --configuration "$SKILL_DIR/assets/swift-format.json" "$TMP/bad.swift" >"$TMP/bad.out" 2>&1; then
    echo 'FAIL: 单空格行尾注释不应通过' >&2
    exit 1
fi
grep -q '\[Spacing\]' "$TMP/bad.out"
cat > "$TMP/undetected.swift" <<'SWIFT'
enum Stage: Equatable {
    case idle, writingStart
}
SWIFT
swift format lint --strict --configuration "$SKILL_DIR/assets/swift-format.json" "$TMP/undetected.swift" >"$TMP/undetected.out" 2>&1
printf 'PASS: 双空格行尾注释合规；单空格报 Spacing；逗号分隔成员须人工检查\n'
