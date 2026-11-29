#!/bin/bash
# OpenViking SessionStart hook: inject OpenViking rules at session start.
# Config: OPENVIKING_USER, OPENVIKING_RULES_URI, OPENVIKING_HOOK_LOG
# Always exits 0; failures degrade to a static pointer.

OV=$(command -v ov 2>/dev/null)
[ -z "$OV" ] && OV=/opt/homebrew/bin/ov
JQ=$(command -v jq 2>/dev/null)
[ -z "$JQ" ] && JQ=/usr/bin/jq
LOG=${OPENVIKING_HOOK_LOG:-$HOME/.openviking/logs/qoder-hooks.log}
[ -x "$JQ" ] || exit 0
mkdir -p "$(dirname "$LOG")" 2>/dev/null

input=$(cat)
sid=$(printf '%s' "$input" | "$JQ" -r '.session_id // empty' 2>/dev/null)

USER_ID=${OPENVIKING_USER:-}
if [ -z "$USER_ID" ]; then
  USER_ID=$("$OV" health -o json 2>/dev/null | "$JQ" -r '.result.user_id // empty' 2>/dev/null)
fi

RULES_URI=${OPENVIKING_RULES_URI:-}
[ -z "$RULES_URI" ] && [ -n "$USER_ID" ] && RULES_URI="viking://user/$USER_ID/resources/AGENTS.md"

start=$(date +%s)
rules=""
[ -n "$RULES_URI" ] && rules=$("$OV" read "$RULES_URI" 2>/dev/null)
dur=$(( $(date +%s) - start ))
rules=${rules:0:6000}

if [ -n "$rules" ]; then
  ctx=$(printf '## OpenViking 已接入（自动注入）\n\n以下为 OpenViking 通用规则（来源 %s，完整原文可继续 read 该 URI）：\n\n%s\n\n需要背景时先用 OpenViking search(mode="context") 或 ov find 查询，需要原文时用 read。' "$RULES_URI" "$rules")
elif [ -n "$USER_ID" ]; then
  ctx=$(printf '## OpenViking 已接入（自动注入）\n\n未读取到规则文件（%s）。需要背景时先用 OpenViking search(mode="context") 或 ov find 查询；当前 OpenViking 用户：%s。' "$RULES_URI" "$USER_ID")
else
  ctx='## OpenViking 已接入（自动注入）\n\n未能解析 OpenViking 用户（请检查 `ov health`）。需要背景时先用 OpenViking search(mode="context") 或 ov find 查询。'
fi

printf '[%s] sessionstart sid=%s user=%s rules_len=%s dur=%ss\n' "$(date '+%F %T')" "$sid" "${USER_ID:-unknown}" "${#rules}" "$dur" >> "$LOG" 2>/dev/null

"$JQ" -n --arg c "$ctx" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
exit 0
