# ECA — Enterprise Coding Agents（ZCode 插件）

7 个企业级编程智能体 + 编排协议技能 + `/eca` 命令入口。设计文档：`docs/superpowers/specs/2026-09-06-eca-plugin-design.md`；调研依据：`docs/research/2026-09-06-enterprise-code-standards-research.md`。

## 安装（本地 marketplace）

客户端 → Settings → Plugin Management → Discover → `+` → 本地目录 → 选择本仓库 `plugins/` → 安装并启用 `eca`。（`plugins/marketplace.json` 为 marketplace 清单，`source: "./eca"` 指向插件目录。）

注意：安装缓存是拷贝（`~/.zcode/cli/plugins/cache/...`），改源码后需在客户端重装/刷新插件才生效。

## 智能体一览

| 名称（注册名） | 职责 | 工具 | 权限 |
|---|---|---|---|
| eca:code-architect | 影响面分析 + 方案设计（五原则自查）；参考项目拆解（五件套） | Read/Glob/Grep/Bash/WebSearch/WebFetch | 只读 |
| eca:code-implementer | TDD 实现 + 机械验证闭环 | Read/Write/Edit/Bash/Glob/Grep/WebFetch | 可写 |
| eca:code-reviewer | 质量评审（可维护性/耦合/一致性/DoD） | 只读四工具（Read/Glob/Grep/Bash） | 只读 |
| eca:security-reviewer | OWASP ASVS 分级安全评审 | 只读四工具（Read/Glob/Grep/Bash） | 只读 |
| eca:test-engineer | 测试矩阵设计 + 补全 + 缺口报告 | Read/Write/Edit/Bash/Glob/Grep | 可写 |
| eca:debugger | 系统化调试（复现→根因→最小修复→回归） | Read/Write/Edit/Bash/Glob/Grep/WebSearch/WebFetch | 可写 |
| eca:product-analyst | 需求挖掘与领域澄清：产出需求澄清包（领域词汇表/显式假设/业务规则/边界询问/调研档案指针）；L2 必经，L1 条件触发 | Read/Glob/Grep/Bash/WebSearch/WebFetch | 只读+联网 |

编排方式见技能 `eca:orchestration-protocol`（任务分级 L0/L1/L2、交付验收三级、门禁规则、dispatch 模板、类型化 DoD 清单库、知识层（需求澄清包/项目经验库/调研档案/参考拆解库））。入口命令：`/eca`、`/eca review`、`/eca security`。

## 模型分级路由

设计要求两级模型：强能力模型（如 GLM-5.3 级）承载 7 个智能体的推理密集工作；轻量/多模态模型（如 GLM 5.3 Flash 级）预留给未来轻任务智能体（格式化/文档同步类）与图像验收场景（模型名 GLM-5.3/GLM 5.3 Flash 均为示例名，随版本演进以当时有效模型为准）。

**机制结论（2026-09-08 闭合，依据 `agent-lab/SPIKE-REPORT.md`）**：ZCode 支持 per-agent `model` 字段路由；**无效模型名直接派发失败且无回退**——配置时必须用有效模型名。当前七智能体**省略 `model` 字段**（= 继承主会话强模型，符合默认路由意图）；待确认有效 Flash 级模型名后，为轻量智能体显式写入。模型名易变，配置须集中单点并记录升级路径（全局规则）。

## 致谢与许可

- 检查表与流程设计参考：[VoltAgent/awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents)（MIT，as-is 提供）——仅采其结构思路，内容按本项目调研逐条重写。
- 标准依据：ISO/IEC 25010:2023、OWASP ASVS；流程参考 github/spec-kit、BMAD-METHOD、Anthropic Claude Code 最佳实践（见调研文档来源列表）。

## 相关目录

- `agent-lab/`：spike 机制验证（spike-market/、SPIKE-REPORT.md）与 demo-project 验收靶场。

## 知识根配置（可选）

eca 的跨项目知识（调研档案、参考拆解库 `references/`）存放在一个可配置的知识根目录，按以下三级解析：

1. 环境变量 `ECA_KNOWLEDGE_ROOT`；
2. `~/.config/eca/knowledge-root` 文件（内容为一行路径）；
3. 都未配置时，首次沉淀前询问一次，确认后写入该文件持久化，此后不再询问。

若拒绝确认或路径不可写：仅做项目级沉淀（项目内 `knowledge/lessons.md` 与 `docs/research/`），不写配置文件，本会话内此后不再询问（拒绝状态不跨会话持久化）；随时完成上述任一配置即可重启该流程。
