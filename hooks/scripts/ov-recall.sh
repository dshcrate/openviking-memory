#!/bin/bash
# OpenViking UserPromptSubmit hook: recall memories/resources for the prompt.
# Config: OPENVIKING_RECALL_THRESHOLD (default 0.8), OPENVIKING_RECALL_LIMIT (default 5),
#         OPENVIKING_HOOK_LOG (default ~/.openviking/logs/qoder-hooks.log)
# Injects additionalContext only when matches exist; always exits 0.
# Never logs prompt text or memory content: metadata only.

OV=$(command -v ov 2>/dev/null)
[ -z "$OV" ] && OV=/opt/homebrew/bin/ov
JQ=$(command -v jq 2>/dev/null)
[ -z "$JQ" ] && JQ=/usr/bin/jq
LOG=${OPENVIKING_HOOK_LOG:-$HOME/.openviking/logs/qoder-hooks.log}
THRESHOLD=${OPENVIKING_RECALL_THRESHOLD:-0.8}
LIMIT=${OPENVIKING_RECALL_LIMIT:-5}
[ -x "$JQ" ] || exit 0
case "$THRESHOLD" in ''|*[!0-9.]*) THRESHOLD=0.8 ;; esac
case "$LIMIT" in ''|*[!0-9]*) LIMIT=5 ;; esac
mkdir -p "$(dirname "$LOG")" 2>/dev/null

input=$(cat)
prompt=$(printf '%s' "$input" | "$JQ" -r '.prompt // empty' 2>/dev/null)
sid=$(printf '%s' "$input" | "$JQ" -r '.session_id // empty' 2>/dev/null)

case "$prompt" in
  ""|/*) exit 0 ;;
esac
[ "${#prompt}" -lt 4 ] && exit 0

start=$(date +%s)
raw=$("$OV" find "$prompt" -n "$LIMIT" -t "$THRESHOLD" -o json 2>/dev/null)
dur=$(( $(date +%s) - start ))

# ov find prints a "cmd:" header line on stdout; keep only the JSON line
json=$(printf '%s' "$raw" | sed -n '/^{/,$p' | head -1)
[ -z "$json" ] && { printf '[%s] recall sid=%s results=0 dur=%ss injected=no(no-json)\n' "$(date '+%F %T')" "$sid" "$dur" >> "$LOG" 2>/dev/null; exit 0; }

ok=$(printf '%s' "$json" | "$JQ" -r '.ok // false' 2>/dev/null)
[ "$ok" = "true" ] || { printf '[%s] recall sid=%s results=0 dur=%ss injected=no(not-ok)\n' "$(date '+%F %T')" "$sid" "$dur" >> "$LOG" 2>/dev/null; exit 0; }

body=$(printf '%s' "$json" | "$JQ" -r --argjson t "$THRESHOLD" --argjson n "$LIMIT" '[.result.memories[]?, .result.resources[]?, .result.skills[]?] | map(select((.score // 0) >= $t)) | .[0:$n] | map("- [\(.context_type) \((.score * 100) | floor)%] \(.uri)\n  \(((.abstract // "") | gsub("\n"; " "))[0:260])") | join("\n")' 2>/dev/null)

if [ -z "$body" ]; then
  printf '[%s] recall sid=%s results=0 dur=%ss injected=no\n' "$(date '+%F %T')" "$sid" "$dur" >> "$LOG" 2>/dev/null
  exit 0
fi

n=$(printf '%s\n' "$body" | grep -c '^- ')
ctx=$(printf '以下是从 OpenViking 召回的相关记忆与资料（仅供参考；与用户当前说法冲突时以用户为准；需要原文时用 read 打开对应 URI）：\n%s' "$body")

printf '[%s] recall sid=%s results=%s dur=%ss injected=yes\n' "$(date '+%F %T')" "$sid" "$n" "$dur" >> "$LOG" 2>/dev/null

"$JQ" -n --arg c "$ctx" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$c}}'
exit 0
