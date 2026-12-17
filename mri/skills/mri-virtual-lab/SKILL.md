---
name: mri-virtual-lab
description: 在科大奥锐/USTCORi「核磁成像（3学时）」虚拟仿真中，用原生时域模数据与脚本完成/核验实验。适用于用户要求做核磁成像满分、核对扣分、原生GS模数据寻优、或把参考自动化迁移到当前Windows环境。
---

# 核磁成像虚拟实验（原生时域模数据优先）

先读仓库根 `README.md`、`skills/ustcori-virtual-lab/SKILL.md`，再读本目录的参考卡与 `mri/docs/01-official-method-and-scoring.md`。

## 关键铁律

1. **官方观测量是原生「采样 → 显示模数据」的时域模信号峰值**，不是FFT1D谱峰高度。FFT只用于确认共振/设置中心频率。
2. **不要背随机项。** 相位差、频率、T1/T2可核对参考固定值；P1、P2、RFAmp1、RFAmp2每轮重新测量。
3. **先重置目标题→初始化→测量→同题直接提交，中间不得再重置。** 否则随机参数重抽会让测量值与评分标准错位。
4. **不要从红绿两路截图猜相位/幅度。** 原生「显示模数据」只有一条非负蓝色时域曲线；读出的曲线峰值必须至少有足够采样列，否则报错停止。
5. **提交要等真实「提交成功」弹窗再点确定。** 不要用很早的固定屏幕坐标，按钮bounds取实时值。
6. **只有官方成绩页逐项核对后才能报成绩。** 没满分就如实说。

## 操作速查

- 参考运行环境：Windows11 + Edge +管理员Main.exe +提权 `scripts/win32/InputAgent.ps1`；Python需Pillow，设置`MRI_PYTHON`或用PATH里的python。
- Q1–Q5：重置到目标题后，以该题状态做硬脉冲FID扫描 `tbP1`（默认H_SP1D），设`tbO1=438`，切显示模数据，原生GS→Stop→读峰值。P2=2P1。
- Q6–Q8：New选`S_SP1D`（官方先调软FID），同法扫描`tbRFAmp1`；RFAmp2=2RFAmp1。
- 候选先14,16,18,20,22,24，再对近峰奇数补点；仅最高两值相差在噪声内时各复测一次。参考运行93读数/33分15秒完成整轮。
- 填写：相位0.5，频率22.438；Q3 T2=50，Q4/Q5 T1=176.4（参考客户端常数，异版须拟合）。
- 自动总脚本：`pwsh -File mri/tools/Invoke-MriRound.ps1`，建议Agent后台运行、通过`auto_runs/<RunId>/round.log`查看进度。先读`prompts/ADAPT_AND_RUN.md`做环境校准。

## 反例（防止重复旧错）

- 原生FFT峰值虽然平滑，却不是官方时域模峰值；用它会得到78分左右。
- 把测量与提交分开重置，曾出现Q8只拿12/15的假误差；同状态重测可100。
- 只看界面“提交成功”字样截图不够，必须真正点到实时弹窗按钮；用轮询而不是早先固定坐标。

## 证据与别处

- 参考成绩：官方100分，见 `mri/assets/score-100-redacted.png`、`mri/docs/03-verification-and-evidence.md`。
- 数值方法：`mri/tools/native_mod_amp.py`；自动化边界和待重构项：`mri/docs/04-automation-and-portability.md`。
- 不同机器：先UIA/截图标定窗口与控件，不照抄参考绝对坐标；机器相关profile放本机运行时，不写死进SOP。
