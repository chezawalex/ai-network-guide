# AI 编程与大模型国内网络配置指南（2026–2027）

> 面向国内开发者的 **Claude / Claude Code / Cursor / ChatGPT / Gemini** 网络防封、TUN 分流规则集与节点解锁检测工具箱。

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Rules: Mihomo/Clash](https://img.shields.io/badge/Rules-Mihomo%20%2F%20Clash-10B981.svg)](rules/ai-services.yaml)
[![Script: Unlock Check](https://img.shields.io/badge/Script-AI%20Unlock%20Check-38BDF8.svg)](scripts/check-ai-unlock.sh)
[![Docs: ainetguide.org](https://img.shields.io/badge/Docs-ainetguide.org-6366F1.svg)](https://ainetguide.org/)

国内高频使用 AI 工具（尤其是 **Claude Pro/Max、Claude Code、Cursor、ChatGPT Plus、Gemini**）时，90% 的坑都出在网络层：**廉价共享机房 IP 导致 Claude 封号 / ChatGPT 降智**、**终端/IDE 不走系统代理导致 `ETIMEDOUT` / `403`**、**误连香港节点导致 Gemini / Claude 地区不可用**。

本仓库提供：
1. **可直接订阅/引用的 Clash / Mihomo AI 专属分流规则集**：[`rules/ai-services.yaml`](rules/ai-services.yaml)
2. **一键检测当前节点 AI 解锁状态的终端脚本**：[`scripts/check-ai-unlock.sh`](scripts/check-ai-unlock.sh)
3. **实测长期稳定的 AI 专线选型与防封配置清单**（下方速查）

---

## 一、实测稳定 AI 网络方案速查（省心直达）

如果你不想自己买 VPS 折腾中转、也不想踩万人共享廉价节点的封号/降智坑，可以直接选用对 AI 出口做常态化纯净度维护的专线服务：

| 适用场景 | 推荐要求 | 实测可用参考方案 |
| :--- | :--- | :--- |
| **Claude 网页版 / Claude Code** | 固定美西或日本出口、关闭自动测速切节点、低滥用原生 IP | **[白菜云（原生 AI 专线）](https://xx.52bcy.site/#/register)** · 美/日/新原生解锁 |
| **Cursor / Antigravity / IDE** | 客户端支持一键 **TUN 虚拟网卡** + 国内直连智能分流 | **[白菜云专属客户端](https://xx.52bcy.site/#/register)**（内置 Win/macOS/Android 一键 TUN） |
| **ChatGPT Plus（防降智）** | 干净低风控 IP，晚高峰 20:00–23:00 长对话不断流 | 支持 **TUIC / Reality / Hysteria2**，三网优化 |
| **低成本试水 / 备用线路** | 先月付实测晚高峰延迟与 AI 解锁，稳定再续 | 新用户下单填优惠码 **`bcy80`** 享首单 **8 折（月付 12 元起）**，也支持不限时流量包 |

> 注册与客户端下载入口：**[https://xx.52bcy.site/#/register](https://xx.52bcy.site/#/register)**（结账填优惠码 **`bcy80`** 立享首单 8 折）。建议先买一个月在自己本地宽带下跑一遍本仓库的检测脚本，确认晚高峰流畅再长期使用。

---

## 二、一键检测当前节点是否解锁 AI 服务

使用本仓库自带的 [`scripts/check-ai-unlock.sh`](scripts/check-ai-unlock.sh)，可快速查看当前出口 IP、归属地，以及 Claude / ChatGPT / Gemini / Cursor API 的连通与风控状态：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/chezawalex/ai-network-guide/main/scripts/check-ai-unlock.sh)
```

如果终端里没有开启 TUN 模式，也可以显式指定本地代理端口测试（以 `7890` 为例）：

```bash
ALL_PROXY=http://127.0.0.1:7890 bash <(curl -fsSL https://raw.githubusercontent.com/chezawalex/ai-network-guide/main/scripts/check-ai-unlock.sh)
```

---

## 三、Clash / Mihomo AI 专属分流规则（防跨国横跳）

为了避免日常看视频切节点时把 Claude / OpenAI 一起切到香港或不支持地区，建议在 **Clash Verge Rev / FlClash / Mihomo** 中单独建一个 `AI-Group` 策略组（**手动固定为单个美国或日本节点，关闭自动测速切换**），并直接引用本仓库规则集：

```yaml
rule-providers:
  ai-services:
    type: http
    behavior: domain
    url: "https://raw.githubusercontent.com/chezawalex/ai-network-guide/main/rules/ai-services.yaml"
    path: ./ruleset/ai-services.yaml
    interval: 86400

rules:
  - RULE-SET,ai-services,AI-Group
```

规则集已覆盖：**Anthropic (Claude / Claude Code)**、**OpenAI (ChatGPT / Sora / Codex)**、**Google Gemini / AI Studio / Antigravity**、**Cursor**、**GitHub Copilot**、**Perplexity**、**xAI (Grok)** 等常用域名。完整规则见 [`rules/ai-services.yaml`](rules/ai-services.yaml)。

---

## 四、高频报错与防封速查

### 1. Claude 防封号 4 条底线
1. **绝对不要连香港节点**：Anthropic 不支持香港地区，误连一次即可触发账号停用。
2. **锁定单一支持地区**：注册与日常使用尽量固定在美西或日本，不要上午日本、下午美国、晚上新加坡来回横跳。
3. **浏览器环境隔离**：给 Claude / ChatGPT 单独建一个 Chrome Profile，避免和国内网站 Cookie、插件混用。
4. **远离万人共享廉价机房 IP**：被脚本扫烂的 IP 极易一登即封；重度 Max/团队账号可考虑独享家宽，个人日常开发选持续维护 AI 纯净出口的专线（如 [白菜云](https://xx.52bcy.site/#/register)）性价比最高。

### 2. Claude Code / Cursor 报 `ETIMEDOUT` 或 `403`
- **原因**：命令行终端和部分 IDE 进程默认不走系统 HTTP 代理。
- **最省心解法**：直接在代理客户端（FlClash / Clash Verge Rev 或 [白菜云专属客户端](https://xx.52bcy.site/#/register)）中打开 **TUN 模式（虚拟网卡）**，即可自动接管所有 CLI / IDE / Git / npm 流量。
- **临时环境变量解法（macOS / Linux）**：
  ```bash
  export HTTPS_PROXY=http://127.0.0.1:7890
  export HTTP_PROXY=http://127.0.0.1:7890
  ```
  > 注意：部分 Node.js / Electron 进程对 `socks5://` 兼容性差，优先使用 `http://` 混合端口。

### 3. ChatGPT 提示 `Access Denied` 或明显「降智」
- OpenAI 会根据出口 IP 的风险评分（Fraud Score）动态处置：高危 IP 直接弹 `Access Denied (1020)`；中危滥用 IP 则静默路由到轻量模型（回答敷衍、联网和生图不触发）。
- 切换为干净的美/日/新原生节点，清除 `chatgpt.com` Cookie 后重新登录即可恢复满血推理。

---

## 五、延伸阅读与完整图文手册

- **AI 网络防封与排错深度图文教程**：[AI 网络配置指南（ainetguide.org）](https://ainetguide.org/)
- **FlClash / Clash Verge Rev / 小火箭 / v2rayN 客户端中文手册**：[OpenNeta 客户端手册（openneta.org）](https://openneta.org/)

---

*如果这份规则集和检测脚本帮到了你，欢迎点个 **Star** 收藏，后续会随大模型与客户端更新持续维护。*
