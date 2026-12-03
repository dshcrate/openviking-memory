# OpenViking 记忆（Qoder 插件）

把 OpenViking 接入 Qoder 桌面版的本地插件：会话启动时注入规则，每次提问时按内容召回相关记忆。

## 组件

- `hooks/hooks.json`：注册 `SessionStart`（启动注入）与 `UserPromptSubmit`（提问召回）两个 hook；
- `hooks/scripts/ov-sessionstart.sh`：读取 OpenViking 规则文件并注入；
- `hooks/scripts/ov-recall.sh`：调用 `ov find` 召回，按阈值过滤后注入；
- `skills/`：5 个技能——`openviking-memory`（召回与沉淀）、`openviking-skills`（技能查找/创建/共享）、`ov-experience-memory`（借鉴既往经验）、`openviking-rule-search`（按任务检索适用规则）、`ov-memory-doctor`（记忆问题排查）。

## 前置条件

- 可访问的 OpenViking 服务，且本机 `ov` CLI 已配置（`ov health` 通过；CLI 0.5.x 实测）；
- `jq`（macOS /usr/bin/jq 或 `brew install jq`）；
- Qoder IDE（支持插件与 hooks；桌面版实测）。

## 安装

设置 → 插件 → 导入本地文件夹（选择本目录），或导入打包的 ZIP；启用后重启 IDE 生效。

上架 Qoder 市场走「发布中心」提交审核，需附自测报告（见 `TESTING.md`）。

## 首次安装与连接

第一次使用插件前，需要先准备 OpenViking 服务并安装、配置 `ov` CLI（服务地址 + API Key）；若希望 Agent 能主动检索与保存，再配置 `openviking` MCP（可选）。完整步骤（准备清单、CLI 安装、`ov config` / `ov health` 验证、MCP 配置、生效验证与排障）见 [docs/FIRST-INSTALL.md](docs/FIRST-INSTALL.md)。

## 配置（环境变量，均可选）

| 变量 | 默认 | 说明 |
|---|---|---|
| `OPENVIKING_USER` | 自动（`ov health -o json` 的 `result.user_id`） | OpenViking 用户名 |
| `OPENVIKING_RULES_URI` | `viking://user/<user>/resources/AGENTS.md` | SessionStart 注入的规则文件 |
| `OPENVIKING_RECALL_THRESHOLD` | `0.8` | 召回分数阈值（实测校准：无关问题 0.72–0.78，相关问题 ≥0.86） |
| `OPENVIKING_RECALL_LIMIT` | `5` | 单次召回最大条数 |
| `OPENVIKING_HOOK_LOG` | `~/.openviking/logs/qoder-hooks.log` | 元数据日志路径 |

## 行为与限制

- 两个 hook 同步执行，超时分别 15s / 20s；单次提问约增加 0–2 秒。
- 失败一律 `exit 0`，不阻断对话；OpenViking 未就绪时静默降级为静态提示。
- 只做"注入上下文"，不做对话自动捕获入库。
- 部分"恢复会话"场景下 SessionStart 注入块可能不直接可见（hook 已执行，日志有记录）。
- 若同时存在同名用户级 hooks 配置，会重复注入；启用插件后请移除旧配置。

## 安全与隐私

- 脚本只读 OpenViking（`ov read` / `ov find`），不写入、不上传本地文件；
- 不接触 API key：凭据由本机 `ov` CLI 从自己的配置读取；
- 日志只记元数据（事件、结果数、耗时、是否注入），不记录 prompt 与记忆内容。

## 卸载

设置 → 插件 → 用户级 → 「OpenViking 记忆」→ 停用/移除。

## 发布信息

- 版本：0.2.0
- 许可：MIT（见 `LICENSE`）
- 源码地址：https://github.com/dshcrate/openviking-memory

## 变更记录

- 0.2.1（2026-11-29）：补齐 4 个配套技能（openviking-skills、ov-experience-memory、openviking-rule-search、ov-memory-doctor），共 5 个技能；hook 行为与 0.2.0 相同。
- 0.2.0（2026-11-29）：可发布整理——用户名自动检测，规则 URI / 阈值 / 条数 / 日志路径可配置，默认日志移至 `~/.openviking/logs/`，新增 LICENSE 与自测说明；行为与 0.1.0 一致。
- 0.1.0：初始版本（SessionStart 注入 + UserPromptSubmit 召回 + 技能）。
