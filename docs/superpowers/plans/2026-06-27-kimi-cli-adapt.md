# Kimi Code CLI 深度适配实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 让 Superpowers CN 技能库在 Kimi Code CLI 上深度适配：并行子代理工作流充分利用 `Agent`/`AgentSwarm` 的并发语义与约束；新增网页预览与调试技能以兼容 Kimi WebBridge；编写计划时针对复杂任务强制输出收益、风险与组件耦合分析。

**Architecture:** 在现有技能目录中增量修改，不破坏其他 harness 的兼容性。动作词汇仍由 harness 专属参考文档映射到具体工具；为 Kimi Code CLI 补充映射、并发约束与 WebBridge 工作流说明。新增技能遵循扁平命名与 YAML frontmatter 规范，保持总 frontmatter ≤ 1024 字符。

**Tech Stack:** Markdown + YAML frontmatter；Bash 基础设施测试；可选 `node`/`yq` 对 frontmatter 做校验。

## Global Constraints

- 不添加第三方依赖到核心技能库。
- 不修改其他 harness（Claude / Codex / Cursor / Gemini / Pi / OpenCode）的 plugin 行为或参考文档。
- 所有技能 `description` 以触发条件开头，总 frontmatter ≤ 1024 字符。
- 技能正文使用动作式语言，不直接出现 harness 专属工具名（如 `Agent`、`AgentSwarm`、`kimi server` 等）；具体工具映射由 `kimi-tools.md` 负责。
- 收益/风险/耦合分析仅在“复杂任务”中强制：大型重构、大范围 bug 修复、跨模块架构调整。
- 所有变更在 `kimi-cli-adapt` worktree 分支上完成；完成后不自动合并，等待用户审阅。

---

### Task 1: 为 `dispatching-parallel-agents` 增加 Kimi Code CLI 并发适配

**Files:**
- Modify: `skills/dispatching-parallel-agents/SKILL.md`
- Modify: `skills/using-superpowers/references/kimi-tools.md`
- Test: `tests/kimi/run-tests.sh`

**Interfaces:**
- Consumes: 现有 `dispatching-parallel-agents` 的“工作模式”、“子智能体提示结构”、“常见错误”等章节。
- Produces: `SKILL.md` 中新增“Kimi Code CLI 并发适配”专节；`kimi-tools.md` 中新增并行派发相关动作映射。

- [ ] **Step 1: 在 `SKILL.md` 中新增 Kimi 并发专节**

  在“工作模式”章节之后插入“Kimi Code CLI 并发适配”，覆盖以下动作词汇（正文不出现工具名）：
  - 派遣单一实现/探索/规划子代理时的参数要求。
  - 同一回复中同时派遣多个子代理以获得并发执行。
  - 当任务相互独立且基于同一份模板派生时，使用基于项目的批量子代理派发；该调用必须是当前回复中唯一的工具调用。
  - 通过环境变量控制并发上限（`KIMI_CODE_AGENT_SWARM_MAX_CONCURRENCY`）。
  - 子代理默认 30 分钟超时；长时间任务可转为后台运行，返回任务 ID 后通过后台任务工具查询结果。
  - 依赖步骤必须顺序执行；只有无共享状态、无顺序依赖的步骤才可并发。
  - 禁止将“通用”作为子代理类型；实现用 coder、只读探索用 explore、规划用 plan。

  示例（动作式语言，不出现工具名）：
  ```markdown
  ## Kimi Code CLI 并发适配

  在 Kimi Code CLI 中，并行的动作映射如下：

  | 意图 | 动作 |
  |------|------|
  | 派遣一个实现者子代理 | 调用“派遣子代理”动作，类型指定为 coder |
  | 派遣一个只读探索子代理 | 类型指定为 explore |
  | 派遣一个架构规划子代理 | 类型指定为 plan |
  | 同时派遣多个独立子代理 | 在同一次回复中连续调用多次“派遣子代理” |
  | 基于同一模板向多个输入派发 | 使用“批量派遣子代理”动作；同一回复中只能有这一次调用 |
  | 子代理结果不需要立即返回 | 使用“后台派遣子代理”并记录任务 ID |

  关键约束：
  - 批量派遣时，模板中必须包含 `{{item}}` 占位符。
  - 环境变量 `KIMI_CODE_AGENT_SWARM_MAX_CONCURRENCY` 可限制同时运行的子代理数量；未设置时按默认爬坡策略启动。
  - 每个子代理固定 30 分钟超时；预期耗时更长的任务应转为后台。
  - 依赖后续子代理结果的任务，必须等待前置子代理完成，不能混入同一批并发调用。
  ```

