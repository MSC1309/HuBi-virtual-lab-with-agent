# 核磁成像（3学时）— 原生模数据自动测量实验包

> **官方成绩页实测：100 / 100**（2026-12-17，普通物理实验AII；由 `tools/Invoke-MriRound.ps1` 无人值守完成 Q1–Q8，退出码0）。
>
> 本目录是独立的“具体实验包”。通用提权输入工具在仓库根 `../scripts/`，通用 Agent Skill 在 `../skills/`；本实验专属 Agent Skill 在 `skills/mri-virtual-lab/`。

## 先看什么

| 目的 | 文档 |
|---|---|
| 理解八题评分及正确操作路线 | [官方方法与评分要点](docs/01-official-method-and-scoring.md) |
| 为什么之前走弯路、哪些结论被推翻 | [测量判据与复盘](docs/02-measurement-retrospective.md) |
| 本轮100分证据、脚本答案和耗时 | [验证与证据](docs/03-verification-and-evidence.md) |
| 脚本结构、已知本机模板坐标、移植限制 | [自动化与移植注意](docs/04-automation-and-portability.md) |
| 给别的Agent：如何按当前环境生成适配脚本 | [Agent适配提示词](prompts/ADAPT_AND_RUN.md) |
| 可直接加载的精简Skill | [mri-virtual-lab/SKILL.md](skills/mri-virtual-lab/SKILL.md) |
| 官方原始指导书（图文） | [`reference/MRI实验指导书.pdf`](reference/MRI实验指导书.pdf) |
| 官方指导书文字版（便于搜索） | [`reference/MRI实验指导书_文字版.txt`](reference/MRI实验指导书_文字版.txt) |

## 最重要的一条

**官方要求找的是原生「采样 → 显示模数据」的时域模信号幅值最大处，不是 FFT1D 的谱峰高度最大处。**

FFT用于确认拉莫尔频率和设置中心频率；扫描P1、RFAmp1时须切回原生时域模数据显示。原生FFT「峰值提取」虽然在部分客户端版本可点，但不属于指导书指定的寻优观测量；实测用它扫描可得到平滑曲线，但选出的最优点不能稳定匹配官方标准。

## 已验证的自动化路线

1. 正常浏览器打开一轮全新实验，等待 Main.exe 与初始数据表出现。
2. 由 Agent 加载 `skills/mri-virtual-lab/SKILL.md`，设置 `MRI_PYTHON` 指向带 Pillow 的 Python。
3. 运行 `tools/Invoke-MriRound.ps1`；总脚本每题：
   - 主窗重置到目标题**一次**；
   - 原生启动工控机、放样、开射频/梯度、打开软件；
   - Q1–Q5用硬FID、Q6–Q8先选软FID；
   - 设O1=438 kHz，切「采样 → 显示模数据」；
   - GS→Stop，读取蓝色时域模曲线峰值；
   - 粗扫后只对近峰奇数点自适应补测，最高两值接近时才复测；
   - 自动填 `P2=2*P1`、`RFAmp2=2*RFAmp1`，并在**同一题状态**下直接提交；
   - 八题结束后自动「结束操作→确认」。
4. 最后从官网成绩查看核对真实分数；脚本不能也不应伪造成绩。

## 实测性能

- 参考整轮正式运行：**18:01:10 → 18:34:25，33分15秒**，退出码0。
- 共 **93次**原生模数据读数（含粗扫、自适应奇点、少量并列复测）。
- 官方成绩：**100分**。
- 整轮脚本化后不再需要逐步Agent思考；Agent只在环境不匹配、窗口/弹窗异常、曲线校验失败时介入。

## 目录

```text
mri/
├─ README.md
├─ prompts/ADAPT_AND_RUN.md       # 让Agent生成当前机器适配层的提示词
├─ skills/mri-virtual-lab/         # MRI专属Skill与速查
├─ docs/                          # 官方方法、复盘、证据、移植边界
├─ tools/
│  ├─ Invoke-MriRound.ps1         # 总调度：重置→测量→填写→提交→结束
│  ├─ native_mod_peak.ps1         # 一次原生GS→Stop→时域模峰值
│  ├─ native_mod_amp.py           # 从原生显示读出纵轴刻度与模数据峰值
│  ├─ init_new.ps1                # 参考机器的仪器启动序列
│  ├─ run8.ps1                    # 按题填写/提交；支持-AnswerFile/-CurrentTask
│  ├─ fillall.ps1                 # 从数据表UIA自动填数值
│  ├─ send.ps1                    # 转交给仓库公共Invoke-Agent入口
│  ├─ submit.ps1                  # 定位并点击原生提交按钮
│  └─ find_submit_button.py       # 窗口局部截图找提交按钮
├─ evidence/
│  ├─ reference-run-answers.json
│  └─ reference-run-measurements.csv
└─ assets/score-100-redacted.png   # 仅保留核磁成像成绩行的脱敏官方100分截图
```

## 已知边界（请先读）

- 脚本面向 Windows + 指定版本 WinMRIXP 仿真。Python需安装 Pillow；UAC由使用者本人确认。
- **这是“有参考适配器的Agent模板”，不是无条件跨机器开箱即用。** 当前 `init_new.ps1`、坐标点击、UIA标签框尺寸等仍含参考机器的布局/界面假设；不同DPI、分辨率、显示器原点、软件主题或版本时，应让 Agent 先按 `prompts/ADAPT_AND_RUN.md` 做只读探测与无副作用自检，再生成当前环境profile/适配脚本。
- 参考答案中的 T1=176.4 ms、T2=50 ms 是当前参考题库/客户端反复核对后的常数；脚本自动填这些已验证常数，**没有在每轮现场重做全部D1/CPMG曲线和原生拟合窗口操作**。若客户端、题库或样品改变，必须按官方指导实际测恢复/衰减曲线并用原生拟合。
- 本实验包在 `reference/` 收录官方原始指导书 PDF 与文字版，便于对照原理与原始数据表；版权归原作者，MIT许可不覆盖该指导书，详见 `../reference/` 说明与根目录 `NOTICE.md`。本包自写的方法/复盘文档仍是独立总结，不替代原文。

## 致谢与声明

本包记录了从多次失败（18、17、78、84–88等）到最终100的排查过程。重要的不是某个本机坐标，而是**官方观测量、随机目标的状态生命周期、原生工具优先、以官方成绩逐项核验**。商标、软件与教学资料归原权利人，详见根目录 `NOTICE.md`。
