# Copilot CLI 工具映射

Skill 以动作表达（"派遣子代理"、"创建待办"、"读取文件"）。在 Copilot CLI 中，这些动作对应如下工具。

| Skill 请求的动作 | Copilot CLI 对应工具 |
|----------------------|----------------------|
| 读取文件 | `view` |
| 创建 / 编辑 / 删除文件 | `apply_patch`（Copilot CLI 没有独立的创建/编辑/写入工具） |
| 运行 shell 命令 | `bash` |
| 搜索文件内容 | `rg`（ripgrep；Copilot CLI 未提供 `grep` 工具） |
| 按名称查找文件 | `glob` |
| 获取 URL | `web_fetch` |
| 搜索网络 | `web_search` |
| 调用 skill | `skill` |
| 派遣子代理（`Subagent (general-purpose):` 模板） | `task`，并设置 `agent_type: "general-purpose"`（其他可用类型：`explore`、`task`、`code-review`、`research`、`configure-copilot`） |
| 多个并行派遣 | 一次响应中发起多个 `task` 调用 |
| 子代理状态/输出/控制 | `read_agent`、`list_agents`、`write_agent` |
| 任务跟踪（"创建待办"、"标记完成"） | `update_todo` |
| 进入 / 退出计划模式 | 无对应工具 —— 保持在主会话中 |

## 指令文件

当 skill 提到"你的指令文件"时，在 Copilot CLI 中指的是仓库根目录下的 **`AGENTS.md`**。如果同时存在 `AGENTS.md` 和 `.github/copilot-instructions.md`，Copilot 会读取两者。

## 个人 skill 目录

用户级 skill 存放在 **`~/.copilot/skills/`**。Copilot CLI 也识别跨运行时的别名 **`~/.agents/skills/`**，该目录与 Codex 和 Gemini CLI 共享。每个 skill 是一个子目录，包含一个 `SKILL.md`（带有 `name` 和 `description` 的 YAML frontmatter）。

## 异步 shell 会话

Copilot CLI 支持持久化的异步 shell 会话：

| 工具 | 用途 |
|------|---------|
| `bash`，设置 `mode: "async"`（可选 `detach: true`） | 在后台启动长时间运行的命令；返回 `shellId` |
| `write_bash` | 向运行中的异步会话发送输入 |
| `read_bash` | 读取异步会话的输出 |
| `stop_bash` | 终止异步会话 |
| `list_bash` | 列出所有活动的 shell 会话 |

## 其他 Copilot CLI 工具

| 工具 | 用途 |
|------|---------|
| `store_memory` | 持久化保存代码库事实，供未来会话使用 |
| `report_intent` | 用当前意图更新 UI 状态栏 |
| `sql` | 查询会话的 SQLite 数据库（待办、元数据） |
| `fetch_copilot_cli_documentation` | 查阅 Copilot CLI 文档 |
| GitHub MCP 工具（`github-mcp-server-*`） | 原生 GitHub API 访问（议题、PR、代码搜索） |