- [ ] **Step 2: 更新 `kimi-tools.md` 的并行/子代理映射表**

  在现有表格末尾追加：
  ```markdown
  | 同时派遣多个独立子代理 | 同一回复中多次调用 `Agent`；TUI 会将它们分组显示 |
  | 基于模板批量派遣子代理 | `AgentSwarm`；同一回复中只能有这一个工具调用 |
  | 控制并发上限 | 设置环境变量 `KIMI_CODE_AGENT_SWARM_MAX_CONCURRENCY=<正整数>` |
  | 后台运行子代理并稍后取回结果 | `Agent(..., run_in_background: true)` + `TaskOutput` |
  | 查询子代理/后台任务状态 | `TaskList` / `TaskOutput` |
  | 停止后台子代理任务 | `TaskStop` |
  ```

- [ ] **Step 3: 运行 Kimi 插件测试**

  Run: `bash tests/kimi/run-tests.sh`
  Expected: PASS

- [ ] **Step 4: 提交**

  ```bash
  git add skills/dispatching-parallel-agents/SKILL.md skills/using-superpowers/references/kimi-tools.md
  git commit -m "feat(dispatching-parallel-agents): 增加 Kimi Code CLI 子代理并发适配"
  ```

---

### Task 2: 新建 `web-preview-and-debug` 技能

**Files:**
- Create: `skills/web-preview-and-debug/SKILL.md`
- Modify: `skills/using-superpowers/references/kimi-tools.md`
- Test: `tests/kimi/run-tests.sh` + frontmatter 长度校验

**Interfaces:**
- Consumes: Kimi Code CLI 的本地服务器、浏览器、WebBridge 动作映射。
- Produces: 新技能目录与 `SKILL.md`；参考文档中新增“网页预览与调试”动作映射。

- [ ] **Step 1: 创建技能目录与 `SKILL.md` 文件**

  Create: `skills/web-preview-and-debug/SKILL.md`

  Frontmatter（≤ 1024 字符）：
  ```yaml
  ---
  name: web-preview-and-debug
  description: 当需要在浏览器中预览网页、调试前端实现、验证 UI 交互或捕获页面状态以辅助分析时必须使用本技能
  ---
  ```

  正文结构（动作式语言）：
  - **概述**：网页预览与调试是前端交付的关键闭环；本技能提供从启动本地服务器到浏览器验证的完整动作流程。
  - **何时使用**：新增/修改前端组件后、修复样式或交互 bug 时、需要验证响应式布局时、需要向用户展示运行效果时。
  - **不适用**：纯后端接口测试、无需浏览器环境的单元测试、无法通过浏览器访问的 headless 脚本。
  - **工作流**：
    1. 确认项目本地预览命令（如 `npm run dev`、`python -m http.server`）。
    2. 启动本地预览服务器；若需要图形界面，启动本地 Kimi 服务器并在浏览器中打开会话。
    3. 若需操作真实浏览器（登录态、动态内容、截图、点击验证），通过本地 WebBridge 服务连接浏览器扩展，使用 Chrome DevTools Protocol 进行导航、截图、读取页面内容。
    4. 若页面是公开静态内容，可回退到获取 URL 内容的方式做快速检查。
    5. 将发现的问题（console 报错、布局异常、交互失败）记录并返回给主任务。
  - **常见错误**：
    - 未确认本地服务器已启动就尝试访问。
    - 在需要登录态或动态交互的场景中仍使用静态抓取。
    - WebBridge 浏览器扩展未连接或使用了冲突扩展的浏览器主 profile。
    - 截图/页面内容未附带对应的 URL 与视口尺寸说明。
  - **快速参考表**：
    | 意图 | 动作 |
    |------|------|
    | 启动项目本地预览 | 运行项目 dev 脚本 |
    | 打开图形化 Kimi 会话 | 启动本地 Kimi 服务器并打开浏览器 |
    | 操作真实浏览器验证 | 通过本地 WebBridge 服务连接隔离浏览器 profile |
    | 获取公开页面文本 | 获取 URL 内容 |
    | 查询后台预览/调试任务 | 查询后台任务列表 |

