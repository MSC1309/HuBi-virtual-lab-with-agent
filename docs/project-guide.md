# USTCORI Virtual Lab Agent

> 说明：本文件是仓库的详细参考／维护者指南（通用提权输入脚本、架构、实验导入与贡献规范）。人类新手请从根目录 [README.md](../README.md) 开始；Agent 请加载 skills/ustcori-virtual-lab/SKILL.md 及对应实验包 Skill。

> 用 Agent 操作浏览器和 Windows 桌面，完成「科大奥锐 / USTCORi」类虚拟仿真实验的可复用工作流、脚本与 Skill。
>
> **实测案例：湖南大学「增强电荷耦合器件（ICCD）」——官方成绩 100 / 100，14 项评分点全部通过；「核磁成像（3学时）」——原生时域模数据自动测量整轮官方 100 / 100。**

这是一个面向学习者与 Agent 的开放式工作流仓库，不是破解器，也不修改客户端、服务端或成绩数据。所有分数都来自按正常界面流程完成实验后，官方教学系统的真实判分。

---

## 1. 这个仓库解决什么问题

虚拟仿真实验的难点通常不在实验原理，而在三件琐碎的事：

1. **跨进程界面**：浏览器负责登录和拉起实验，真正的实验场景却是独立的 Windows 桌面程序（常见为高权限 WPF 程序）。
2. **不统一的输入方式**：标准按钮、自绘菜单、下拉框、数值框、必须拖动的旋钮、需要连续多次点击的阀门混在一起；常规的“点一下”经常无效。
3. **评分不透明**：官方成绩页只给总分，必须打开「查看实验数据」逐项对照，才能定位到底哪一步没有被仿真记录。

本仓库把一次从 0 到 100 的真实排查沉淀为：

- 一套通用的 Windows 桌面自动化脚本（提权真实输入 + UIA + 截图）；
- 一份 Agent 可直接加载的通用 Skill；
- 一套换新实验时可照填的模板；
- 一个完整的 ICCD 实验包：指导书、原理、逐项步骤、坐标/控件表、评分对照、故障排查、从 80 分到 100 分的复盘，以及去隐私的官方成绩截图。

---

## 2. 适用范围与边界

**适用**

- Windows 10/11 桌面；
- 科大奥锐 USTCORi 仿真客户端（或其他需要独立 Windows 程序 + 浏览器配合的虚拟实验）；
- 经授意、可用自己账号登录的课程实验、练习与无障碍/效率自动化；
- 单个 Agent（推荐带 Windows 桌面 CUA 能力），或半自动人机协作。

**不适用 / 禁止**

- 绕过登录、监考、设备控制或任何访问控制；
- 修改考试数据、伪造学习记录、代考或冒充他人；
- 在未经授权的电脑或账号上运行；
- 直接把含姓名、学号、Cookie、Token、浏览器配置的截图/日志发布到公开仓库。

> 本仓库的脚本会模拟你在本机已授权的交互，请遵守学校学术诚信规范和实验平台条款。默认只应操作自己的账号、自己的实验会话。

---

## 3. 仓库结构

