# Gemini CLI 工具映射

Skill 中的动作描述（如“分派子代理”、“创建待办”、“读取文件”）在 Gemini CLI 中对应以下工具。

| Skill 请求的操作 | Gemini CLI 对应工具 |
|----------------------|----------------------|
| 读取文件 | `read_file` |
| 同时读取多个文件 | `read_many_files` |
| 创建新文件 | `write_file` |
| 编辑文件 | `replace` |
| 运行 shell 命令 | `run_shell_command` |
| 搜索文件内容 | `grep_search` |
| 按名称查找文件 | `glob` |
| 列出文件和子目录 | `list_directory` |
| 获取 URL | `web_fetch` |
| 搜索网页 | `google_web_search` |
| 调用 skill | `activate_skill` |
| 分派子代理（`Subagent (general-purpose):` 模板） | `invoke_agent` 并设置 `agent_name: "generalist"`（也可通过聊天语法 `@generalist` 调用——详见[子代理支持](#子代理支持)） |
| 多并行分派 | 在同一条回复中发起多个 `invoke_agent` 调用 |
| 任务跟踪（“创建待办”、“标记完成”） | `write_todos`（状态：pending、in_progress、completed、cancelled、blocked） |

## 说明文件

当 skill 提到“你的说明文件”时，在 Gemini CLI 中指的是 **`GEMINI.md`**。Gemini CLI 会按层级加载 `GEMINI.md`：全局文件位于 `~/.gemini/GEMINI.md`，工作区目录及其祖先目录中的项目级文件，以及工具访问这些目录时对应的子目录 `GEMINI.md` 文件。

## 个人 skill 目录

用户级 skill 存放在 **`~/.gemini/skills/`**，而 **`~/.agents/skills/`** 是跨运行时的别名（与 Codex 和 Copilot CLI 共享）。当两个目录在同一作用域同时存在时，`.agents/skills/` 优先级更高。每个 skill 是一个子目录，内含 `SKILL.md`（带有 `name` 和 `description` 前置元数据）。

## 子代理支持

Gemini CLI 通过 `invoke_agent` 工具分派子代理，该工具接收 `agent_name` 和 `prompt` 参数。同样的分派操作也提供了聊天语法快捷方式：输入 `@generalist <prompt>` 等同于调用 `invoke_agent` 并设置 `agent_name: "generalist"`。内置代理名称包括 `generalist`、`cli_help`、`codebase_investigator`，以及（启用浏览器工具时）`browser_agent`。

Skill 使用 `Subagent (general-purpose):` 进行分派，既可以引用提示词模板文件（例如 `superpowers:subagent-driven-development` 的 `./implementer-prompt.md`），也可以提供内联提示词。在 Gemini CLI 中：

| Skill 分派形式 | Gemini CLI 对应方式 |
|---------------------|----------------------|
| 引用 `*-prompt.md` 模板（implementer、task-reviewer、code-reviewer 等） | 填充模板后，使用 `agent_name: "generalist"` 和填充好的提示词调用 `invoke_agent` |
| 引用 `superpowers:requesting-code-review` 的 `./code-reviewer.md` | 使用 `agent_name: "generalist"` 和填充好的审阅模板调用 `invoke_agent` |
| 内联提示词（未引用模板） | 使用 `agent_name: "generalist"` 和你的内联提示词调用 `invoke_agent` |

### 提示词填充

Skill 提供带有占位符（如 `{WHAT_WAS_IMPLEMENTED}` 或 `[FULL TEXT of task]`）的提示词模板。在将完整提示词传给 `invoke_agent` 之前，必须填充所有占位符。提示词模板本身包含代理的角色、审阅标准和预期输出格式——子代理会遵循该模板执行。

### 并行分派

Gemini CLI 支持并行分派子代理。在同一条回复中发出多个 `invoke_agent` 调用（或在一个提示词中使用多个 `@generalist` 调用），即可并行运行独立的子代理任务。有依赖关系的任务应保持顺序，但不要为了让历史记录更简洁而将独立的子代理任务串行化。

## Gemini CLI 其他工具

这些工具是 Gemini CLI 独有的：

| 工具 | 用途 |
|------|---------|
| `save_memory`（旧版） | 当 `experimental.memoryV2 = false` 时，在会话之间持久化事实 |
| `get_internal_docs` | 查询 Gemini CLI 自带的文档 |
| `ask_user` | 向用户提出结构化问题（文本 / 单选 / 多选） |
| `enter_plan_mode` / `exit_plan_mode` | 进入或退出只读计划模式 |
| `update_topic` | 更新当前对话的主题 / 战略意图元数据 |
| `complete_task` | 表示 Gemini 子代理已完成，并将其结果返回给父代理 |
| `tracker_create_task`、`tracker_update_task`、`tracker_get_task`、`tracker_list_tasks`、`tracker_add_dependency`、`tracker_visualize` | 支持依赖关系和可视化的强大任务跟踪器 |
| `read_mcp_resource`、`list_mcp_resources` | 访问 MCP 资源 |