- [ ] **Step 2: 更新 `kimi-tools.md` 的网页预览与调试映射**

  在现有表格末尾追加：
  ```markdown
  | 运行项目本地预览命令 | `Bash`（如 `npm run dev`、`pnpm dev`、`python -m http.server`） |
  | 启动本地 Kimi 图形会话 | `kimi server run --open` 或 `kimi web` |
  | 连接并操作浏览器 | 通过 Kimi WebBridge 本地服务 + 浏览器扩展（CDP） |
  | 获取公开页面内容 | `FetchURL` |
  | 捕获页面截图/状态 | Kimi WebBridge 的截图与页面内容读取能力 |
  | 查询后台预览任务 | `TaskList` / `TaskOutput` |
  ```

- [ ] **Step 3: 校验 frontmatter 长度**

  Run:
  ```bash
  node -e "const fs=require('fs'); const t=fs.readFileSync('skills/web-preview-and-debug/SKILL.md','utf8'); const fm=t.split('---')[1]; console.log('frontmatter length:', fm.length); process.exit(fm.length>1024?1:0);"
  ```
  Expected: `frontmatter length: <N>` where N ≤ 1024

- [ ] **Step 4: 运行 Kimi 插件测试**

  Run: `bash tests/kimi/run-tests.sh`
  Expected: PASS

- [ ] **Step 5: 提交**

  ```bash
  git add skills/web-preview-and-debug/SKILL.md skills/using-superpowers/references/kimi-tools.md
  git commit -m "feat(web-preview-and-debug): 新增网页预览与调试技能，兼容 Kimi WebBridge"
  ```

---

### Task 3: 为 `writing-plans` 增加复杂任务的收益/风险/耦合分析

**Files:**
- Modify: `skills/writing-plans/SKILL.md`
- Test: `tests/kimi/run-tests.sh`

**Interfaces:**
- Consumes: 现有 `writing-plans` 的 Task Structure 模板。
- Produces: Task Structure 中增加可选但强制的复杂任务分析字段；新增“何时需要收益风险分析”判定章节。

- [ ] **Step 1: 在 `SKILL.md` 中新增“复杂任务的收益与风险分析”章节**

  在“Task Structure（任务结构）”之后插入新章节，明确：
  - 必须进行分析的任务类型：大型重构、大范围 bug 修复、跨多个模块的架构调整、可能改变公共接口的改动。
  - 不需要进行分析的任务类型：单一文件的小修复、纯文档更新、配置项更名、不影响其他模块的独立新增函数。
  - 每个复杂任务必须包含以下字段：
    - **功能收益**：本任务完成后，具体模块获得了什么能力或性能提升。
    - **问题风险**：改动可能引入的回归、兼容性破坏、性能下降、测试覆盖缺口。
    - **组件配合**：本任务修改的模块如何与上下游组件交互；调用关系、数据流、事件流的变化。
    - **组件耦合**：是否引入新的依赖、是否加重循环依赖、是否让原本独立的模块产生隐性耦合。

  在 Task Structure 的示例中，复杂任务扩展为：
  ```markdown
  **Complex-task analysis (required for large refactoring / wide bugfix / cross-module changes):**
  - 功能收益：[具体模块与收益]
  - 问题风险：[潜在回归与兼容性问题]
  - 组件配合：[与上下游模块的交互方式]
  - 组件耦合：[新增或加重的依赖关系]
  ```

- [ ] **Step 2: 运行 Kimi 插件测试**

  Run: `bash tests/kimi/run-tests.sh`
  Expected: PASS

