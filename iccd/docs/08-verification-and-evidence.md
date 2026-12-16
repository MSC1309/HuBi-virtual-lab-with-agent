# 08 官方验证、成绩证据与脱敏

## 1. 验证的是官方页面，不是自评

本次满分不是按经验推断，而是从教学系统页面实际核对：

1. 点击主窗口右上 X → 出现「退出选项 / 是否确定退出仿真实验系统？」→ 点「是」。
2. 等客户端正常退出、服务器同步。
3. 浏览器教学系统 →「成绩查看」：ICCD 行历史最好成绩刷新为 **100**。
4. 该行点「查看数据」→ 官方「查看实验数据」弹窗：标题为增强电荷耦合器件（ICCD）（2学时），右侧显示 **总分：100　本题得分：100**。
5. 弹窗逐项核对：第1–9项可见均为 `已完成` 等对应标准，后续第13项 `是`、第14项 `是`；结合总分100=14项满额，可确认无任何扣分项。尤其第2项已变为「已完成各仪器电源开关的打开」，第12项为「已关闭所有仪器电源开关」。

## 2. 发布包中的脱敏证据

### 2.1 成绩查看（表格区域）

![官方成绩查看：ICCD行100](../assets/score-100-history.redacted.png)

- 文件：`iccd/assets/score-100-history.redacted.png`
- 来源：官方成绩查看页面截图（1680×1003）→ 仅裁剪出公开的成绩表区域（页脚/页头欢迎语/浏览器标签等已移出发布图）。
- 可见信息：表头「课程名称/实验/耗时(时:分:秒)/实验成绩/操作」，第一行「普通物理实验AⅡ / 增强电荷耦合器件（ICCD）（2学时） / 8:02:33 / **100**」。耗时是账号累计值，包含旧尝试，不是单次实验用时。
- 没有账号、姓名、头像或其他个人信息。

### 2.2 查看实验数据（总分/逐项）

![官方查看实验数据：总分100 本题得分100](../assets/score-100-itemized.redacted.png)

- 文件：`iccd/assets/score-100-itemized.redacted.png`
- 来源：官方「查看实验数据」弹窗截图，已裁剪到仅弹窗主体（去掉浏览器顶部其他标签/书签等环境信息）。弹窗标题下的「账号：… 姓名：…」红字整行已用不透明白色色块移除（只留白），其余分数与判定原样保留，未用模糊/可逆处理。
- 可见：实验题目行、右侧「总分：100　本题得分：100」，以及第1–9项及后续可滚动内容。第2项学生答案/标准答案均为已完成打开；第1、3–9项均 `已完成`。
- 本发布包已只保留官方弹窗主体，不含浏览器其他标签、书签、登录信息等环境内容。

> 原始未脱敏截图只存于操作者本机工作目录之外/未发布；**不要**把本机原始成绩截图或含登录页的截图提交到仓库。

## 3. 其他操作证据（仅软件/仪器窗口，不含账号）

这些截图用于证明各步骤的 UI 反馈；均裁剪到单一软件/仪器窗口，未包含浏览器登录信息。

| 证据 | 说明了什么 |
|---|---|
| `assets/setup-realtime.png` | 实时模式：Real time / Internal / Fire only / Exposure 0.100 |
| `assets/aolis-realtime-signal.png` | 实时 Take Signal 成功：彩色等离子体发光条（暗场蓝底） |
| `assets/setup-ccd-kinetic.png` | 动力学 CCD timings：Kinetic series/External/DDG on、0.1/2/10（该张截取时 AutoSave 尚未勾选，设置最终状态见下张AutoSave/gater） |
| `assets/setup-gater-autosave.png` | Gater：Integrate on chip勾选、delay10μs、width10ns、step10ns；Auto-Save 最终已勾选 |
| `assets/helium-regulator-open.png` | 氦气瓶重复左击后手轮/减压阀都偏转、低压表指示 |
| `assets/mfc3-flow-1.50.png` | MFC3 第三路显示 1.50，证明气路已通 |
| `assets/dc-voltage-after-drag.png` | 左键拖动 kilovolts 旋钮后显示/指针改变到非零工作读数 |
| `assets/aolis-kinetic-10of10.png` | 最终动力学采集：蓝底上明亮等离子体斑，状态栏 `10 of 10` |
| `assets/dc-hv-off-accepted.png` | 右键向左拖归零后 HV OFF 成功（红HV ON灭、绿HV OFF亮，无禁止提示） |
| `assets/pulse-output-power-off.png` | 高压脉冲发生器 OUTPUT ENABLE先关、POWER后关，全部LED暗 |
| `assets/shutdown-all-off.png` | 全流程结束后暗场：信号源/示波器/MFC等屏幕均暗，氦气阀复位，按钮仍“开灯”说明未再开灯 |

## 4. 如何保证本仓库的脱敏

- `.gitignore` 排除了 `*.png`（白名单仅允许 `iccd/assets`）、日志、state、浏览器数据库。
- 公开 assets 是人工挑选的窗口裁剪图；官方成绩两图经过裁剪/不透明遮挡。
- 仓库中未包含 Cookie、Local State、Login Data、用户配置、原始全屏录屏或账号密码。
- `NOTICE.md` 说明第三方资料版权；`docs/safety-privacy.md` 给出通用发布检查。

## 5. 读者自查清单

- [ ] 我的官方成绩页面显示100/100（官方系统数据，非本地修改）。
- [ ] 所有实验数据文件确实来自我本人本次操作。
- [ ] 截图脱敏后再分享。
- [ ] 若版本变化/分数不同，按 `06-troubleshooting.md` 及最新官方明细分析，不修改任何成绩文件。
