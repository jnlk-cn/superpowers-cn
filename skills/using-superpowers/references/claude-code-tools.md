# Claude Code 工具映射

Skill 以动作表达需求（"dispatch a subagent"、"create a todo"、"read a file"）。在 Claude Code 中，这些动作会映射到下方的工具。

## 工具

| Skill 请求的动作 | Claude Code 工具 |
|----------------------|------------------|
| 读取文件 | `Read` |
| 创建新文件 | `Write` |
| 编辑文件 | `Edit` |
| 运行 shell 命令 | `Bash` |
| 搜索文件内容 | `Grep` |
| 按名称查找文件 | `Glob` |
| 获取 URL | `WebFetch` |
| 搜索网页 | `WebSearch` |
| 调用 Skill | `Skill` |
| 分派子代理（`Subagent (general-purpose):` 模板） | `Agent`（旧版本命名为 `Task`） |
| 多并行分派 | 在一次响应中发起多个 `Agent` 调用 |
| 任务跟踪（"create a todo"、"mark complete"） | `TaskCreate`、`TaskUpdate`、`TaskList`、`TaskGet`；在 `claude -p` / Agent SDK 中为 `TodoWrite`，除非设置了 `CLAUDE_CODE_ENABLE_TASKS=1` |
| 后台进程 / 子代理生命周期（读取输出、取消） | `TaskOutput`、`TaskStop` — 这些与上述待办工具有所不同，适用于运行中的 shell、子代理和远程会话 |

## 说明文件

当 Skill 提到 "your instructions file" 时，在 Claude Code 中指的是 **`CLAUDE.md`**。Claude Code 会从当前工作目录向上遍历目录树，并沿途拼接所有找到的 `CLAUDE.md` 和 `CLAUDE.local.md`。标准位置：

| 作用范围 | 位置 |
|-------|----------|
| 项目（团队共享） | `./CLAUDE.md` 或 `./.claude/CLAUDE.md` |
| 用户全局 | `~/.claude/CLAUDE.md` |
| 本地私有（已加入 gitignore） | `./CLAUDE.local.md` |
| 托管策略（组织范围） | `/Library/Application Support/ClaudeCode/CLAUDE.md`（macOS）、`/etc/claude-code/CLAUDE.md`（Linux/WSL）、`C:\Program Files\ClaudeCode\CLAUDE.md`（Windows） |

CLAUDE.md 文件可以通过 `@path/to/file` 导入来引用额外内容（相对或绝对路径，最多五层跳转）。子目录中的 CLAUDE.md 文件也会被自动发现，并在 Claude Code 读取这些子目录中的文件时按需加载。

Claude Code **不会**直接读取 `AGENTS.md`。如果项目已经为其他 Agent 维护了 `AGENTS.md`，请从 `CLAUDE.md` 中导入它，以便两个运行时共享相同的说明：

```markdown
@AGENTS.md

## Claude Code

(Claude-Code-specific instructions go here.)
```

如需路径作用域规则和大型项目的组织方式，请参阅 `.claude/rules/`（规则可以通过 `paths` 前置元数据限定到特定文件，并按需加载）。

## 个人 Skill 目录

用户级 Skill 位于 **`~/.claude/skills/`**。每个 Skill 是一个子目录，包含 `SKILL.md`（带有 `name` 和 `description` 前置元数据）以及所有支持文件。Claude Code 目前不识别 Codex、Copilot CLI 和 Gemini CLI 所读取的跨运行时路径 `~/.agents/skills/`；如果你未来依赖跨运行时支持，请对照 [官方 Skill 文档](https://code.claude.com/docs/en/skills) 进行确认。
