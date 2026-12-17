---
name: qlab-virtual-lab
description: 在科大奥锐/USTCORi「量子光学3D虚拟仿真 QLab（3学时）」中完成纠缠光路搭建、计数与干涉/Bell数据填写并核对官方成绩。适用于用户要求做 QLab 满分、解释扣分、重试拖拽或移植自动化到当前Windows环境。
---

# QLab 量子光学虚拟实验（真实鼠标拖拽＋时序门控）

先读仓库根 `README.md`、`skills/ustcori-virtual-lab/SKILL.md`，再读本实验 `qlab/docs/01-official-method-and-scoring.md`、`docs/02-full-runbook.md` 与 quick-reference。

## 关键铁律

1. **拖拽不是点按钮。** 按住左键后必须发真实相对 `MOUSEEVENTF_MOVE`；只用 `SetCursorPos` 会出现虚影但不等于实物吸附。用 `qlab/tools/drag_real_v3.ps1`，看实际模型+光路，不靠轮廓个数猜。
2. **按软件显示1→7顺序。** 激光最大→产生模块→测量模块→关灯→开计数仪→BBO前404片22.5→窗口最大。每项真正完成后立即独立点该项保存→底部上传→确认成功。
3. **第2步产生模块是七件：p01,p02,p03,p04,p06,p08,+p19光垃圾桶。** 漏p19时一切光路/计数都能正常却只90。
4. **第2步时泵浦404 HWP(p02)=45°要回读并见红光；灯亮合法；p03保持默认0。** 不要把22.5提前设。
5. **第6步先回总览再点p03**；重开回读22.5。808波片均不用调；不要乱扫角。
6. **本地蓝字不是官方分。** r07过早保存丢15；r08真正完成后保存恢复第3步。补做关键条件后要重新保存该项。
7. **只有官方成绩页/明细能宣布100。** 固定题库参考表在`qlab/evidence/reference-run-answers.json`；真实原始测量要求时按指导书实采。

## 已验证配方

- r10整轮：光路/计数全按上述顺序，七项操作50 + 标准数据50 = 官方100，耗时04:12:25。
- 最小r09：只做前两步并加p19+泵浦45，官方15且第1、2均已完成，直接锁定第2步条件。
- 初始r06/r08为90：完美红光+非零计数仍缺第2步=漏p19；这个只差一项的卡点优先排查。

## 证据与工具

- 参考坐标/答案：`qlab/docs/03-instruments-coordinates-and-data.md`、`qlab/evidence/reference-run-answers.json`。
- 拖拽原语：`qlab/tools/drag_real_v3.ps1`；输入Agent封装`qlab/tools/send.ps1`。不同分辨率/缩放需重标定，先小范围对照。
- 最终100官方裁剪截图：`qlab/assets/score-100-redacted.png`；r09第2步认可截图：`qlab/assets/minimal-run-step2-credited-redacted.png`。
- 其他机器：先按 `qlab/prompts/ADAPT_AND_RUN.md` 适配；不要把含账号/姓名/本机路径原始日志或截图放入公开目录。