- [ ] **Step 3: 提交**

  ```bash
  git add skills/writing-plans/SKILL.md
  git commit -m "feat(writing-plans): 复杂任务要求给出收益、风险与组件耦合分析"
  ```

---

### Task 4: 更新 `.kimi-plugin/plugin.json` 的 `skillInstructions`

**Files:**
- Modify: `.kimi-plugin/plugin.json`
- Test: `tests/kimi/run-tests.sh`

**Interfaces:**
- Consumes: 现有 `skillInstructions` 字符串。
- Produces: 在 `skillInstructions` 末尾追加 WebBridge/网页预览相关映射提示，并确保 JSON 仍有效。

- [ ] **Step 1: 追加映射提示**

  在 `skillInstructions` 末尾添加段落：
  ```text
  - When a Superpowers skill says to start a local preview server, open a graphical Kimi session in the browser, or connect to a browser via WebBridge, use the corresponding `Bash` command (`kimi server run --open`, `kimi web`, or the project's dev script) or Kimi WebBridge local service.
  - When a Superpowers skill refers to capturing a page screenshot, reading page state, or automating browser interactions, use Kimi WebBridge capabilities.
  ```

- [ ] **Step 2: 校验 JSON 并运行 Kimi 插件测试**

  Run:
  ```bash
  node -e "JSON.parse(require('fs').readFileSync('.kimi-plugin/plugin.json','utf8')); console.log('JSON OK');"
  bash tests/kimi/run-tests.sh
  ```
  Expected: `JSON OK` and tests PASS

- [ ] **Step 3: 提交**

  ```bash
  git add .kimi-plugin/plugin.json
  git commit -m "chore(kimi-plugin): 在 skillInstructions 中补充网页预览与 WebBridge 映射"
  ```

---

### Task 5: 全量基础设施测试与版本同步检查

**Files:**
- Test: `tests/hooks/test-session-start.sh`
- Test: `tests/shell-lint/test-lint-shell.sh`
- Test: `tests/kimi/run-tests.sh`
- Test: `scripts/bump-version.sh --check`（如 `jq` 可用）

**Interfaces:**
- Consumes: 前面四个任务产生的所有变更。
- Produces: 测试通过报告；如发现问题则产生修复提交。

- [ ] **Step 1: 运行 hooks 测试**

  Run: `bash tests/hooks/test-session-start.sh`
  Expected: STATUS: PASSED

- [ ] **Step 2: 运行 shell lint 测试**

  Run: `bash tests/shell-lint/test-lint-shell.sh`
  Expected: All shell lint script tests passed

- [ ] **Step 3: 运行 Kimi 插件测试**

  Run: `bash tests/kimi/run-tests.sh`
  Expected: PASS

- [ ] **Step 4: 检查版本同步（可选，若 `jq` 可用）**

  Run: `bash scripts/bump-version.sh --check`
  Expected: exit 0

- [ ] **Step 5: 修复任何失败并提交**

  若上述测试失败，定位到具体文件并修复；修复后再次运行相关测试，然后提交：
  ```bash
  git add <files>
  git commit -m "fix: 修复基础设施测试发现的问题"
  ```

---

## Self-Review

1. **Spec coverage:** 三项适配均对应到任务 1–4；任务 5 负责全量验证。
2. **Placeholder scan:** 无 TBD/TODO；所有步骤给出具体文件路径、命令与预期输出。
3. **Type consistency:** 不涉及代码类型；所有引用文件名与路径在仓库中已确认存在。
4. **Range clarity:** 任务 1 和 3 仅修改现有技能；任务 2 新建技能；任务 4 仅更新 Kimi plugin manifest；任务 5 验证。各任务边界清晰，可独立测试。

## Execution Handoff

**Plan complete and saved to `docs/superpowers/plans/2026-06-27-kimi-cli-adapt.md`.**

Two execution options:

1. **Subagent-Driven (recommended)** — I dispatch a fresh subagent per task, review between tasks, fast iteration.
2. **Inline Execution** — Execute tasks in this session using executing-plans, batch execution with checkpoints.

Please review the plan first. Which approach would you like to use after approval?
