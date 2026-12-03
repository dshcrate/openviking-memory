# OpenViking 记忆（Qoder 插件）

把 OpenViking 变成 Qoder 的长期记忆：**每个新会话自动带入你的规则，每次提问前自动召回相关记忆**，不用再重复交代背景。插件只读你的 OpenViking，仅注入上下文，不采集对话。

## 功能

- **会话启动**：自动注入 OpenViking 规则文件（默认 `resources/AGENTS.md`）；
- **提问召回**：按内容语义检索相关记忆与资料（阈值 0.8、最多 5 条；无命中不注入）；
- **5 个技能**：
  - `openviking-memory`：召回与沉淀工作流；
  - `openviking-skills`：在 OpenViking 中查找/创建/共享技能；
  - `ov-experience-memory`：执行类任务前借鉴既往经验；
  - `openviking-rule-search`：按任务检索适用规则并自查；
  - `ov-memory-doctor`：记忆问题只读排查。

## 安装

1. 打开 设置 → 插件 → 插件市场，搜索「OpenViking 记忆」（或 `openviking-memory`）；
2. 点击安装（用户级），按提示重启 Qoder；
3. 重启后按下方「首次连接」完成 OpenViking 配置。

> 离线安装：也可使用发布包在 设置 → 插件 中导入 ZIP。

## 首次连接（首次使用必读）

插件通过本机 `ov` CLI 访问 OpenViking，需要先完成连接：

1. **准备服务**：托管服务在 OpenViking 控制台创建 API Key；自建服务默认地址 `http://127.0.0.1:1933`（远程通常需要 Key）；
2. **安装 CLI**：`curl -fsSL https://openviking.ai/install | bash`（按提示选择 CLI），或 `npm i -g @openviking/cli`；
3. **配置并验证**：运行 `ov config` 选择托管/自建并填入 Key；`ov health` 显示「已连接」即成功；
4. **可选（推荐）**：在 设置 → MCP 添加 `openviking`（地址 `<服务地址>/mcp`，Header `Authorization: Bearer <Key>`），让 Agent 能主动检索与保存。

完整步骤（含 MCP 配置、生效验证与排障）：[首次安装与连接指引](https://github.com/dshcrate/openviking-memory/blob/main/docs/FIRST-INSTALL.md)

## 配置（环境变量，均可选）

| 变量 | 默认 | 说明 |
|---|---|---|
| `OPENVIKING_USER` | 自动（`ov health -o json` 的 `result.user_id`） | OpenViking 用户名 |
| `OPENVIKING_RULES_URI` | `viking://user/<user>/resources/AGENTS.md` | 启动时注入的规则文件 |
| `OPENVIKING_RECALL_THRESHOLD` | `0.8` | 召回分数阈值（0.7 更宽松、0.85 更严格） |
| `OPENVIKING_RECALL_LIMIT` | `5` | 单次召回最大条数 |
| `OPENVIKING_HOOK_LOG` | `~/.openviking/logs/qoder-hooks.log` | 元数据日志路径 |

## 行为与限制

- 两个 hook 同步执行，超时分别 15s / 20s；单次提问约增加 0–2 秒；
- 失败一律静默放行，不阻断对话；OpenViking 未就绪时降级为静态提示；
- 只做"注入上下文"，不做对话自动捕获入库；
- 部分"恢复会话"场景下启动注入块可能不直接可见（hook 已执行，日志有记录）；
- 与其他 OpenViking hooks 同时启用会重复注入，建议只保留一套。

## 安全与隐私

- 脚本只读 OpenViking（`ov read` / `ov find`），不写入、不上传本地文件；
- 不接触 API Key：凭据由本机 `ov` CLI 从自己的配置读取；
- 日志只记元数据（事件、结果数、耗时、是否注入），不记录提问与记忆内容。

## 卸载

设置 → 插件 → 用户级 → 「OpenViking 记忆」→ 停用/移除。

## 关于

- 版本：0.2.1
- 许可：[MIT](https://github.com/dshcrate/openviking-memory/blob/main/LICENSE)
- 源码：[dshcrate/openviking-memory](https://github.com/dshcrate/openviking-memory)

## 变更记录

- 0.2.1（2026-12-02）：补齐 4 个配套技能（openviking-skills、ov-experience-memory、openviking-rule-search、ov-memory-doctor），共 5 个技能；hook 行为与 0.2.0 相同。
- 0.2.0（2026-11-29）：用户名自动检测，规则 URI / 阈值 / 条数 / 日志路径可配置，默认日志移至 `~/.openviking/logs/`。
- 0.1.0：初始版本（SessionStart 注入 + UserPromptSubmit 召回 + 技能）。
