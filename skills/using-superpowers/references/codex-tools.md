# Codex 工具映射

技能通过动作来表达（"调度子代理"、"创建待办"、"读取文件"）。在 Codex 中，这些动作会解析为下方的工具。

| 技能请求的动作 | Codex 对应工具 |
|----------------------|------------------|
| 读取文件 | `shell`（例如 `cat`、`head`、`tail`）— Codex 通过 shell 读取文件 |
| 创建 / 编辑 / 删除文件 | `apply_patch`（用于创建、更新、删除的结构化差异） |
| 运行 shell 命令 | `shell` |
| 搜索文件内容 | `shell`（例如 `grep`、`rg`） |
| 按名称查找文件 | `shell`（例如 `find`、`ls`） |
| 获取 URL | 使用 `curl` / `wget` 的 `shell` — Codex 没有原生的 fetch 工具 |
| 搜索网页 | `web_search`（默认启用；可在 `config.toml` 中通过顶层 `web_search` 设置进行配置 — 可选 `live`、`cached` 或 `disabled`） |
| 调用技能 | 技能原生加载 — 只需遵循其说明即可 |
| 调度子代理（`Subagent (general-purpose):` 模板） | `spawn_agent`（参见 [子代理调度需要多代理支持](#子代理调度需要多代理支持)） |
| 多个并行调度 | 一次响应中发起多个 `spawn_agent` 调用 |
| 等待子代理结果 | `wait_agent` |
| 完成后释放子代理槽位 | `close_agent` |
| 任务跟踪（"创建待办"、"标记完成"） | `update_plan` |

## 说明文件

当技能提到"你的说明文件"时，在 Codex 中指的是项目根目录下的 **`AGENTS.md`**。Codex 还会读取 `~/.codex/AGENTS.md` 作为全局上下文，而项目树或 `~/.codex/` 中的 `AGENTS.override.md` 在存在时具有更高优先级。Codex 会从项目根目录向下遍历到当前工作目录，沿途拼接找到的 `AGENTS.md` 文件，总大小上限为 `project_doc_max_bytes`（默认 32 KiB）。

## 个人技能目录

用户级技能位于 **`$CODEX_HOME/skills/`**（默认为 `~/.codex/skills/`）。Codex 还会读取跨运行时的共享路径 **`~/.agents/skills/`**（与 Copilot CLI 和 Gemini CLI 共享）。当同一作用域下两个目录同时存在时，Codex 会将它们作为独立的技能目录同时加载 — Codex 官方文档目前未说明二者之间的优先级。每个技能是一个子目录，其中包含一个带有 `name` 和 `description` 前置元数据的 `SKILL.md` 文件。

## 子代理调度需要多代理支持

在你的 Codex 配置（`~/.codex/config.toml`）中添加：

```toml
[features]
multi_agent = true
```

这会启用 `spawn_agent`、`wait_agent` 和 `close_agent`，以支持 `dispatching-parallel-agents` 和 `subagent-driven-development` 等技能。

旧版本说明：在 `rust-v0.115.0` 之前的 Codex 版本中，已生成代理的等待操作通过 `wait` 暴露。当前 Codex 使用 `wait_agent` 作为已生成代理的结果工具。`wait` 现在属于代码模式下的 `exec/wait`，用于通过 `cell_id` 恢复一个已挂起的 exec 单元格；它不再是子代理结果工具。

## 环境检测

创建 worktree 或完成分支的技能应先用只读 git 命令检测环境，然后再继续：

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
BRANCH=$(git branch --show-current)
```

- `GIT_DIR != GIT_COMMON` → 当前已在 linked worktree 中（跳过创建）
- `BRANCH` 为空 → detached HEAD（无法从沙箱中执行 branch/push/PR）

参见 `using-git-worktrees` 的步骤 0 和 `finishing-a-development-branch` 的步骤 1，了解每个技能如何使用这些信号。

## Codex App 完成工作

当沙箱阻止 branch/push 操作（detached HEAD 或外部管理的 worktree）时，代理应提交所有工作，并告知用户使用 App 的原生控件：

- **"Create branch"** — 命名分支，然后通过 App UI 执行 commit/push/PR
- **"Hand off to local"** — 将工作转移到用户的本地 checkout

代理仍可运行测试、暂存文件，并输出建议的分支名称、提交信息和 PR 描述供用户复制。
