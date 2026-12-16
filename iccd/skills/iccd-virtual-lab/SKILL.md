---
name: iccd-virtual-lab
description: 操作 Windows 桌面与浏览器完成「增强电荷耦合器件（ICCD）——利用ICCD对等离子体离化波进行时空分辨实验」安徽科大奥锐/USTCORi虚拟仿真，争取官方100分。适用于 ICCD 实验操作、满分攻略、排查硬件开关/调压旋钮/背景采集/数据转换/关机/评分问题。实测官方100/100。建议同时加载通用 ustcori-virtual-lab。
---

# ICCD 虚拟仿真实验（满分实测）

**官方实测：100/100，14项全部通过（2026-12-15）。** 本 Skill 是具体实验操作知识；通用输入脚本见仓库 `scripts/win32`，通用方法见 `ustcori-virtual-lab` Skill。

> 本 Skill 可独立安装；克隆仓库时另有完整长文：[总入口](../../README.md)、[全流程](../../docs/03-full-runbook.md)、[满分攻略](../../docs/05-perfect-score.md)、[坐标表](../../docs/04-controls-and-coordinates.md)、[排错](../../docs/06-troubleshooting.md)。若安装到其他位置，以 `references/` 下速查卡为准。

## 及格线→满分必须记住

1. **先关灯，保持到交卷。** 关闭场景右上「关灯」，按钮变「开灯」、场景暗。实时 Take Signal 也算“采集过程”，不能先开灯拍实时再关灯做动力学，否则丢第13项10分。参数定稿后若再改设置/开关灯会作废背景。
2. **硬件顺序是强制的，不是建议。**
   - 开机：信号发生器 → 高压脉冲发生器（POWER→OUTPUT ENABLE）→ 氦气瓶（气瓶阀→减压阀）→ 流量显示仪（主电源→MFC3阀控）→ 示波器 → 直流电源（主电源→左键拖旋钮升压→HV ON）。
   - 关机：直流电源（右键拖旋钮降压到0→HV OFF→主电源）→ 氦气瓶（右击减压阀→右击气瓶阀）→ 示波器 → 信号发生器 → 高压脉冲（OUTPUT ENABLE→POWER）→ 流量显示仪（MFC3阀→主电源）。
   - 被拒的红字说明动作没生效；先读提示解决前置，不要带病继续。
3. **氦气瓶/减压阀不是点一下**：手轮与减压旋钮需**重复左击**逐步打开（首次可能只激活，本次约12/14次达到饱和）；关闭重复右击（减压约6次、气瓶8–12次）到指针回零。低压表/高压表偏转、后续 MFC3=1.50 是成功证据。减压阀报“请先打开气瓶阀”=气瓶阀未开到位。
4. **直流电源的 kilovolts 调压旋钮必须按住拖动**，普通单击/右键单击完全不变读数（实测像素哈希相同）。
   - 开机用**左键按住从旋钮中心向右缓慢拖约48px**（本次窗口 rect677,528时中心屏幕约1242,795，至1290,795，分18–30步约1s）；等读数/指针真的改变到工作电压，再点 HV ON。
   - 关机用**右键按住从中心向左缓慢拖约48px**（至1194,795，约1s），读数回到初始零；再点 HV OFF。
   - HV OFF 出现“请先将电压降为0，再关闭输出开关”=还没到零，继续按读数用正确方向降；出现“电压过大，注意保护仪器!”=方向/幅度过升，停止并用相反方向降回。
