# Superpowers CN for Kimi Code

在 [Kimi Code](https://github.com/MoonshotAI/kimi-code) 中使用 Superpowers CN（中文触发词优化版）的完整指南。

> 注意：Kimi Code 插件市场中的 `Superpowers` 通常指向上游原版 [`obra/superpowers`](https://github.com/obra/superpowers)。要安装本中文优化版，请直接从本仓库 URL 安装。

## 安装

```text
/plugins install https://github.com/jnlk-cn/superpowers-cn
```

若要安装指定分支（例如测试未发布的 `dev` 改动）：

```text
/plugins install https://github.com/jnlk-cn/superpowers-cn/tree/dev
```

Kimi Code 的插件改动需要在新会话中生效。安装、更新、启用、禁用或重载插件后，请执行：

```text
/new
```

## 工作原理

Kimi 插件清单位于 `.kimi-plugin/plugin.json`，它做三件事：

1. 让 Kimi Code 读取本仓库的 `skills/` 目录。
2. 通过 `sessionStart.skill` 在会话启动时加载 `using-superpowers` 引导 skill。
3. 通过 `skillInstructions` 提供 Kimi 专属的工具映射。

Kimi Code 直接从本仓库读取 Superpowers skills，不需要复制、软链接或 hook。

## 工具映射

Superpowers skills 用动作描述（而非某个运行时的具体工具名）。在 Kimi Code 中，它们映射为：

- "Ask the user" / "ask clarifying questions" -> `AskUserQuestion`
- "Create a todo" / "mark complete in todo list" -> `TodoList`
- "Dispatch a subagent" -> `Agent`
- "Invoke a skill" -> Kimi Code 的原生 `Skill` 工具
- "Read a file" / "write a file" / "edit a file" -> `Read`, `Write`, `Edit`
- "Run a shell command" -> `Bash`
- "Search file contents" -> `Grep`
- "Find files by path or pattern" -> `Glob`
- "Fetch a URL" -> `FetchURL`
- "Search the web" -> `WebSearch`

## 更新

```text
/plugins
```

选择 Superpowers CN 并更新。更新后执行 `/new` 开启新会话。

## 故障排查

### 插件没有加载

1. 运行 `/plugins info superpowers-cn` 查看诊断信息。
2. 确认插件已启用。
3. 安装或更新后执行 `/new` 开启新会话。

### 直装 GitHub 仓库时使用了旧版本

Kimi Code 对裸仓库 URL 可能安装最新的 GitHub release。要测试未发布改动，请显式指定分支：

```text
/plugins install https://github.com/jnlk-cn/superpowers-cn/tree/dev
```

### Skills 没有触发

1. 确认 `/plugins info superpowers-cn` 显示插件已启用。
2. 执行 `/new` 开启新会话。
3. 尝试验收提示：`我想做一个 React Todo List`。正常安装会先加载 `brainstorming` skill，然后再写代码。