```text
HuBi-virtual-lab-with-agent/
├─ README.md                         你在这里
├─ LICENSE                           MIT（原创代码与文档）
├─ NOTICE.md                         第三方教材/商标说明
├─ CONTRIBUTING.md                   贡献与隐私要求
├─ .gitignore                         防止日志、截图、凭据被误提交
├─ docs/
│  ├─ getting-started.md             安装与首次使用
│  ├─ architecture.md                Agent 工作流架构与分工
│  ├─ windows-automation.md          Win32 提权输入 / UIA / 截图实测结论
│  ├─ experiment-onboarding.md       换一门新实验的 10 步方法
│  ├─ scoring-verification.md        对照官方评分表定位扣分项
│  └─ safety-privacy.md              安全、隐私、公开发布前的脱敏清单
├─ skills/
│  └─ ustcori-virtual-lab/           通用 Skill（可复制到 DSH skills 目录）
│     ├─ SKILL.md
│     └─ references/                 操作速查、控件模式、排错、隐私
├─ scripts/
│  ├─ README.md
│  └─ win32/
│     ├─ InputAgent.ps1              提权常驻输入/自动化执行器
│     ├─ Start-Agent.ps1             绑定 Main 并启动
│     ├─ Invoke-Agent.ps1            发送命令并取回结果
│     └─ Stop-Agent.ps1              停止后台执行器
├─ templates/
│  ├─ experiment-README.md           新实验子目录模板
│  ├─ mapping-and-scoring.md         控件地图 + 评分对照模板
│  └─ troubleshooting.md             故障排查模板
├─ iccd/                             ★ 具体实验包：增强电荷耦合器件
│  ├─ README.md                       一页入口（先看这里）
│  ├─ docs/
│  │  ├─ 01-overview.md               实验概览与评分结构
│  │  ├─ 02-principles-and-instruments.md
│  │  ├─ 03-full-runbook.md           从启动到交卷的逐项步骤
│  │  ├─ 04-controls-and-coordinates.md
│  │  ├─ 05-perfect-score.md          ★ 14 项满分攻略
│  │  ├─ 06-troubleshooting.md
│  │  ├─ 07-from-80-to-100.md         两次实跑复盘：旧结论哪里错了
│  │  └─ 08-verification-and-evidence.md
│  ├─ reference/
│  │  ├─ ICCD实验指导书.pdf            原始指导书（第三方资料，见 NOTICE）
│  │  └─ ICCD实验指导书_文字版.txt      便于检索的抽取文本
│  ├─ assets/                         已脱敏的操作截图与官方成绩截图
│  ├─ tools/                          ICCD 实跑用过的提权检查工具
│  └─ skills/iccd-virtual-lab/         ICCD 专属 Skill（可与通用 Skill 一起安装）
└─ mri/                              ★ 具体实验包：核磁成像（3学时）
   ├─ README.md                       入口、一键运行、边界
   ├─ docs/                           官方方法/评分、测量复盘、100分证据、移植边界
   ├─ prompts/ADAPT_AND_RUN.md        让其他Agent按当前环境生成适配脚本的提示词
   ├─ tools/                          原生GS→显示模数据→峰值→当前题提交自动化脚本
   ├─ evidence/                       参考运行的答案JSON与93次原生读数CSV
   ├─ assets/score-100-redacted.png   脱敏官方100分截图
   └─ skills/mri-virtual-lab/         MRI专属Skill（可单独安装）
```

---

## 4. Agent 快速开始

### 4.1 安装 Skill

DeepSeek Harness 会从用户目录的 `skills` 中发现 Skill。按需复制三个目录（路径按你的环境替换；也可只装要做实验的专属 Skill 及其通用依赖）：

```powershell
$repo = "C:\path\to\HuBi-virtual-lab-with-agent"
$dst  = "$env:USERPROFILE\.dsh\skills"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item "$repo\skills\ustcori-virtual-lab" $dst -Recurse -Force
Copy-Item "$repo\iccd\skills\iccd-virtual-lab" $dst -Recurse -Force
Copy-Item "$repo\mri\skills\mri-virtual-lab" $dst -Recurse -Force
```

下一次会话中：

- 任何 USTCORI 虚拟实验：加载 `ustcori-virtual-lab`。
- 做 ICCD 时：同时加载 `iccd-virtual-lab`。
- 做核磁成像时：同时加载 `mri-virtual-lab`；新机器先按该实验的 `prompts/ADAPT_AND_RUN.md` 探测/适配。

> 其他 Agent 框架如果支持 `SKILL.md` / Markdown 指令，可直接把这两个目录作为项目级 prompt/skill 使用；核心内容是纯 Markdown。

### 4.2 给 Agent 的任务写法

示例（中文自然语言即可）：

> 用浏览器进入我的虚拟仿真实验课程，完成 ICCD 实验并争取满分，结束后交卷并从官方成绩页查看逐项结果。先阅读仓库里两个 SKILL.md 以及 iccd/docs 下的运行手册；不要修改任何考试或服务端数据。

核磁成像的Agent任务示例：

> 阅读 `mri/skills/mri-virtual-lab/SKILL.md` 和 `mri/prompts/ADAPT_AND_RUN.md`。先只读检查当前Windows/DPI/窗口与控件是否符合参考模板；不符合就生成当前环境profile/适配层并做无副作用自检。然后按官方原生「采样→显示模数据」路线，在同一次重置与提交之间完成测量，运行完整实验并核对官方成绩。不要沿用参考答案的随机项。

Agent 应当先读文档、核对当前屏幕，再操作；遇到提示先读提示，不得盲目重复点击。

---

## 5. 人工最快复现路径（ICCD）

先阅读 [iccd/README.md](../iccd/README.md) 与 [满分攻略](../iccd/docs/05-perfect-score.md)。手动操作时记住三个最关键的实测事实：

1. **先关灯，再采集**；实时采集和动力学采集都要在关灯状态下进行。
2. **硬件有强制顺序**，顺序错误会被仿真拒绝并显示红色提示：
   - 开机：信号发生器 → 高压脉冲发生器（POWER、OUTPUT ENABLE）→ 氦气瓶（气瓶阀多次左击、减压阀多次左击）→ 流量控制显示仪（电源、MFC3 阀）→ 示波器 → 直流电源（电源、拖动调压旋钮、HV ON）。
   - 关机：直流电源（右键拖动调压旋钮回零 → HV OFF → 电源）→ 氦气瓶（右键减压阀到零 → 右键气瓶阀）→ 示波器 → 信号发生器 → 高压脉冲发生器（OUTPUT ENABLE → POWER）→ 流量控制显示仪（MFC3 阀 → 电源）。