5. **MFC3 必须在实验过程中显示1.50（10分）。** 只开MFC主电源四路红0.00不够；氦气两阀开到位后点第三路中间小圆“阀控”（不是调零小灯/不是设定大旋钮），第三路显示 `1.50`。关机先点阀控再点主电源；若提示“请先关闭阀门开关，再关闭电源开关”=阀逻辑状态仍开，继续正确点阀控，直到电源关闭被接受且四路全暗。
6. **其他设备**：信号发生器电源后小屏蓝亮；高压脉冲POWER→GATED/POWER亮，OUTPUT ENABLE→OUTPUT ENABLED亮；示波器电源后黑底网格/迹线亮；直流主电源后两排黄显示亮、HV ON红亮。再点一次各自开关可关闭；看读数/灯色确认，不凭点击数。
7. **AOLIS 软件流程**：
   - 双击场景显示器打开 `Andor AOLIS for Time Resolved：ICCD-…`。
   - 实时：Acquisition→Setup Acquisition→`Real time`、`Internal`、`Fire only`、Exposure `0.100`→OK。
   - 减背景/数据类型：Acquisition→Take Background→**Photo-Cathode Off**（物理菜单最稳）→等灰白噪声帧；Acquisition→Setup Date Type→`Counts[Bg corrected]`（Radio aid `CBc`）→OK；工具栏**绿色圆点**Take Signal→应看到彩色等离子体条。
   - 动力学：重开 Setup Acquisition→`Kinetic series`、`External`、`DDG on`；Exposure `0.1`、accumulation `2`、series `10`；切 Setup Gater 页（UIA `select`）→勾 `Integrate on chip?`（ch_Ioc）、Gate pulse delay `10`(μs)、width `10`(ns)、Step `10`(ns)；勾 Auto-Save→Setup...→Stem name `iccd`→Location点`...`选桌面确定→OK；回Setup Acquisition核AutoSave勾选→OK。
   - **再次重拍背景**（打开Setup Acquisition已作废旧的）→Photo-Cathode Off→灰噪声→Setup Date Type 再选 `CBc`→OK→绿点Take Signal→等状态栏`10 of 10`、出现亮等离子体斑。
   - 转换：File→Batch Conversion→Source`...`桌面确定→单击列表`iccd`高亮蓝→Destination`...`桌面确定→Convert To选`JPEG`→点`Convert`(AutomationId`Convent`)→JPEG配置选`Color`→OK；桌面生成1.jpg…10.jpg(RGB)。`iccd.sif`在仿真里可能0字节不要管，不是失败。
8. **交卷**：真正鼠标点主窗口右上X→弹「退出选项/是否确定退出仿真实验系统?」→点`是`。等同步→官方成绩查看查看ICCD行→查看实验数据逐项。不要用停进程代替；以官方明细为准。

## AOLIS/UIA 操作要点

- 窗口标题 `Andor AOLIS for Time Resolved：ICCD-…`；主窗标题 `利用ICCD对等离子体离化波进行时空分辨`。
- 主菜单是自绘的：`act name="Acquisition" type="MenuItem" do="click"` 展开，再 `act name="Setup Acquisition" type="MenuItem" do="invoke"`。
- 对话框控件用 UIA：ComboBox用ListItem `select`；数值框 `sset ... aid=box_Ex_time/box_nia/box_nis/Gpd/Gpw/step text=...`；CheckBox `aid=ch_Ioc/save_onoff do=toggle`；Radio `aid=CBc do=select`；OK `aid=OK do=invoke`。
- 切换 Acquisition mode 会清空依赖项/使能状态：按模式→Trigger→Gate→timings 顺序设；实时模式Internal/Fire only启用；动力学模式External/DDG on启用。
- 物理二级菜单坐标（主窗口实跑）：Acquisition菜单约(687,285)→悬停Take Background约(800,466)→Photo-Cathode Off约(1100,502)。UIA对二级背景invoke有时返回ok但实际没新背景；**以画面变成灰白随机噪声为成功标准**。物理点最稳。
- Take Signal菜单项是灰的，不表示不能采集；用**工具栏绿色圆点**（窗口内约相对153,103/标定屏幕722,336）真实单击。
- UIA `act` 搜当前绑定进程的可见顶层窗；指定过子hwnd关闭后可能旧句柄失效，下一条带 `"hwnd":<AOLIS main>` 复位。每次重开对话框拿新 hwnd。

## 关键坐标/窗口（参考，需按你屏幕校准）

实测环境：桌面2560×1600、脚本DPIAware、仿真主窗口置顶在 `(400,90) 1527×1110`。仪器视图是独立窗口，新会话句柄不同。以下屏幕坐标为参考；精确表见 `references/coordinates-quick.md` 或仓库 `iccd/docs/04-controls-and-coordinates.md`。

