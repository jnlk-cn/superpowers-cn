# Skill 编写最佳实践

> 学习如何编写有效的 Skill，让 agent 能够成功发现并有效使用。

优秀的 Skill 简洁、结构清晰，并经过真实使用场景验证。本指南提供实用的编写决策，帮助你写出 agent 能够发现并有效使用的 Skill。

关于 Skill 工作原理的概念性背景，请参阅 [Skills 概述](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)。

## 核心原则

### 简洁是关键

[上下文窗口](https://platform.claude.com/docs/en/build-with-claude/context-windows)是一种公共资源。你的 Skill 会与 agent 需要了解的其他所有内容共享上下文窗口，包括：

* 系统提示
* 对话历史
* 其他 Skill 的元数据
* 你的实际请求

Skill 中的每个 token 并非都会立即产生成本。启动时，只有所有 Skill 的元数据（`name` 和 `description`）会被预加载。agent 只在 Skill 相关时才会读取 SKILL.md，并且只在需要时读取其他文件。然而，SKILL.md 保持简洁仍然很重要：一旦 agent 加载了它，每个 token 都会与对话历史和其他上下文竞争。

**默认假设**：agent 已经非常聪明

只添加 agent 尚不了解的上下文。质疑每一条信息：

* "agent 真的需要这个解释吗？"
* "我可以假设 agent 已经知道这一点吗？"
* "这段文字值得它消耗的 token 成本吗？"

**好示例：简洁**（约 50 个 token）：

````markdown  theme={null}
## 提取 PDF 文本

使用 pdfplumber 提取文本：

```python
import pdfplumber

with pdfplumber.open("file.pdf") as pdf:
    text = pdf.pages[0].extract_text()
```
`````

**坏示例：过于冗长**（约 150 个 token）：

```markdown  theme={null}
## 提取 PDF 文本

PDF（Portable Document Format）文件是一种常见的文件格式，其中包含
文本、图像和其他内容。要从 PDF 中提取文本，你需要
使用一个库。市面上有很多 PDF 处理库可供选择，但我们
推荐使用 pdfplumber，因为它易于使用且能处理大多数情况。
首先，你需要使用 pip 安装它。然后你可以使用下面的代码...
```

简洁版本假设 agent 知道什么是 PDF 以及如何使用库。

### 设置适当的自由度

根据任务的脆弱性和可变性调整具体程度。

**高自由度**（基于文本的指令）：

适用场景：

* 多种方法都有效
* 决策依赖上下文
* 启发式方法指导方案

示例：

```markdown  theme={null}
## 代码审查流程

1. 分析代码结构和组织
2. 检查潜在 bug 或边界情况
3. 提出可读性和可维护性改进建议
4. 验证是否符合项目约定
```

**中等自由度**（带参数的伪代码或脚本）：

适用场景：

* 存在首选模式
* 允许一定变化
* 配置会影响行为

示例：

````markdown  theme={null}
## 生成报告

使用此模板并根据需要进行自定义：

```python
def generate_report(data, format="markdown", include_charts=True):
    # 处理数据
    # 以指定格式生成输出
    # 可选择是否包含可视化图表
```
`````

**低自由度**（特定脚本，很少或没有参数）：

适用场景：

* 操作脆弱且容易出错
* 一致性至关重要
* 必须遵循特定顺序

示例：

````markdown  theme={null}
## 数据库迁移

准确运行以下脚本：

```bash
python scripts/migrate.py --verify --backup
```

请勿修改命令或添加额外参数。
`````

**类比**：将 agent 想象成探索路径的机器人：

* **两侧是悬崖的窄桥**：只有一条安全的前进路径。提供具体的护栏和精确指令（低自由度）。示例：必须按精确顺序执行的数据库迁移。
* **没有障碍物的开阔地**：很多路径都能成功。给出大致方向，相信 agent 会找到最佳路线（高自由度）。示例：代码审查，其中最佳方法由上下文决定。

### 在所有计划使用的模型上测试

Skill 是对模型的补充，因此效果取决于底层模型。在所有计划搭配使用的模型上测试你的 Skill。

**按模型划分的测试注意事项**：

* **Claude Haiku**（快速、经济）：Skill 是否提供了足够的指导？
* **Claude Sonnet**（均衡）：Skill 是否清晰高效？
* **Claude Opus**（强大推理）：Skill 是否避免了过度解释？

对 Opus 效果完美的内容可能需要为 Haiku 提供更多细节。如果你计划在多个模型上使用 Skill，应力求编写对所有模型都效果良好的指令。

## Skill 结构

<Note>
  **YAML Frontmatter**：SKILL.md 的 frontmatter 需要两个字段：

  * `name` - Skill 的可读名称（最多 64 个字符）
  * `description` - 一行描述，说明 Skill 的作用以及何时使用它（最多 1024 个字符）

  关于完整的 Skill 结构细节，请参阅 [Skills 概述](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#skill-structure)。
</Note>

### 命名约定

使用一致的命名模式，让 Skill 更易于引用和讨论。我们建议使用**动名词形式**（动词 + -ing）作为 Skill 名称，因为这能清楚描述 Skill 提供的活动或能力。

**良好命名示例（动名词形式）**：

* "Processing PDFs"
* "Analyzing spreadsheets"
* "Managing databases"
* "Testing code"
* "Writing documentation"

**可接受的替代形式**：

* 名词短语："PDF Processing"、"Spreadsheet Analysis"
* 动作导向："Process PDFs"、"Analyze Spreadsheets"

**应避免**：

* 模糊名称："Helper"、"Utils"、"Tools"
* 过于通用："Documents"、"Data"、"Files"
* Skill 集合中不一致的命名模式

一致的命名让以下方面更容易：

* 在文档和对话中引用 Skill
* 一眼看出 Skill 的作用
* 整理和搜索多个 Skill
* 维护专业、连贯的 Skill 库

### 编写有效的 description

`description` 字段用于启用 Skill 发现，应同时包含 Skill 的作用和使用时机。

<Warning>
  **请始终使用第三人称**。description 会被注入到系统提示中，不一致的人称视角可能导致发现性问题。

  * **好**："处理 Excel 文件并生成报告"
  * **避免**："我可以帮你处理 Excel 文件"
  * **避免**："你可以用这个来处理 Excel 文件"
</Warning>

**具体明确并包含关键词**。description 应同时说明 Skill 的作用以及触发/使用它的具体场景。

每个 Skill 只有一个 description 字段。description 对 Skill 选择至关重要：agent 会用它从可能超过 100 个的可用 Skill 中选择合适的 Skill。description 必须提供足够细节，让 agent 知道何时选择该 Skill，而 SKILL.md 的其余部分提供实现细节。

**有效示例**：

**PDF 处理 Skill：**

```yaml  theme={null}
description: 从 PDF 文件中提取文本和表格、填写表单、合并文档。当处理 PDF 文件、表单或文档提取任务时必须使用。
```

**Excel 分析 Skill：**

```yaml  theme={null}
description: 分析 Excel 电子表格、创建数据透视表、生成图表。当分析 Excel 文件、电子表格、表格数据或 .xlsx 文件时必须使用。
```

**Git 提交助手 Skill：**

```yaml  theme={null}
description: 通过分析 git diff 生成描述性的提交信息。当用户请求帮助撰写提交信息或查看已暂存变更时必须使用。
```

避免如下模糊描述：

```yaml  theme={null}
description: 帮助处理文档
```

```yaml  theme={null}
description: 处理数据
```

```yaml  theme={null}
description: 处理文件相关事务
```

### 渐进式披露模式

SKILL.md 作为概览，根据需要引导 agent 查看详细材料，就像入职指南中的目录。关于渐进式披露的工作原理，请参阅概述中的 [Skill 如何工作](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#how-skills-work)。

**实用指导**：

* 为获得最佳性能，SKILL.md 正文控制在 500 行以内
* 接近此限制时，将内容拆分到单独文件中
* 使用以下模式有效组织指令、代码和资源

#### 可视化概览：从简单到复杂

基础 Skill 从只包含元数据和指令的 SKILL.md 文件开始：

<img src="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=87782ff239b297d9a9e8e1b72ed72db9" alt="展示 YAML frontmatter 和 markdown 正文的简单 SKILL.md 文件" data-og-width="2048" width="2048" data-og-height="1153" height="1153" data-path="images/agent-skills-simple-file.png" data-optimize="true" data-opv="3" srcset="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=280&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=c61cc33b6f5855809907f7fda94cd80e 280w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=560&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=90d2c0c1c76b36e8d485f49e0810dbfd 560w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=840&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=ad17d231ac7b0bea7e5b4d58fb4aeabb 840w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=1100&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=f5d0a7a3c668435bb0aee9a3a8f8c329 1100w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=1650&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=0e927c1af9de5799cfe557d12249f6e6 1650w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-simple-file.png?w=2500&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=46bbb1a51dd4c8202a470ac8c80a893d 2500w" />

随着 Skill 增长，你可以打包仅在需要时加载的附加内容：

<img src="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=a5e0aa41e3d53985a7e3e43668a33ea3" alt="将 reference.md 和 forms.md 等附加参考文件一起打包" data-og-width="2048" width="2048" data-og-height="1327" height="1327" data-path="images/agent-skills-bundling-content.png" data-optimize="true" data-opv="3" srcset="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=280&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=f8a0e73783e99b4a643d79eac86b70a2 280w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=560&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=dc510a2a9d3f14359416b706f067904a 560w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=840&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=82cd6286c966303f7dd914c28170e385 840w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=1100&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=56f3be36c77e4fe4b523df209a6824c6 1100w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=1650&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=d22b5161b2075656417d56f41a74f3dd 1650w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-bundling-content.png?w=2500&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=3dd4bdd6850ffcc96c6c45fcb0acd6eb 2500w" />

完整的 Skill 目录结构可能如下所示：

```
pdf/
├── SKILL.md              # 主指令（触发时加载）
├── FORMS.md              # 表单填写指南（按需加载）
├── reference.md          # API 参考（按需加载）
├── examples.md           # 使用示例（按需加载）
└── scripts/
    ├── analyze_form.py   # 实用脚本（执行，不加载）
    ├── fill_form.py      # 表单填写脚本
    └── validate.py       # 验证脚本
```

#### 模式 1：带参考文件的高级指南

````markdown  theme={null}
---
name: PDF Processing
description: 从 PDF 文件中提取文本和表格、填写表单、合并文档。当处理 PDF 文件、表单或文档提取任务时必须使用。
---

# PDF Processing

## 快速开始

使用 pdfplumber 提取文本：
```python
import pdfplumber
with pdfplumber.open("file.pdf") as pdf:
    text = pdf.pages[0].extract_text()
```

## 高级功能

**表单填写**：完整指南请参阅 [FORMS.md](FORMS.md)
**API 参考**：所有方法请参阅 [REFERENCE.md](REFERENCE.md)
**示例**：常见模式请参阅 [EXAMPLES.md](EXAMPLES.md)
`````

agent 只在需要时加载 FORMS.md、REFERENCE.md 或 EXAMPLES.md。

#### 模式 2：按领域组织

对于包含多个领域的 Skill，按领域组织内容，避免加载无关上下文。当用户询问销售指标时，agent 只需要阅读与销售相关的 schema，而不需要财务或营销数据。这能保持较低的 token 使用量，并让上下文保持聚焦。

```
bigquery-skill/
├── SKILL.md（概览和导航）
└── reference/
    ├── finance.md（收入、账单指标）
    ├── sales.md（商机、Pipeline）
    ├── product.md（API 使用、功能）
    └── marketing.md（营销活动、归因）
```

````markdown SKILL.md theme={null}
# BigQuery 数据分析

## 可用数据集

**财务**：收入、ARR、账单 → 请参阅 [reference/finance.md](reference/finance.md)
**销售**：商机、Pipeline、客户 → 请参阅 [reference/sales.md](reference/sales.md)
**产品**：API 使用、功能、采用率 → 请参阅 [reference/product.md](reference/product.md)
**营销**：营销活动、归因、邮件 → 请参阅 [reference/marketing.md](reference/marketing.md)

## 快速搜索

使用 grep 查找特定指标：

```bash
grep -i "revenue" reference/finance.md
grep -i "pipeline" reference/sales.md
grep -i "api usage" reference/product.md
```
`````

#### 模式 3：条件化细节

展示基础内容，链接到高级内容：

```markdown  theme={null}
# DOCX 处理

## 创建文档

新文档使用 docx-js。请参阅 [DOCX-JS.md](DOCX-JS.md)。

## 编辑文档

简单编辑可直接修改 XML。

**修订追踪**：请参阅 [REDLINING.md](REDLINING.md)
**OOXML 详情**：请参阅 [OOXML.md](OOXML.md)
```

agent 只在用户需要这些功能时才会读取 REDLINING.md 或 OOXML.md。

### 避免深层嵌套引用

当文件从其他被引用的文件中引用时，agent 可能会部分读取文件。遇到嵌套引用时，agent 可能会使用 `head -100` 等命令预览内容，而不是读取整个文件，从而导致信息不完整。

**让引用只从 SKILL.md 向下深入一层**。所有参考文件都应直接从 SKILL.md 链接，以确保 agent 在需要时读取完整文件。

**坏示例：嵌套太深**：

```markdown  theme={null}
# SKILL.md
请参阅 [advanced.md](advanced.md)…

# advanced.md
请参阅 [details.md](details.md)…

# details.md
实际信息在这里…
```

**好示例：只深一层**：

```markdown  theme={null}
# SKILL.md

**基础用法**：[SKILL.md 中的说明]
**高级功能**：请参阅 [advanced.md](advanced.md)
**API 参考**：请参阅 [reference.md](reference.md)
**示例**：请参阅 [examples.md](examples.md)
```

### 为较长的参考文件添加目录

对于超过 100 行的参考文件，在顶部添加目录。这能确保 agent 即使使用部分读取预览时，也能看到可用信息的完整范围。

**示例**：

```markdown  theme={null}
# API 参考

## 目录
- 认证与设置
- 核心方法（创建、读取、更新、删除）
- 高级功能（批量操作、Webhook）
- 错误处理模式
- 代码示例

## 认证与设置
...

## 核心方法
...
```

然后 agent 可以根据需要读取完整文件或跳转到特定章节。

关于这种基于文件系统的架构如何实现渐进式披露的详细信息，请参阅下方高级部分中的[运行时环境](#runtime-environment)章节。

## 工作流与反馈循环

### 为复杂任务使用工作流

将复杂操作拆分为清晰、连续的步骤。对于特别复杂的工作流，提供一个检查清单，让 agent 可以复制到回复中并在推进过程中逐项勾选。

**示例 1：研究综合工作流**（适用于无代码的 Skill）：

````markdown  theme={null}
## 研究综合工作流

复制以下检查清单并跟踪进度：

```
研究进度：
- [ ] 步骤 1：阅读所有源文档
- [ ] 步骤 2：识别关键主题
- [ ] 步骤 3：交叉验证主张
- [ ] 步骤 4：创建结构化摘要
- [ ] 步骤 5：验证引用
```

**步骤 1：阅读所有源文档**

审阅 `sources/` 目录中的每个文档。记录主要论点和支持证据。

**步骤 2：识别关键主题**

寻找跨文档的模式。哪些主题反复出现？来源在哪些地方一致或不一致？

**步骤 3：交叉验证主张**

对于每个主要主张，验证它是否出现在源材料中。记录每个观点的支持来源。

**步骤 4：创建结构化摘要**

按主题组织发现。包括：
- 主要主张
- 来自来源的支持证据
- 冲突观点（如有）

**步骤 5：验证引用**

检查每个主张是否引用了正确的源文档。如果引用不完整，返回步骤 3。
`````

此示例展示了工作流如何应用于不需要代码的分析任务。检查清单模式适用于任何复杂的多步骤流程。

**示例 2：PDF 表单填写工作流**（适用于有代码的 Skill）：

````markdown  theme={null}
## PDF 表单填写工作流

复制以下检查清单并在完成时勾选：

```
任务进度：
- [ ] 步骤 1：分析表单（运行 analyze_form.py）
- [ ] 步骤 2：创建字段映射（编辑 fields.json）
- [ ] 步骤 3：验证映射（运行 validate_fields.py）
- [ ] 步骤 4：填写表单（运行 fill_form.py）
- [ ] 步骤 5：验证输出（运行 verify_output.py）
```

**步骤 1：分析表单**

运行：`python scripts/analyze_form.py input.pdf`

这会提取表单字段及其位置，并保存到 `fields.json`。

**步骤 2：创建字段映射**

编辑 `fields.json`，为每个字段添加值。

**步骤 3：验证映射**

运行：`python scripts/validate_fields.py fields.json`

在继续之前修复所有验证错误。

**步骤 4：填写表单**

运行：`python scripts/fill_form.py input.pdf fields.json output.pdf`

**步骤 5：验证输出**

运行：`python scripts/verify_output.py output.pdf`

如果验证失败，返回步骤 2。
`````

清晰的步骤可防止 agent 跳过关键验证。检查清单有助于你和 agent 跟踪多步骤工作流的进度。

### 实现反馈循环

**常见模式**：运行验证器 → 修复错误 → 重复

这种模式能显著提升输出质量。

**示例 1：遵循风格指南**（适用于无代码的 Skill）：

```markdown  theme={null}
## 内容审核流程

1. 按照 STYLE_GUIDE.md 中的指南起草内容
2. 对照检查清单进行审查：
   - 检查术语一致性
   - 验证示例是否符合标准格式
   - 确认所有必需章节均已包含
3. 如果发现问题：
   - 记录每个问题及其具体章节引用
   - 修改内容
   - 再次审查检查清单
4. 只有在满足所有要求后才能继续
5. 定稿并保存文档
```

这展示了使用参考文档而非脚本实现验证循环的模式。这里的“验证器”是 STYLE_GUIDE.md，agent 通过阅读和比较来执行检查。

**示例 2：文档编辑流程**（适用于有代码的 Skill）：

```markdown  theme={null}
## 文档编辑流程

1. 对 `word/document.xml` 进行编辑
2. **立即验证**：`python ooxml/scripts/validate.py unpacked_dir/`
3. 如果验证失败：
   - 仔细阅读错误信息
   - 修复 XML 中的问题
   - 再次运行验证
4. **只有在验证通过后才能继续**
5. 重新打包：`python ooxml/scripts/pack.py unpacked_dir/ output.docx`
6. 测试输出文档
```

验证循环能尽早发现错误。

## 内容准则

### 避免时间敏感信息

不要包含会过时的信息：

**坏示例：时间敏感**（将来会出错）：

```markdown  theme={null}
如果你在 2025 年 8 月之前执行此操作，请使用旧 API。
2025 年 8 月之后，请使用新 API。
```

**好示例**（使用“旧模式”章节）：

```markdown  theme={null}
## 当前方法

使用 v2 API 端点：`api.example.com/v2/messages`

## 旧模式

<details>
<summary>旧版 v1 API（已于 2025-08 弃用）</summary>

v1 API 使用：`api.example.com/v1/messages`

此端点已不再支持。
</details>
```

“旧模式”章节提供历史背景，而不会让主要内容变得杂乱。

### 使用一致的术语

选择一个术语并在整个 Skill 中一致使用：

**好 — 一致**：

* 始终使用 "API endpoint"
* 始终使用 "field"
* 始终使用 "extract"

**坏 — 不一致**：

* 混用 "API endpoint"、"URL"、"API route"、"path"
* 混用 "field"、"box"、"element"、"control"
* 混用 "extract"、"pull"、"get"、"retrieve"

一致性有助于 agent 理解并遵循指令。

## 常见模式

### 模板模式

为输出格式提供模板。根据需求调整严格程度。

**对于严格要求**（如 API 响应或数据格式）：

````markdown  theme={null}
## 报告结构

始终使用以下精确模板结构：

```markdown
# [分析标题]

## 执行摘要
[一段关键发现概述]

## 关键发现
- 发现 1 及支持数据
- 发现 2 及支持数据
- 发现 3 及支持数据

## 建议
1. 具体可执行的建议
2. 具体可执行的建议
```
`````

**对于灵活指导**（当适应性更有用时）：

````markdown  theme={null}
## 报告结构

以下是一个合理的默认格式，但请根据分析情况自行判断：

```markdown
# [分析标题]

## 执行摘要
[概述]

## 关键发现
[根据发现的内容调整章节]

## 建议
[针对具体场景定制]
```

根据具体分析类型调整章节。
`````

### 示例模式

对于输出质量依赖示例的 Skill，像常规提示一样提供输入/输出对：

````markdown  theme={null}
## 提交信息格式

按照以下示例生成提交信息：

**示例 1：**
输入：Added user authentication with JWT tokens
输出：
```
feat(auth): implement JWT-based authentication

Add login endpoint and token validation middleware
```

**示例 2：**
输入：Fixed bug where dates displayed incorrectly in reports
输出：
```
fix(reports): correct date formatting in timezone conversion

Use UTC timestamps consistently across report generation
```

**示例 3：**
输入：Updated dependencies and refactored error handling
输出：
```
chore: update dependencies and refactor error handling

- Upgrade lodash to 4.17.21
- Standardize error response format across endpoints
```

遵循以下风格：type(scope): 简短描述，然后是详细说明。
`````

示例比单独描述更能帮助 agent 理解期望的风格和详细程度。

### 条件化工作流模式

引导 agent 通过决策点：

```markdown  theme={null}
## 文档修改工作流

1. 确定修改类型：

   **创建新内容？** → 遵循下方的“创建工作流”
   **编辑现有内容？** → 遵循下方的“编辑工作流”

2. 创建工作流：
   - 使用 docx-js 库
   - 从零开始构建文档
   - 导出为 .docx 格式

3. 编辑工作流：
   - 解包现有文档
   - 直接修改 XML
   - 每次修改后验证
   - 完成后重新打包
```

<Tip>
  如果工作流变得庞大或复杂、步骤繁多，请考虑将它们拆分到单独的文件中，并告诉 agent 根据当前任务读取相应的文件。
</Tip>

## 评估与迭代

### 先构建评估

**在编写大量文档之前先创建评估**。这能确保你的 Skill 解决真实问题，而不是记录想象出来的问题。

**评估驱动开发**：

1. **识别差距**：在没有 Skill 的情况下，让 agent 执行代表性任务。记录具体的失败或缺失的上下文
2. **创建评估**：构建三个测试这些差距的场景
3. **建立基线**：测量 agent 在没有 Skill 时的表现
4. **编写最少指令**：只创建足够解决差距并通过评估的内容
5. **迭代**：执行评估、与基线比较并改进

这种方法确保你解决的是实际问题，而不是预测可能永远不会出现的需求。

**评估结构**：

```json  theme={null}
{
  "skills": ["pdf-processing"],
  "query": "提取此 PDF 文件中的所有文本并保存到 output.txt",
  "files": ["test-files/document.pdf"],
  "expected_behavior": [
    "使用合适的 PDF 处理库或命令行工具成功读取 PDF 文件",
    "提取文档所有页面的文本内容，不遗漏任何页面",
    "将提取的文本以清晰可读的格式保存到名为 output.txt 的文件"
  ]
}
```

<Note>
  此示例展示了一个带有简单测试评分标准的数据驱动评估。我们目前没有提供内置方式来运行这些评估。用户可以创建自己的评估系统。评估是衡量 Skill 效果的真实来源。
</Note>

### 与 agent 一起迭代开发 Skill

最有效的 Skill 开发流程需要 agent 本身参与。让一个实例（“Agent A”）创建将被其他实例（“Agent B”）使用的 Skill。Agent A 帮助你设计和优化指令，而 Agent B 在真实任务中测试它们。这之所以有效，是因为底层模型既理解如何编写有效的 agent 指令，也理解 agent 需要哪些信息。

**创建新 Skill：**

1. **在没有 Skill 的情况下完成任务**：使用普通提示与 Agent A 一起解决问题。在这个过程中，你会自然地提供上下文、解释偏好并分享程序性知识。注意你重复提供的信息。

2. **识别可复用模式**：完成任务后，识别你提供的哪些上下文对未来类似任务有用。

   **示例**：如果你完成了 BigQuery 分析，你可能提供了表名、字段定义、过滤规则（如“始终排除测试账号”）以及常见查询模式。

3. **让 Agent A 创建 Skill**："创建一个 Skill，记录我们刚才使用的 BigQuery 分析模式。包含表 schema、命名约定以及过滤测试账号的规则。"

   <Tip>
     现代 agent 原生理解 Skill 格式和结构。你不需要特殊的系统提示或“编写 Skill”的 Skill 来获得创建 Skill 的帮助。直接让 agent 创建 Skill，它就会生成具有合适 frontmatter 和正文内容的 SKILL.md。
   </Tip>

4. **检查简洁性**：确认 Agent A 没有添加不必要的解释。例如："删除关于胜率含义的解释 —— agent 已经知道那个。"

5. **改进信息架构**：让 Agent A 更有效地组织内容。例如："把表 schema 组织到单独的参考文件中。我们以后可能会添加更多表。"

6. **在类似任务上测试**：在相关用例中，让 Agent B（加载了 Skill 的新实例）使用该 Skill。观察 Agent B 是否能找到正确信息、正确应用规则并成功完成任务。

7. **基于观察迭代**：如果 Agent B 遇到困难或遗漏了什么，带着具体细节返回 Agent A："当 agent 使用这个 Skill 时，它忘记了按 Q4 日期过滤。我们是否应该添加一个关于日期过滤模式的章节？"

**迭代现有 Skill：**

改进 Skill 时同样遵循这种分层模式。你在以下之间交替：

* **与 Agent A 合作**（帮助优化 Skill 的专家）
* **与 Agent B 测试**（使用 Skill 执行真实工作的 agent）
* **观察 Agent B 的行为**，并将洞察带回给 Agent A

1. **在真实工作流中使用 Skill**：给 Agent B（加载了 Skill）真实任务，而不是测试场景

2. **观察 Agent B 的行为**：注意它在哪些地方遇到困难、取得成功或做出意外选择

   **观察示例**："当我让 Agent B 生成区域销售报告时，它编写了查询，但忘记了过滤测试账号，即使 Skill 提到了这条规则。"

3. **返回 Agent A 进行改进**：分享当前的 SKILL.md 并描述你的观察。例如："我注意到当我请求区域报告时，Agent B 忘记了过滤测试账号。Skill 中提到了过滤，但可能不够突出？"

4. **审查 Agent A 的建议**：Agent A 可能会建议重新组织以让规则更突出、使用更强的语言如“必须过滤”而不是“始终过滤”，或重构工作流章节。

5. **应用并测试更改**：用 Agent A 的改进更新 Skill，然后在类似请求上再次用 Agent B 测试

6. **根据使用情况重复**：随着遇到新场景，继续这个观察-优化-测试循环。每次迭代都基于真实的 agent 行为而非假设来改进 Skill。

**收集团队反馈：**

1. 与团队成员分享 Skill 并观察他们的使用情况
2. 询问：Skill 是否在预期时激活？指令是否清晰？缺少什么？
3. 纳入反馈以弥补你自己使用模式中的盲点

**为什么这种方法有效**：Agent A 理解 agent 的需求，你提供领域专业知识，Agent B 通过真实使用揭示差距，而迭代优化则基于观察到的行为而非假设来改进 Skill。

### 观察 agent 如何导航 Skill

在迭代 Skill 时，注意 agent 实际使用它们的方式。关注：

* **意外的探索路径**：agent 是否按你未预料的顺序读取文件？这可能意味着你的结构没有你想象的那么直观
* **遗漏的关联**：agent 是否未能跟随链接到重要文件？你的链接可能需要更明确或更突出
* **过度依赖某些章节**：如果 agent 反复读取同一个文件，请考虑是否应将该内容放到主 SKILL.md 中
* **被忽略的内容**：如果 agent 从未访问打包的文件，它可能是不必要的，或者在主指令中信号不够强

基于这些观察而非假设进行迭代。Skill 元数据中的 `name` 和 `description` 尤为关键。agent 在决定是否针对当前任务触发 Skill 时会使用它们。确保它们清楚描述 Skill 的作用以及应该何时使用。

## 应避免的反模式

### 避免 Windows 风格路径

即使在 Windows 上，也始终在文件路径中使用正斜杠：

* ✓ **好**：`scripts/helper.py`、`reference/guide.md`
* ✗ **避免**：`scripts\helper.py`、`reference\guide.md`

Unix 风格路径在所有平台都有效，而 Windows 风格路径会在 Unix 系统上导致错误。

### 避免提供过多选项

除非必要，不要提供多种方法：

````markdown  theme={null}
**坏示例：选择过多**（令人困惑）：
"你可以使用 pypdf，或者 pdfplumber，或者 PyMuPDF，或者 pdf2image，或者……"

**好示例：提供默认值**（带逃生舱）：
"使用 pdfplumber 提取文本：
```python
import pdfplumber
```

对于需要 OCR 的扫描版 PDF，请改用 pdf2image 加 pytesseract。"
`````

## 高级：包含可执行代码的 Skill

以下部分重点介绍包含可执行脚本的 Skill。如果你的 Skill 只使用 markdown 指令，请跳至[有效 Skill 检查清单](#checklist-for-effective-skills)。

### 解决问题，不要推卸

为 Skill 编写脚本时，应处理错误情况，而不是推卸给 agent。

**好示例：显式处理错误**：

```python  theme={null}
def process_file(path):
    """Process a file, creating it if it doesn't exist."""
    try:
        with open(path) as f:
            return f.read()
    except FileNotFoundError:
        # Create file with default content instead of failing
        print(f"File {path} not found, creating default")
        with open(path, 'w') as f:
            f.write('')
        return ''
    except PermissionError:
        # Provide alternative instead of failing
        print(f"Cannot access {path}, using default")
        return ''
```

**坏示例：推卸给 agent**：

```python  theme={null}
def process_file(path):
    # Just fail and let the agent figure it out
    return open(path).read()
```

配置参数也应说明理由并加文档，以避免“神秘常量”（Ousterhout 定律）。如果你不知道正确的值，agent 又怎么确定？

**好示例：自解释**：

```python  theme={null}
# HTTP requests typically complete within 30 seconds
# Longer timeout accounts for slow connections
REQUEST_TIMEOUT = 30

# Three retries balances reliability vs speed
# Most intermittent failures resolve by the second retry
MAX_RETRIES = 3
```

**坏示例：魔法数字**：

```python  theme={null}
TIMEOUT = 47  # Why 47?
RETRIES = 5   # Why 5?
```

### 提供实用脚本

即使你的 agent 可以编写脚本，预制脚本也有优势：

**实用脚本的优势**：

* 比生成代码更可靠
* 节省 token（无需在上下文中包含代码）
* 节省时间（无需生成代码）
* 确保每次使用的一致性

<img src="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=4bbc45f2c2e0bee9f2f0d5da669bad00" alt="将可执行脚本与指令文件一起打包" data-og-width="2048" width="2048" data-og-height="1154" height="1154" data-path="images/agent-skills-executable-scripts.png" data-optimize="true" data-opv="3" srcset="https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=280&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=9a04e6535a8467bfeea492e517de389f 280w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=560&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=e49333ad90141af17c0d7651cca7216b 560w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=840&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=954265a5df52223d6572b6214168c428 840w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=1100&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=2ff7a2d8f2a83ee8af132b29f10150fd 1100w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=1650&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=48ab96245e04077f4d15e9170e081cfb 1650w, https://mintcdn.com/anthropic-claude-docs/4Bny2bjzuGBK7o00/images/agent-skills-executable-scripts.png?w=2500&fit=max&auto=format&n=4Bny2bjzuGBK7o00&q=85&s=0301a6c8b3ee879497cc5b5483177c90 2500w" />

上图展示了可执行脚本如何与指令文件协同工作。指令文件（forms.md）引用脚本，agent 可以执行脚本而无需将其内容加载到上下文中。

**重要区别**：在指令中明确 agent 应该：

* **执行脚本**（最常见）："运行 `analyze_form.py` 来提取字段"
* **将其作为参考阅读**（针对复杂逻辑）："有关字段提取算法，请参阅 `analyze_form.py`"

对于大多数实用脚本，执行是首选，因为它更可靠、更高效。有关脚本执行方式的详细信息，请参阅下方的[运行时环境](#runtime-environment)章节。

**示例**：

````markdown  theme={null}
## 实用脚本

**analyze_form.py**：从 PDF 中提取所有表单字段

```bash
python scripts/analyze_form.py input.pdf > fields.json
```

输出格式：
```json
{
  "field_name": {"type": "text", "x": 100, "y": 200},
  "signature": {"type": "sig", "x": 150, "y": 500}
}
```

**validate_boxes.py**：检查重叠的边界框

```bash
python scripts/validate_boxes.py fields.json
# Returns: "OK" or lists conflicts
```

**fill_form.py**：将字段值应用到 PDF

```bash
python scripts/fill_form.py input.pdf fields.json output.pdf
```
`````

### 使用视觉分析

当输入可以渲染为图像时，让 agent 分析它们：

````markdown  theme={null}
## 表单布局分析

1. 将 PDF 转换为图像：
   ```bash
   python scripts/pdf_to_images.py form.pdf
   ```

2. 分析每页图像以识别表单字段
3. agent 可以直观地看到字段位置和类型
`````

<Note>
  在此示例中，你需要编写 `pdf_to_images.py` 脚本。
</Note>

agent 的视觉能力有助于理解布局和结构。

### 创建可验证的中间输出

当 agent 执行复杂、开放式的任务时，可能会出错。“计划-验证-执行”模式通过让 agent 首先以结构化格式创建计划，然后在执行前用脚本验证该计划，从而尽早发现错误。

**示例**：想象一下，你要求 agent 根据电子表格更新 PDF 中的 50 个表单字段。如果没有验证，它可能会引用不存在的字段、创建冲突值、遗漏必填字段或错误地应用更新。

**解决方案**：使用上面的工作流模式（PDF 表单填写），但添加一个中间 `changes.json` 文件，在应用更改前进行验证。工作流变为：分析 → **创建计划文件** → **验证计划** → 执行 → 验证。

**此模式有效的原因**：

* **尽早发现错误**：验证在应用更改前发现问题
* **机器可验证**：脚本提供客观的验证
* **可逆的计划**：agent 可以在不触碰原始文件的情况下迭代计划
* **清晰的调试**：错误信息指向具体问题

**适用场景**：批量操作、破坏性更改、复杂验证规则、高风险操作。

**实现提示**：让验证脚本输出详细的特定错误信息，例如“未找到字段 'signature_date'。可用字段：customer_name、order_total、signature_date_signed”，以帮助 agent 修复问题。

### 包依赖

Skill 在代码执行环境中运行，存在平台特定的限制：

* **claude.ai**：可以从 npm 和 PyPI 安装包，也可以从 GitHub 仓库拉取
* **Anthropic API**：没有网络访问，也没有运行时包安装能力

在 SKILL.md 中列出所需包，并验证它们在[代码执行工具文档](https://platform.claude.com/docs/en/agents-and-tools/tool-use/code-execution-tool)中可用。

### 运行时环境

Skill 在具有文件系统访问、bash 命令和代码执行能力的代码执行环境中运行。关于此架构的概念性解释，请参阅概述中的 [Skill 架构](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#the-skills-architecture)。

**这对你的编写有何影响：**

**agent 如何访问 Skill：**

1. **元数据预加载**：启动时，所有 Skill 的 YAML frontmatter 中的 `name` 和 `description` 会被加载到系统提示中
2. **文件按需读取**：agent 使用文件读取工具在需要时从文件系统访问 SKILL.md 和其他文件
3. **脚本高效执行**：实用脚本可以通过 bash 执行，而无需将完整内容加载到上下文中。只有脚本输出会消耗 token
4. **大文件无上下文惩罚**：参考文件、数据或文档在实际读取之前不会消耗上下文 token

* **文件路径很重要**：agent 像操作文件系统一样导航你的 Skill 目录。使用正斜杠（`reference/guide.md`），而不是反斜杠
* **文件名应具有描述性**：使用能表明内容的名称：`form_validation_rules.md`，而不是 `doc2.md`
* **为可发现性组织目录**：按领域或功能组织目录
  * 好：`reference/finance.md`、`reference/sales.md`
  * 坏：`docs/file1.md`、`docs/file2.md`
* **打包全面的资源**：包含完整的 API 文档、大量示例、大型数据集；在访问之前不会产生上下文惩罚
* **优先使用脚本执行确定性操作**：编写 `validate_form.py`，而不是让 agent 生成验证代码
* **明确执行意图**：
  * "运行 `analyze_form.py` 来提取字段"（执行）
  * "有关提取算法，请参阅 `analyze_form.py`"（作为参考阅读）
* **测试文件访问模式**：通过真实请求验证 agent 能否导航你的目录结构

**示例**：

```
bigquery-skill/
├── SKILL.md（概览，指向参考文件）
└── reference/
    ├── finance.md（收入指标）
    ├── sales.md（Pipeline 数据）
    └── product.md（使用分析）
```

当用户询问收入时，agent 读取 SKILL.md，看到对 `reference/finance.md` 的引用，然后调用 bash 只读取该文件。sales.md 和 product.md 文件保留在文件系统中，在需要之前不消耗任何上下文 token。这种基于文件的模型正是实现渐进式披露的关键。agent 可以导航并选择性地加载每个任务所需的确切内容。

有关技术架构的完整细节，请参阅 Skills 概述中的 [Skill 如何工作](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#how-skills-work)。

### MCP 工具引用

如果你的 Skill 使用 MCP（Model Context Protocol）工具，请始终使用完全限定的工具名称，以避免出现“tool not found”错误。

**格式**：`ServerName:tool_name`

**示例**：

```markdown  theme={null}
Use the BigQuery:bigquery_schema tool to retrieve table schemas.
Use the GitHub:create_issue tool to create issues.
```

其中：

* `BigQuery` 和 `GitHub` 是 MCP 服务器名称
* `bigquery_schema` 和 `create_issue` 是这些服务器中的工具名称

如果没有服务器前缀，agent 可能无法找到工具，尤其是在有多个 MCP 服务器可用时。

### 不要假设工具已安装

不要假设包已可用：

````markdown  theme={null}
**坏示例：假设已安装**：
"使用 pdf 库处理文件。"

**好示例：明确说明依赖**：
"安装所需包：`pip install pypdf`

然后使用它：
```python
from pypdf import PdfReader
reader = PdfReader("file.pdf")
```"
`````

## 技术说明

### YAML frontmatter 要求

SKILL.md 的 frontmatter 需要 `name`（最多 64 个字符）和 `description`（最多 1024 个字符）字段。有关完整结构细节，请参阅 [Skills 概述](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#skill-structure)。

### Token 预算

为获得最佳性能，请将 SKILL.md 正文控制在 500 行以内。如果内容超出此限制，请使用前面介绍的渐进式披露模式拆分到单独文件中。有关架构细节，请参阅 [Skills 概述](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#how-skills-work)。

## 有效 Skill 检查清单 {#checklist-for-effective-skills}

在分享 Skill 之前，请确认：

### 核心质量

* [ ] description 具体明确并包含关键词
* [ ] description 同时说明 Skill 的作用和使用时机
* [ ] SKILL.md 正文在 500 行以内
* [ ] 附加细节放在单独文件中（如需要）
* [ ] 没有时间敏感信息（或已放在“旧模式”章节中）
* [ ] 整个 Skill 使用一致的术语
* [ ] 示例具体而非抽象
* [ ] 文件引用只深一层
* [ ] 适当使用渐进式披露
* [ ] 工作流步骤清晰

### 代码与脚本

* [ ] 脚本解决问题，而不是推卸给 agent
* [ ] 错误处理显式且有帮助
* [ ] 没有“神秘常量”（所有值都有理由）
* [ ] 所需包已在指令中列出并验证可用
* [ ] 脚本有清晰的文档
* [ ] 没有 Windows 风格路径（全部使用正斜杠）
* [ ] 关键操作包含验证/确认步骤
* [ ] 质量关键任务包含反馈循环

### 测试

* [ ] 已创建至少三个评估
* [ ] 已在 Haiku、Sonnet 和 Opus 上测试
* [ ] 已在真实使用场景中测试
* [ ] 已纳入团队反馈（如适用）

## 下一步

<CardGroup cols={2}>
  <Card title="开始使用 Agent Skill" icon="rocket" href="https://platform.claude.com/docs/en/agents-and-tools/agent-skills/quickstart">
    创建你的第一个 Skill
  </Card>

  <Card title="在 Claude Code 中使用 Skill" icon="terminal" href="https://code.claude.com/docs/en/skills">
    在 Claude Code 中创建和管理 Skill
  </Card>

  <Card title="通过 API 使用 Skill" icon="code" href="https://platform.claude.com/docs/en/build-with-claude/skills-guide">
    以编程方式上传和使用 Skill
  </Card>
</CardGroup>
