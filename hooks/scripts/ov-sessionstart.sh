#!/bin/bash
# OpenViking SessionStart hook: inject OpenViking rules at session start.
# Config: OPENVIKING_USER, OPENVIKING_RULES_URI, OPENVIKING_HOOK_LOG, OPENVIKING_OV_BIN
# Always exits 0; failures degrade to actionable guidance.

OV=${OPENVIKING_OV_BIN:-$(command -v ov 2>/dev/null)}
[ -z "$OV" ] && [ -x /opt/homebrew/bin/ov ] && OV=/opt/homebrew/bin/ov
JQ=$(command -v jq 2>/dev/null)
[ -z "$JQ" ] && JQ=/usr/bin/jq
LOG=${OPENVIKING_HOOK_LOG:-$HOME/.openviking/logs/qoder-hooks.log}
HOMEPAGE="https://github.com/dshcrate/openviking-memory"
[ -x "$JQ" ] || exit 0
mkdir -p "$(dirname "$LOG")" 2>/dev/null

input=$(cat)
sid=$(printf '%s' "$input" | "$JQ" -r '.session_id // empty' 2>/dev/null)

state=""
USER_ID=""
rules=""
RULES_URI=${OPENVIKING_RULES_URI:-}

start=$(date +%s)
if [ -z "$OV" ] || [ ! -x "$OV" ]; then
  state="no-cli"
  ctx=$(printf '## OpenViking 已接入（需要初始化）\n\n未检测到 ov CLI。首次使用请：\n1. 安装 CLI：curl -fsSL https://openviking.ai/install | bash（按提示选择 CLI），或 npm i -g @openviking/cli\n2. 配置连接：ov config（托管服务填 API Key；自建填服务地址）\n3. 验证：ov health 显示「已连接」\n\n完整说明：%s' "$HOMEPAGE")
else
  USER_ID=${OPENVIKING_USER:-}
  if [ -z "$USER_ID" ]; then
    USER_ID=$("$OV" health -o json 2>/dev/null | "$JQ" -r '.result.user_id // empty' 2>/dev/null)
  fi
  if [ -z "$USER_ID" ]; then
    state="no-conn"
    ctx=$(printf '## OpenViking 已接入（连接未就绪）\n\n检测到 ov CLI，但未取得 OpenViking 连接身份。请检查：\n1. 运行 ov config 配置服务地址与 API Key\n2. 运行 ov health 确认「已连接」（常见问题：地址错误、Key 无效或过期、需要代理）\n3. 配置好后重启 Qoder\n\n完整说明：%s' "$HOMEPAGE")
  else
    [ -z "$RULES_URI" ] && RULES_URI="viking://user/$USER_ID/resources/AGENTS.md"
    rules=$("$OV" read "$RULES_URI" 2>/dev/null)
    rules=${rules:0:6000}
    if [ -n "$rules" ]; then
      state="ok"
      ctx=$(printf '## OpenViking 已接入（自动注入）\n\n以下为 OpenViking 通用规则（来源 %s，完整原文可继续 read 该 URI）：\n\n%s\n\n需要背景时先用 OpenViking search(mode="context") 或 ov find 查询，需要原文时用 read。' "$RULES_URI" "$rules")
    else
      state="no-rules"
      ctx=$(printf '## OpenViking 已接入（已连接，未找到规则文件）\n\n当前用户：%s，但未读取到规则文件 %s。可在 OpenViking 中创建该文件（推荐写入 AGENTS.md 通用规则），或通过环境变量 OPENVIKING_RULES_URI 指定其他规则路径。\n\n完整说明：%s' "$USER_ID" "$RULES_URI" "$HOMEPAGE")
    fi
  fi
fi
dur=$(( $(date +%s) - start ))

printf '[%s] sessionstart sid=%s state=%s user=%s rules_len=%s dur=%ss\n' "$(date '+%F %T')" "$sid" "$state" "${USER_ID:-unknown}" "${#rules}" "$dur" >> "$LOG" 2>/dev/null

"$JQ" -n --arg c "$ctx" '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:$c}}'
exit 0
