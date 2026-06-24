# Antigravity CLI (`agy`) 工具映射

Skill 通过动作指令来表达（"调度子代理"、"创建待办"、"读取文件"）。在 Antigravity CLI (`agy`) 上，这些动作会解析为下表中的工具。

| Skill 请求的动作 | Antigravity CLI 等价工具 |
|----------------------|----------------------|
| Read a file | `view_file` |
| Create a new file | `write_to_file` |
| Edit a file | `replace_file_content` |
| Edit a file in several places at once | `multi_replace_file_content` |
| Run a shell command | `run_command` |
| Search file contents | `grep_search` |
| Find files by name / list a directory | `list_dir`（没有专门的 glob 工具——将 `list_dir` 与 `grep_search` 结合使用） |
| Fetch a URL | `read_url_content` |
| Search the web | `search_web` |
| Pose a structured question to your human partner | `ask_question` |
| Dispatch a subagent (`Subagent (general-purpose):` template) | 使用内置 `TypeName` 调用 `invoke_subagent`——通用完整能力工作使用 `self`，只读研究使用 `research`（参见 [Subagent support](#subagent-support)） |
| Multiple parallel dispatches | 在一个 `invoke_subagent` 调用的 `Subagents` 数组中放入多个条目 |
| Task tracking ("create a todo", "mark complete") | 一个 **task artifact**——使用 `write_to_file`，设置 `IsArtifact: true` 和 `ArtifactType: "task"`（参见 [Task tracking](#task-tracking)）。**不要**使用 `manage_task`，它用于管理后台进程。 |

## 调用 skill —— 读取它的 `SKILL.md`

Antigravity 会在每次会话开始时向你展示每个已安装 skill 的 `name` + `description`，但它**没有 `Skill`/`activate_skill` 工具**。要加载一个 skill，请使用 `view_file` **读取它的 `SKILL.md`，并在该 skill 适用时设置 `IsSkillFile: true`**——例如，使用 `view_file` 读取 `.../plugins/superpowers/skills/<skill-name>/SKILL.md` 并设置 `IsSkillFile: true`。

（`IsSkillFile` 是 `agy` 自身的信号，表示你读取文件是为了*执行其中的指令*，而不是为了编辑或预览——每当你加载 skill 时都应该设置它。）

这是该 harness 上官方推荐的 skill 加载机制。通用规则"永远不要手动读取 skill 文件"的含义是"不要绕过你所在平台的 skill 加载机制"——而在 Antigravity 上，读取 `SKILL.md` *就是*该机制。读取它是在遵守规则，而不是违反规则。

你已经知道有哪些 skill 以及它们的用途：它们的名称和描述在会话开始时就已经展示在你面前。当某个描述与你即将执行的任务相匹配时，在行动之前先读取该 skill 的 `SKILL.md`。

## Subagent 支持

Antigravity 使用 `invoke_subagent` 调度子代理，在 `Subagents` 数组中为每个子代理传递一个 `TypeName`。有两个 `TypeName` 是**内置**的——直接使用即可，无需 `define_subagent`：

- **`self`**——你的完整副本，拥有你所有的工具（包括 `write_to_file`/`replace_file_content`/`run_command`）。通用工作的安全默认选择：实现功能、修复问题、任何需要编辑文件或运行命令的任务。
- **`research`**——只读（可读取文件、`grep_search`、抓取网页/URL；不能写入或执行命令）。当你明确需要一个不能做任何更改的子代理时使用——用于调查和只读审查。

只有在需要自定义系统提示或能力组合时才调用 `define_subagent`：设置 `enable_write_tools: true` 以授予文件编辑权限**以及** `run_command`，设置 `enable_subagent_tools` 以允许嵌套调度，设置 `enable_mcp_tools` 以启用 MCP。然后使用你给它起的名字调用它。（`manage_subagents` 用于列出/终止正在运行的子代理。）

Skill 使用 `Subagent (general-purpose):` 进行调度，可能引用提示模板文件（例如 `superpowers:subagent-driven-development` 的 `./implementer-prompt.md`），也可能提供内联提示。在 Antigravity 上：

| Skill 调度形式 | Antigravity 等价方式 |
|---------------------|----------------------|
| 实现者风格的 `*-prompt.md` 模板（编写代码、运行测试） | 填充模板，然后使用 `TypeName: "self"` 和填充后的提示调用 `invoke_subagent` |
| 只读审查者模板（`task-reviewer`、`code-reviewer`、`requesting-code-review` 的 `./code-reviewer.md`） | 使用 `TypeName: "research"` 和填充后的审查模板调用 `invoke_subagent` |
| 内联提示（没有引用模板） | 使用 `TypeName: "self"`（如果任务只读则使用 `"research"`）和提供的内联提示调用 `invoke_subagent` |

### 提示填充

Skill 提供的提示模板包含 `{WHAT_WAS_IMPLEMENTED}` 或 `[FULL TEXT of task]` 等占位符。在将完整提示传递给 `invoke_subagent` 之前，先填充所有占位符。提示模板本身包含代理的角色、审查标准和预期输出格式——子代理会按照模板执行。

### 并行调度

将多个条目放入单个 `invoke_subagent` 调用的 `Subagents` 数组中，即可并行运行相互独立的子代理工作。有依赖关系的任务保持顺序执行，但不要因为为了保留更简洁的历史记录就将相互独立的子代理任务串行化。

## Task tracking

Antigravity **没有 todo / `TodoWrite` 工具**（`manage_task` 用于管理后台进程——`list`/`kill`/`status`/`send_input`——它*不是*检查清单）。当某个 skill 要求创建待办列表或跟踪任务时，请维护一个 **task artifact**：一个 Markdown 检查清单，使用 `write_to_file` 保存（设置 `IsArtifact: true`、`ArtifactMetadata.ArtifactType: "task"`），并通过 `replace_file_content` / `multi_replace_file_content` 持续更新。

在任何多步骤任务开始时，创建一个 task artifact，列出计划中的每一步。每完成一步，就编辑该 artifact 将其标记为完成（`- [x]`）。如果计划发生变化，更新检查清单。保持它始终最新——它是你剩余工作的唯一真实来源；一旦对话变得很长，在开始前先重新读取它。
