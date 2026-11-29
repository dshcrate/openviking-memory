# OpenViking 记忆插件：首次安装与连接指引

> 适用于第一次使用本插件的用户。完成第 1–4 步即可启用"启动注入"；第 5 步可选，用于"主动检索/保存"。
> 全程只读你的 OpenViking：不采集对话、不上传本地文件、不接触 API Key（由本机 CLI 读取）。

## 0. 安装后你会得到什么

- 每个新会话开始时，自动注入你的 OpenViking 规则（默认 `resources/AGENTS.md`）；
- 每次提问前，按内容语义召回相关记忆与资料（阈值 0.8，最多 5 条；无命中不注入）；
- 一个 `openviking-memory` 技能，指导 Agent 在合适的时机召回与沉淀。

## 1. 准备清单

| 需要 | 说明 |
|---|---|
| OpenViking 服务 | 托管（Volcengine / BytePlus）或自建实例；需要服务地址与 API Key |
| Node.js 18+ | `ov` CLI 的运行依赖（`node -v` 确认） |
| jq | macOS 通常自带；没有则 `brew install jq` |
| Qoder 桌面版 | 支持插件与 hooks 的版本（桌面版实测可用） |

## 2. 第 1 步：准备服务地址与 API Key

- 托管服务：OpenViking 控制台 → 用户管理 → API Key 中创建；BytePlus 用户按其接入指南连接 CLI。
- 自建服务：默认地址 `http://127.0.0.1:1933`；远程部署通常需要 API Key。
- 注意：Key 只保存在你本机的配置里，**不要**发到聊天、写进仓库或插件文件。

## 3. 第 2 步：安装 ov CLI

方式 A（推荐，官方安装器，按提示选择 CLI）：

```bash
curl -fsSL https://openviking.ai/install | bash
```

也可非交互安装（把尖括号替换成你的值，命令含 Key 时注意终端历史）：

```bash
curl -fsSL https://openviking.ai/install | bash -s -- --yes --harness cli --url <服务地址> --api-key <你的 Key>
```

方式 B（已安装 Node.js 环境）：

```bash
npm i -g @openviking/cli
```

## 4. 第 3 步：配置并验证连接

交互式配置：

```bash
ov config
```

- 托管服务：选择「OpenViking 托管服务」→ 选择 Volcengine 或 BytePlus → 填入 API Key；
- 自建服务：选择「自建 / 自定义 URL」→ 填入地址与 Key。

验证：

```bash
ov health
```

看到「已连接（健康）」并显示用户名即成功。常见失败原因：地址写错、Key 无效或过期、公司网络需要代理。

## 5. 第 4 步：安装插件

- 市场安装（上架后）：扩展 → 插件 → 搜索「OpenViking 记忆」→ 安装（用户级）→ 按提示重启 Qoder。
- 本地包：设置 → 插件 → 导入本地文件夹或 ZIP → 启用。

确认「已安装」列表中出现「OpenViking 记忆」且处于启用状态。

## 6. 第 5 步（可选）：配置 openviking MCP

用途：让 Agent 能主动检索、读取原文、写入沉淀。不配置不影响上面的自动注入。

设置 → MCP → 添加：

- 名称：`openviking`
- 地址：`<服务地址>/mcp`
- 请求头：`Authorization: Bearer <你的 Key>`

注意：MCP 配置与 `~/.openviking/ovcli.conf` 是**两份独立凭据**，更换 Key 时两处都要更新。

## 7. 第 6 步：验证插件生效

1. 重启后新开会话，开头应出现「OpenViking 已接入（自动注入）」并附带规则内容；
2. 提一个与你过往工作相关的问题，回答上下文中应出现召回的参考条目；
3. 查看日志 `~/.openviking/logs/qoder-hooks.log`：

```text
[YYYY-MM-DD HH:MM:SS] sessionstart sid=... user=<你的用户名> rules_len=...
[YYYY-MM-DD HH:MM:SS] recall sid=... results=N dur=..s injected=yes
```

## 8. 排障速查

| 现象 | 处理 |
|---|---|
| 没看到注入块 | 确认插件已启用并重启；部分"恢复会话"场景可能不直接显示，但日志有记录 |
| 召回一直为空 | 记忆库可能还没有相关内容；可降低阈值（`OPENVIKING_RECALL_THRESHOLD=0.7`） |
| `ov: command not found` | 确认 `/opt/homebrew/bin`（macOS）或 npm 全局 bin 在 PATH 中 |
| `ov health` 失败 | 先解决地址 / Key / 代理；插件会静默降级为静态提示，不影响对话 |
| MCP 工具搜不到 | 检查第 5 步配置，Key 是否与服务端一致 |

## 9. 配置项速查

| 环境变量 | 默认值 | 说明 |
|---|---|---|
| `OPENVIKING_USER` | 自动（`ov health -o json`） | OpenViking 用户名 |
| `OPENVIKING_RULES_URI` | `viking://user/<user>/resources/AGENTS.md` | 启动时注入的规则文件 |
| `OPENVIKING_RECALL_THRESHOLD` | `0.8` | 召回分数阈值（0.7 更宽松、0.85 更严格） |
| `OPENVIKING_RECALL_LIMIT` | `5` | 单次召回最大条数 |
| `OPENVIKING_HOOK_LOG` | `~/.openviking/logs/qoder-hooks.log` | hook 元数据日志路径 |

## 10. 隐私与卸载

- 隐私：脚本只读 OpenViking；日志仅记录元数据（事件、结果数、耗时、是否注入）；不记录提问与记忆内容。
- 卸载：设置 → 插件 → 用户级 → 「OpenViking 记忆」→ 停用或移除。
