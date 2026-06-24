# Pi 工具映射

技能通过动作来表达（"dispatch a subagent"、"create a todo"、"read a file"）。在 Pi 上，这些动作会映射为以下工具。

| 技能请求的动作 | Pi 对应工具 |
| --- | --- |
| 调用技能 | Pi 原生技能：使用 `read` 加载相关的 `SKILL.md`，或让用户使用 `/skill:name` |
| 读取文件 | `read` |
| 创建文件 | `write` |
| 编辑文件 | `edit` |
| 运行 shell 命令 | `bash` |
| 搜索文件内容 | 可用时使用 `grep`；否则使用 `bash` 配合 `rg`/`grep` |
| 按名称查找文件 | 使用 `find` 或 `bash` 配合 shell 通配符 |
| 列出文件和子目录 | 可用时使用 `ls`；否则使用 `bash` 配合 `ls` |
| 分派子代理（`Subagent (general-purpose):` 模板） | 如果已安装，使用子代理工具，例如 `pi-subagents` 提供的 `subagent` |
| 任务跟踪（"create a todo"、"mark complete"） | 如果已安装待办/任务工具则使用，否则在计划文件或 `TODO.md` 中跟踪任务 |

## 技能

Pi 会从配置的技能目录和已安装的 Pi 包中发现技能。Superpowers 的 Pi 包应通过其 `pi.skills` 清单条目暴露 `skills/` 目录。Pi 没有提供 Claude Code 的 `Skill` 工具，但代理仍应遵循 Superpowers 规则：当某个技能适用时，在回复前先加载并遵循该技能。

## 子代理

Pi 核心不附带标准子代理工具。`pi-subagents` 包是一个强大的可选配套组件，它提供了 `subagent` 工具，支持单代理、链式、并行、异步、分叉上下文以及恢复/状态工作流。如果没有可用的子代理工具，请勿伪造 `Task` 调用；在当前会话中顺序执行，或说明可选的子代理功能尚未安装。

## 任务列表

Pi 核心不附带标准任务列表工具。如果已安装待办/任务扩展，请使用其文档中说明的工具。否则，使用 Superpowers 计划文件、Markdown 清单，或仓库本地的 `TODO.md` 来跟踪任务。较旧的 Superpowers 文档可能会提到 `TodoWrite`；请将其视为上述任务跟踪动作。
