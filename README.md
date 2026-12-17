# USTCORI 虚拟仿真实验 Agent 攻略

> 给人类看的快速上手指南。仓库里的实验攻略和 Skill 主要写给 Agent 阅读；人类只需要按本页把 DSH 和虚拟仿真环境准备好，再把任务交给 Agent。

## 本仓库介绍（给人看的）

本仓库旨在帮助同学们使用 Agent 完成 HuBi 的大物虚仿实验。一般来说，Agent 的 Computer Use 由于虚仿实验窗口的高权限，无法完成虚仿实验中的点击等交互；本仓库通过 PowerShell 脚本提权解决了这个问题，使虚仿实验可以仅靠 Agent 完成，并且在反复尝试下取得满分。

另外，本仓库内附大量 Skill，以及「ICCD」「核磁成像」两个实验的满分攻略（注意：这些攻略主要是给 AI 看的，不建议人类初学者照着底层步骤操作），后续预计还会更新「QLab」等虚仿实验的满分攻略。

| 想了解什么 | 打开哪里 |
|---|---|
| ICCD 满分实验包 | [iccd/README.md](iccd/README.md) |
| 核磁成像满分实验包（原生时域模数据自动化） | [mri/README.md](mri/README.md) |
| 仓库详细参考／维护者指南（通用脚本、架构、贡献方式） | [docs/project-guide.md](docs/project-guide.md) |
| 通用 Agent Skill | [skills/ustcori-virtual-lab/SKILL.md](skills/ustcori-virtual-lab/SKILL.md) |
| 主要更新记录 | [CHANGELOG.md](CHANGELOG.md) |

## 本仓库使用教程（给人看的）

推荐使用 DSH，接下来也以 DSH 为例：

1. 下载并安装 DSH。
2. 模型选择 **deepseek v4.1 flash 1214**，思考强度推荐 **high**。
3. 权限给**完全权限**。
4. **重点：**一定要开启内置插件中的「**自动电脑操作**」，并在该插件配置中开启「**允许请求使用系统鼠标和键盘**」，以便 Agent 接管电脑完成实验。
5. 将本仓库下载并放入工作区。
6. 提前安装好虚仿实验的软件，提前在浏览器打开并登录虚仿实验平台的网页。
7. 让 Agent 根据仓库中的内容完成你需要完成的实验即可。

> 仅在自己的账号和已授权课程实验中使用自动化；不要修改客户端、服务端或成绩数据，不要绕过登录、监考或访问控制。

## 给 Agent 的起点

- 做任意科大奥锐／USTCORi 实验前，先加载 `skills/ustcori-virtual-lab/SKILL.md`。
- 做 ICCD 时加载 `iccd/skills/iccd-virtual-lab/SKILL.md`。
- 做核磁成像时加载 `mri/skills/mri-virtual-lab/SKILL.md`；不同机器先按 [mri/prompts/ADAPT_AND_RUN.md](mri/prompts/ADAPT_AND_RUN.md) 做环境探测和适配，不要直接照抄参考机器坐标。
- 更多仓库结构、通用提权输入脚本、贡献与隐私要求见 [docs/project-guide.md](docs/project-guide.md)。