# ICCD 增强电荷耦合器件（2学时）— 满分实验包

> **官方实测：100 / 100，14 项全部正确**（2026-12-15，湖南大学虚拟物理实验教学系统，普通物理实验AII）。
> 本目录是独立的“具体实验包”；通用输入工具在仓库根 `../scripts/`，通用 Agent Skill 在 `../skills/`。

## 先看哪一篇

| 你的目的 | 打开 |
|---|---|
| 想最快拿满分：按顺序勾一遍 | [★ 14 项满分攻略与检查表](docs/05-perfect-score.md) |
| 第一次做：从进浏览器到交卷逐步照做 | [全流程运行手册](docs/03-full-runbook.md) |
| 找按钮/坐标/参数/ AutomationId | [控件地图与坐标表](docs/04-controls-and-coordinates.md) |
| 理解实验目的/原理/仪器 | [实验概览](docs/01-overview.md)、[原理与仪器](docs/02-principles-and-instruments.md) |
| 哪一步卡住/报红字 | [故障排查](docs/06-troubleshooting.md) |
| 为什么过去只有80？这次怎么变成100 | [从80到100的复盘](docs/07-from-80-to-100.md) |
| 官方成绩证据与脱敏 | [验证与证据](docs/08-verification-and-evidence.md) |
| 给 Agent 加载的专属 Skill | [`skills/iccd-virtual-lab/SKILL.md`](skills/iccd-virtual-lab/SKILL.md) |
| 官方原始指导书 | [`reference/ICCD实验指导书.pdf`](reference/ICCD实验指导书.pdf) |

## 一句话流程

**正常浏览器进入 ICCD → 折叠面板并关灯 → 按 信号源→高压脉冲→氦气瓶→MFC→示波器→直流 开机（直流旋钮要拖动调压再 HV ON）→ 实时模式采集 → 切动力学+Gater+Auto-Save → 重拍背景→CBc→采集10帧 → JPEG Color 转换 → 直流降压回零/HV OFF/断电 → 关氦气瓶→示波器→信号源→高压脉冲→MFC → 交卷 → 成绩查看100。**

## 本次实测关键点（最容易丢分的）

1. **关灯要最早；所有采集（包括实时模式）都必须在暗场。**
2. **开机/关机有严格顺序**，被拒绝的红色提示意味着该动作没有生效，必须先满足前置。
3. **氦气瓶不是“点不开”**：气瓶阀和减压阀是**多次左击逐步旋开**；关闭用多次右击。MFC3 显示 **1.50** 是气路通了的直接证据。
4. **直流电源调压旋钮必须按住拖动**：左键向右拖升压；关机用**右键向左拖**回到零，再点 HV OFF。只单击/右键单击不会改变电压读数。
5. **参数定稿 → OK → 关灯 → 重拍背景 → 选 CBc → Take Signal。** 打开 Setup Acquisition 或改参数会作废旧背景，必须重做。
6. **MFC3 关机先关阀再关电源**；即使显示归零，如果仿真仍提示“请先关闭阀门开关”，说明阀的逻辑状态还未关闭，需要再正确点击阀控直至电源开关被接受。
7. **交卷必须真实点主窗口 X → 对话框点「是」**，再以官方逐项明细为准，不凭感觉。

## 官方成绩截图（已脱敏）

- ![官方成绩查看：ICCD 100 分](assets/score-100-history.redacted.png)
- ![官方成绩明细：总分100，本题得分100](assets/score-100-itemized.redacted.png)

## 版权

实验指导书、软件名称与截图UI版权归各自权利人；参考与再分发注意 `../NOTICE.md`。
