---
name: openviking-skills
description: 查找、使用、创建、共享存放在 OpenViking 里的技能。当任务适合已有 OpenViking 技能、搜索结果指向某个技能，或用户要求把方法保存/安装/共享/迁移为技能时使用。
---

# OpenViking 技能管理

在 OpenViking 中管理可复用技能（SKILL.md）。具体目录与命名以 `resources/AGENTS.md` 为准。

## 何时使用

- 检索结果或会话中出现了存于 OpenViking 的技能，且与当前任务匹配；
- 用户说"把这个方法存成技能""安装这个技能""把我的技能传到 OpenViking"；
- 需要在多个客户端/机器之间复用同一套操作流程。

## 查找与读取

- 用 `find` 或 `search` 并加 `context_type="skill"`，按任务关键词检索；命中后用 `read` 打开 `SKILL.md`。
- 常见位置：私有技能在 `viking://user/<user>/skills/`，账号共享在 `viking://agent/skills/`。
- 使用前先完整读 `SKILL.md`，按其中的步骤执行；技能附带的辅助文件按其相对路径读取。

## 创建与更新

1. 内容写成单个 `SKILL.md`：frontmatter 需要 `name`（与目录名一致）与 `description`（写清触发场景）。
2. 用 `add_skill` 安装；同名安装表示替换旧版本，更新前先读回原内容，避免覆盖他人维护的共享技能。
3. 辅助文件随技能一起安装；技能内不写密钥、令牌或本机私有路径。

## 共享与迁移

- 共享技能前先说明影响范围（会进入账号级 `agent/skills`，其他客户端可见）。
- 依赖本机凭据、绝对路径或本地状态的流程，保留在本地客户端，不要迁入共享技能。
- 迁移本地技能目录前先列出清单，逐个确认后再安装。

## 收尾

- 写入或更新技能后用 `read` 读回确认；在回复末尾说明新增/更新了哪个技能的哪个 URI。
