# 自测报告（0.2.2）

测试环境：macOS / Qoder 桌面版（CN）/ `ov` CLI 0.5.3 / OpenViking 服务 0.5.6；初测 2026-11-29，0.2.2 复测 2026-12-03。

## 静态检查

| 项 | 方法 | 结果 |
|---|---|---|
| 插件清单 | `JSON.parse(.qoder-plugin/plugin.json)` | 通过 |
| hooks 配置 | `JSON.parse(hooks/hooks.json)` | 通过 |
| 技能 frontmatter（5 个） | 逐个检查 name 与目录一致、含 description | 通过 |
| 泄露扫描 | `grep -rniE 'api[_-]?key\|token\|secret\|bearer'` | 无命中 |
| ZIP 根结构 | 解包后根目录含 `.qoder-plugin/plugin.json` | 通过 |
| 排除项 | 无 `.DS_Store`、`__MACOSX`、本地缓存 | 通过 |

## 功能自测

| 场景 | 方法 | 结果 |
|---|---|---|
| SessionStart 正常路径 | 模拟 stdin 调用 `ov-sessionstart.sh` | 输出合法 JSON；`rules_len` > 0 |
| 用户名自动检测 | 不设 `OPENVIKING_USER`，从 `ov health -o json` 解析 | 得到 `result.user_id` |
| 未安装 CLI 引导（0.2.2） | `OPENVIKING_OV_BIN` 指向不存在路径 | 输出安装 CLI 指引 JSON，exit 0，日志 `state=no-cli` |
| 连接未就绪引导（0.2.2） | 用失败的 `ov` 桩（health 报错）调用 | 输出 `ov config`/`ov health` 指引 JSON，`state=no-conn` |
| 无规则文件引导（0.2.2） | 有效用户名 + 不存在的 `OPENVIKING_RULES_URI` | 输出创建规则文件指引 JSON，`state=no-rules` |
| UserPromptSubmit 命中 | 用项目相关问题调用 `ov-recall.sh` | 召回 ≥1 条并注入 |
| UserPromptSubmit 未命中 | 无关问题 / 乱码 | 无输出（不注入），exit 0 |
| 阈值可配置 | `OPENVIKING_RECALL_THRESHOLD=0.9` 重跑命中用例 | 结果按新阈值过滤 |
| 条数可配置 | `OPENVIKING_RECALL_LIMIT=2` | 最多 2 条 |
| 日志隐私 | 检查日志内容 | 仅事件/结果数/耗时/是否注入，无 prompt 与记忆文本 |

## 真机验证（0.1.0 同源实现）

| 项 | 证据 |
|---|---|
| SessionStart 触发 | 日志 `sessionstart ... rules_len=3295 dur=1s` |
| UserPromptSubmit 召回 | 日志 `recall ... results=5 dur=1s injected=yes`，会话中可见召回块 |

说明：0.2.2 仅修改 SessionStart 的降级提示文案与判定分支（ok/no-cli/no-conn/no-rules），正常路径与 0.2.1 相同；三条引导路径已用桩测试覆盖。

## 已知限制

- `${QODER_PLUGIN_ROOT}` 需 Qoder 支持插件根变量（实测支持）；
- "恢复会话"场景下 SessionStart 注入块可能不直接显示（hook 已执行）；
- 用户名解析依赖 `ov health -o json` 字段 `result.user_id`（0.5.x 实测）；解析失败时降级为静态提示；
- 仅在 macOS + Qoder 桌面版（CN）实测；Linux 上 `ov` 路径需在 `PATH` 中。
- 0.2.1 新增的 4 个技能为纯文本工作流说明，无运行时脚本；hooks 行为与 0.2.0 一致（已测）。
- 0.2.2 的三类引导已用桩测试覆盖，真机复测待下个会话日志确认。
