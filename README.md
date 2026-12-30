<p align="center">
  <img src="assets/logo.svg" width="112" height="112" alt="god-mode logo" />
</p>

<h1 align="center">god-mode</h1>

<p align="center">
  多 Agent 兼容的 <strong>God Mode（6 开关模式）</strong> 插件与提示词套件<br/>
  单一数据源（<code>skills/</code>）· 零运行时依赖 · 仅手动触发 · 覆盖插件型与非插件型 Agent
</p>

---

## 7 个技能一览（敲 `/gm` 或 `$gm` 即可联想全部开关）

子开关统一带 `gm-` 前缀：既避免与全局 `done`、`simple`、`proof` 等短名冲突，也让不熟悉指令的人只要输入 `/gm`（Codex 输入 `$gm`）就能在补全菜单里一眼看到所有开关和用法。

所有模式均支持**单用**或**叠加使用**（例如 `/gm-blunt /gm-done`），并始终遵守三条底线：**能短则短**、**缺关键信息先反问**、**没查过的绝不装查过**。

| 技能名 | 模式 | 效果 |
| :--- | :--- | :--- |
| `god-mode` | 会话总控 | 在当前对话中激活全部 6 个开关（不附带问题时回复 `God mode on` 并列出开关） |
| `gm-god` | 专家自纠 | 先写答案，再像该领域最严苛的专家拆解挑刺，修补最大漏洞，只输出最终版和修复点 |
| `gm-blunt` | 直球毒舌 | 去掉客套、夸奖和“视情况而定”，首行给结论；想法不好直接说并给替代方案 |
| `gm-proof` | 事实溯源 | 每条论断标明 `[checked]` / `[likely]` / `[guess]`，标 `[checked]` 必须给真实核验过的链接或出处 |
| `gm-rival` | 对手视角 | 扮演最聪明的竞争对手，展示如何在 90 天内击败你的方案，再给出反制策略 |
| `gm-simple` | 大白话 | 像给聪明的 12 岁孩子解释：1 个日常例子、零术语、120 词 / 180 字以内 |
| `gm-done` | 直接出成品 | 别给建议，直接产出可直接使用的邮件、表格、方案或代码，不留填空 |

---

## 手动触发与上下文控制（各平台真实行为）

本项目不提供常驻规则（`rules/AGENTS.md`），所有技能均在 `SKILL.md` 中声明：

```yaml
disable-model-invocation: true
```

同时在每个技能目录下附带 Codex 专用侧车配置 `agents/openai.yaml`（`policy.allow_implicit_invocation: false` + UI 展示信息）。

各平台的实际生效方式如下：

| Agent | 手动拦截级别 | 调用语法 | 备注 |
| :--- | :--- | :--- | :--- |
| **Claude Code** | 原生硬拦截（平时 0 上下文占用） | 脚本装法：`/gm-blunt`<br/>插件装法：`/god-mode:gm-blunt` | 原生支持 `disable-model-invocation: true` |
| **Cursor** | 原生硬拦截（平时 0 上下文占用） | `/gm-blunt` | 原生支持 `disable-model-invocation: true` |
| **OpenAI Codex** | 原生硬拦截（平时 0 上下文占用） | `$gm-blunt` / `$god-mode` | 通过 `agents/openai.yaml` 的 `allow_implicit_invocation: false` 生效 |
| **VS Code Copilot** | 原生硬拦截（平时 0 上下文占用） | `/gm-blunt` | 复制 `skills/*` 到 `.github/skills/` 或 `.agents/skills/` |
| **Antigravity** | 原生硬拦截（平时 0 上下文占用） | `/gm-blunt` | 已实测原生支持 `disable-model-invocation: true`，平时不注入 `<skills>` 上下文 |

---

## 快速安装（支持插件 / Skill 的 Agent）

### 方式 1：一键交互式安装脚本（免克隆，推荐）

自动扫描本机已安装的 **Antigravity / Codex / Claude Code / Cursor**，按需勾选安装：

**Windows PowerShell：**
```powershell
irm https://raw.githubusercontent.com/20181112523/god-mode/main/install.ps1 | iex
```