3. **直流电源右侧电压旋钮是“拖动”，不是单击。** 左键向右拖升压；关机用**右键向左拖**降压。读数必须降为 0，HV OFF 才生效。旧笔记中的“点一下/右键旋钮×N”不会改变读数，这也是过去卡在 80 分的关键原因之一。

---

## 6. 通用脚本：提权真实输入执行器

仿真 `Main.exe` 常以管理员完整性运行。普通权限进程的模拟输入可能被 UIPI 丢弃；本仓库使用**管理员 PowerShell 中的 `SetCursorPos` + `mouse_event` / UIAutomation**，脚本目录本身不含任何二进制。

```powershell
# 1) 绑定当前可见的 Main.exe 窗口并启动提权执行器（会弹 UAC，请确认）
.\scripts\win32\Start-Agent.ps1 -ProcessName Main

# 2) 查询窗口矩形（屏幕坐标）
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"rect"}'

# 3) 置顶 + 真实左键点击屏幕坐标
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"top"}'
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"riclick","sx":700,"sy":500,"n":1}'

# 4) 抓全屏原始截图（由执行器用 CopyFromScreen）
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"grab","path":"C:/Users/me/Pictures/lab-raw.png"}'

# 5) 结束后台执行器
.\scripts\win32\Stop-Agent.ps1
```

运行时文件默认在 `%LOCALAPPDATA%\USTCORILabAgent`（`cmd.json`、`res.json`、`agent.state`），可用 `-StateDir` 覆盖。完整命令表见 [scripts/README.md](../scripts/README.md) 与 [通用 Skill 参考](../skills/ustcori-virtual-lab/references/command-cheatsheet.md)。

> UAC 必须由使用者本人确认。脚本不会绕过 Windows 安全机制。若你的环境不允许提权，仍可完全手动完成 ICCD，本仓库的攻略同样适用。

---

## 7. 实测结果（已脱敏）

### 核磁成像（2026-12-17）

`mri/tools/Invoke-MriRound.ps1` 无人值守完成 Q1–Q8：官方成绩页 **100 / 100**，单轮脚本运行约 **33分15秒**，93次原生时域模数据读数。方法关键是用官方「显示模数据」时域峰值而非FFT谱峰高度，并在同一题状态内测量并提交。详见 [mri/README.md](../mri/README.md)、[验证证据](../mri/docs/03-verification-and-evidence.md) 与 [脱敏官方100分截图](../mri/assets/score-100-redacted.png)。

### ICCD（2026-12-15）

官方「查看实验数据」：总分 100，本题得分 100；第 2 项「打开各设备电源开关」、第 12 项「关闭所有仪器电源开关」均由第一轮的「未完成」变为「已完成」。14 项全部一致。

- [官方成绩明细（已脱敏）](../iccd/assets/score-100-itemized.redacted.png)
- [官方成绩查看（已脱敏）](../iccd/assets/score-100-history.redacted.png)

> 发布前请确认这些图片已移除账号、姓名等个人信息；当前版本通过遮挡处理，不含真实账号与姓名。

---

## 8. 贡献另一门实验

1. 复制 `templates/experiment-README.md` 到 `新实验名/README.md`，参考 `iccd/` 的目录布局。
2. 填写：实验目标、评分表（每项分值与官方判定文案）、仪器/控件地图、逐步运行手册、故障对照。
3. 至少完成一次**官方成绩页逐项核对**；不要凭界面“看起来做了”推断已经得分。
4. 没有实测证据的猜测必须标成「待验证」；被新证据推翻的旧结论要明确记录在复盘中。
5. 删除或遮挡所有姓名、学号、账号、头像、Cookie、Token、内网个人路径；遵守 [CONTRIBUTING.md](../CONTRIBUTING.md)。

---

## 9. 许可与声明

- 本仓库原创代码以 [MIT License](../LICENSE) 发布。
- `iccd/reference/` 中的实验指导书及其他标明的第三方材料版权归原权利人所有，仅为学习/兼容性参考；公开再分发前请确认你拥有相应许可，详见 [NOTICE.md](../NOTICE.md)。
- USTCORi / 科大奥锐 / 湖南大学等名称与商标归各自权利人所有，本项目与它们无隶属或背书关系。
- 本项目按“现状”提供，不保证任何具体客户端版本永久可用；虚拟仿真 UI 更新后请按 [换新实验/版本适配方法](experiment-onboarding.md) 重新核对。
