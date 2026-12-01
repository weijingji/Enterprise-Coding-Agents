# ECA — Enterprise Coding Agents（ZCode 插件）

7 个企业级编程智能体 + 编排协议技能 + `/eca` 命令入口。设计文档：`docs/superpowers/specs/2026-09-06-eca-plugin-design.md`；调研依据：`docs/research/2026-09-06-enterprise-code-standards-research.md`。

## 安装（本地 marketplace）

客户端 → Settings → Plugin Management → Discover → `+` → 本地目录 → 选择本仓库 `plugins/` → 安装并启用 `eca`。（`plugins/marketplace.json` 为 marketplace 清单，`source: "./eca"` 指向插件目录。）

注意：安装缓存是拷贝（`~/.zcode/cli/plugins/cache/...`），改源码后需在客户端重装/刷新插件才生效。

## 发布资产校验

`scripts/validate.sh` 为发布资产校验脚本，改动后运行；校验四项：frontmatter 可解析、版本三处一致、全树零具体模型名、全树零本机路径，全部通过以 0 退出。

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

编排方式见技能 `eca:orchestration-protocol`（任务分级 L0/L1/L2、交付验收三级、门禁规则、dispatch 模板、类型化 DoD 清单库、知识层（需求澄清包/项目经验库/调研档案/参考拆解库）、协调者守则（分级使用决策/dispatch 瘦身/模型分级路由/成本台账/需求澄清双模式））。入口命令：`/eca`、`/eca review`、`/eca security`。

## 模型分级路由（可选）

协调者守则（协议 §10.3）按"角色×档位"路由模型。机制上宿主支持 per-agent `model` 字段路由，**无效模型名直接派发失败且无回退**；插件发布版**不写死任何模型名**，全部智能体默认省略 `model` 字段（= 继承主会话模型）。推荐档位如下：

| 档位 | 角色 | 用途 |
|---|---|---|
| 顶级档（最强推理） | code-architect | 方案设计/参考拆解深推理 |
| 强档（判断与执行） | 主会话、code-implementer、code-reviewer、security-reviewer、debugger | 常规判断与执行 |
| 廉价档（高量机械） | test-engineer 机械补测；未来轻量智能体（格式化/文档同步类） | 高量机械任务 |

**首次配置助手三步**：

1. 列出宿主可用模型；
2. 按档位语义映射：轻量/极速类命名 → 廉价档，旗舰类命名 → 强档，更强推理类命名 → 顶级档；
3. 确认后在自己副本的对应 agent frontmatter 写 `model` 字段。

提醒：**模型名因账户/宿主而异，请勿直接照抄他人配置**；机制验证依据 `agent-lab/SPIKE-REPORT.md`。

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