**macOS / Linux：**
```bash
curl -fsSL https://raw.githubusercontent.com/20181112523/god-mode/main/install.sh | bash
```

> 本地克隆后也可直接运行 `.\install.ps1` 或 `./install.sh`；支持环境变量跳过交互（如 `$env:GOD_MODE_TARGETS="1,2,3,4"` / `GOD_MODE_TARGETS="1,2,3,4"`）。

### 方式 2：各 Agent 原生插件 / 手动复制

| Agent | 清单 / 路径 | 说明 |
| :--- | :--- | :--- |
| **Antigravity** | `plugin.json` | 完整复制到 `~/.gemini/config/plugins/god-mode` |
| **Claude Code** | `.claude-plugin/plugin.json` + `marketplace.json` | 可通过本地插件加载（命令带 `/god-mode:` 前缀），或直接复制 `skills/*` 到 `~/.claude/skills/`（无插件前缀） |
| **OpenAI Codex** | `.codex-plugin/plugin.json` + `.agents/plugins/marketplace.json` | 复制 `skills/*` 到 `~/.agents/skills/`，或按本地插件加载 |
| **Cursor** | `skills/*/SKILL.md` | 复制 `skills/*` 到 `~/.cursor/skills/` 或项目 `.cursor/skills/` |

---

## 不支持插件的 Agent / Web 聊天工具怎么用？

对于 **Web 版 Gemini / ChatGPT / Claude**、**Windsurf / Cline / Roo Code / Aider / OpenCode** 或任意只支持提示词的聊天工具，在 `prompts/` 目录提供了三种零配置用法：

1. **单次对话一键粘贴（最简单）**：
   - 英文原版：复制 [prompts/god-mode.en.txt](./prompts/god-mode.en.txt) 粘贴到新对话第一条消息。
   - 中文版：复制 [prompts/god-mode.zh.txt](./prompts/god-mode.zh.txt) 粘贴到新对话第一条消息。
   - AI 回复 `God mode on` 后，即可直接敲 `/blunt ...`、`/god /done ...`。

2. **配置为系统提示词 / 自定义指令（一次配置，长期手动触发）**：
   - 复制 [prompts/system-prompt.md](./prompts/system-prompt.md) 中的提示词块，粘贴到 **Gemini Gem**、**ChatGPT Custom Instructions / Custom GPT**、**Claude Projects**、或 **Cline / Roo Code / Windsurf** 的自定义模式中。
   - 内置“未显式输入 `/指令` 绝不触发”的约束，不干扰日常对话。

3. **按需 `@file` 引用**：
   - 在支持文件引用的编辑器 Agent 中，直接输入：`@skills/gm-blunt/SKILL.md 帮我评审这个架构设计`。

---

## 目录结构

```text
god-mode/
├── plugin.json                     # Antigravity 原生插件清单
├── .claude-plugin/
│   ├── plugin.json                 # Claude Code 插件清单
│   └── marketplace.json            # Claude Code Marketplace 清单
├── .codex-plugin/
│   └── plugin.json                 # Codex 插件清单
├── .agents/plugins/
│   └── marketplace.json            # Codex / 通用 .agents Marketplace 清单
├── assets/logo.svg                 # 插件图标
├── skills/                         # 单一数据源：7 个 manual-only 技能（含 Codex agents/openai.yaml）
│   ├── god-mode/
│   ├── gm-god/
│   ├── gm-blunt/
│   ├── gm-proof/
│   ├── gm-rival/
│   ├── gm-simple/
│   └── gm-done/
├── prompts/                        # 不支持插件的 Agent 专用提示词
│   ├── god-mode.en.txt
│   ├── god-mode.zh.txt
│   └── system-prompt.md
├── install.ps1                     # Windows 多 Agent 交互式安装脚本
├── install.sh                      # macOS / Linux 多 Agent 交互式安装脚本
└── README.md
```

---

## 致谢

原提示词创意来自 `@rosenacry`（independent prompt, not affiliated with Google）。