| 对象/动作 | 标定屏幕位置 | 窗口相对/反馈 |
|---|---|---|
| 折叠左仪器栏/底部提示 | (671,721)/(1524,989) | 露出全部仪器 |
| 关灯 | (1858,188) | 变蓝「开灯」 |
| 信号发生器双击/电源 | (750,926)/(787,1028) | 蓝屏亮 |
| 高压脉冲双击/POWER/OUTPUT ENABLE | (1015,1010)/(833,934)/(923,933) | GATED/POWER→OUTPUT ENABLED绿 |
| 氦气瓶双击/气瓶阀/减压阀 | (560,950)/(1640,605)/(1140,900) | 左击重复开、右击重复关 |
| MFC双击/主电源/MFC3阀控 | (730,1030)/(1670,792)/(1322,828) | 四路亮0→第三路1.50；关先阀后电源全暗 |
| 示波器双击/电源 | (980,935)/(769,1038) | 屏亮/暗 |
| 直流双击/主电源/kilovolts旋钮/HV ON/HV OFF | (735,982)/(1688,802)/(1242,795)/(1445,780)/(1444,818) | 拖动旋钮才变；HV ON红亮→OFF绿亮 |
| 场景显示器双击/AOLIS工具栏绿点 | (1275,928)/(722,336) | 打开AOLIS/TakeSignal |
| 主窗口提交X/弹窗「是」 | (1904,114)/(1226,839) | 出现退出选项/提交 |

## 评分表速查（100分）

| # | 项目 | 分 | 拿满关键 |
|---:|---|---:|---|
|1|实时模式设置|10|Real time/Internal/Fire only；0.1；实时Take Signal|
|2|打开各设备电源|10|六台按顺序真正上电；直流先拖旋钮升压后HV ON|
|3|动力学CCD参数|10|Kinetic series/External/DDG on；0.1/2/10；OK|
|4|Gater|5|Integrate on chip勾；delay10μs/width10ns/step10ns；OK|
|5|Auto-Save|5|勾；stem `iccd`；Location只读要用`...`选桌面；回点两层OK|
|6|减背景/背景|5|最终定稿后Take Background→Photo-Cathode Off 真出噪声帧|
|7|Counts[Bg corrected]|5|Setup Date Type→CBc→蓝点确认→OK（与6官方同名但独立给分）|
|8|动力学Take Signal|5|工具栏绿点；等到10 of 10与亮斑|
|9|转换界面找文件|5|Batch Conversion→Source桌面→选中`iccd`蓝高亮|
|10|格式与目录|5|Destination桌面；Convert To JPEG|
|11|Convert+Color|5|Convert→选Color→OK；桌面生成彩色jpg|
|12|关闭所有仪器|10|按逆序/指导顺序全部关；直流先右键左拖归零→HV OFF→电源；MFC先阀后电源；最终全暗|
|13|采集时关灯|10|最早关，实时+动力学所有采集均暗场|
|14|MFC3流量1.50|10|气阀到位、MFC上电、点第三路阀控，显示1.50|

## 扣分定位/红色提示

| 提示/症状 | 根因/处理 |
|---|---|
| “请先打开示波器” | 直流HV ON之前示波器没真正开；先开示波器屏亮再点HV ON |
| “请先打开气瓶阀” | 气瓶阀未重复左击开到位；再开减压阀 |
| “请先将电压降为0，再关闭输出开关” | kilovolts未归零；右键按住向左慢拖到读数0，再HV OFF |
| “电压过大，注意保护仪器!” | 旋钮拖错方向/过冲；停止并用反向拖动降回，观察读数 |
| “请先关闭氦气瓶，再关闭示波器” | 氦气瓶还没完全关：右击减压阀回零、右击气瓶阀回零后重试示波器 |
| “请先关闭阀门开关，再关闭电源开关” | MFC3阀逻辑仍开；正确左击第三路阀控直到主电源关闭被接受 |
| “请先减背景”/背景旧信号没变噪声 | 改参数/重开Setup Acquisition/开关灯作废背景或菜单invoke没实际触发；定稿→OK→暗场→物理点Photo-Cathode Off直至新灰噪声→CBc→立即绿点Take Signal |
| Tab点了还是旧内容/控件找不到 | 新对话框首次click被吞；Tab用`do=select`；值填完最终要OK |
| 官方总分80，仅第2/12失分 | 旧上限结论错误：不是不能自动开氦瓶。按本Skill严格顺序+拖动旋钮升压/归零后二轮实测100 |
| 看似全暗仍第12丢分 | 关闭事件可能被拒后仍“看起来黑”；逐台确认HV OFF被接受、两阀回零、MFC先阀后源、全部屏幕暗、官方明细完成 |

## 证据与底线

- 官方实测成绩明细截图在仓库 `iccd/assets/score-100-*.redacted.png`（已脱敏）。
- 仅本人授权账号、正常界面操作；不伪造/修改成绩，不公开个人信息与Cookie。详细复盘见 `../../docs/07-from-80-to-100.md`。
- 速查参考：`references/score-checklist.md`、`references/coordinates-quick.md`、`references/prompt-triage.md`。
