# 04 控件地图、参数与坐标速查

## 0. 坐标可信度说明

- 下列屏幕坐标在本次环境实测：Windows 11，桌面2560×1600，Edge放大90%，客户端DPI缩放后主窗口固定 `(400,90) 1527×1110`，使用提权且 DPI-aware 的执行器。
- **UI/版本/屏幕缩放不同会改变坐标**。每个新会话以第一张截图和 `GetWindowRect` 为准。绝对坐标只应作为“当前布局的标签”；相对偏移/UIA 名称更可迁移。
- 窗口被用户或其他程序挪动后所有屏幕坐标作废，重新读取实际矩形。可用 `04` 表中相对坐标配合实际 rect.Left/Top。

## 1. 场景/窗口索引

| 对象 | 如何打开/标题 | 实测窗口 rect（屏幕 x,y,w,h） | 大小 |
|---|---|---|---:|
| 仿真主窗口 | 进程 `Main` 主 HWND；标题「利用ICCD对等离子体离化波进行时空分辨」 | `400,90,1527,1110`（标定后） | 1527×1110 |
| 信号发生器 | 双击场景屏幕约 `(750,926)` | `677,423,1206,682` | 1206×682 |
| 高压脉冲发生器 | 双击场景约 `(1015,1010)` | `677,448,1206,633` | 1206×633 |
| 氦气瓶 | 双击场景约 `(560,950)` | `752,394,1056,741` | 1056×741 |
| 流量控制显示仪 | 双击场景约 `(730,1030)` | `677,518,1206,493` | 1206×493 |
| 示波器 | 双击场景约 `(980,935)` | `677,401,1206,726` | 1206×726 |
| 直流电源 | 双击场景约 `(735,982)` | `677,528,1206,472` | 1206×472 |
| AOLIS 主窗口 | 双击场景计算机显示器约 `(1275,928)`；标题 `Andor AOLIS for Time Resolved：ICCD-3627` | `569,233,1422,1063` | 1422×1063 |
| Setup Acquisition | AOLIS：Acquisition→Setup Acquisition | `889,437,782,654` | 782×654 |
| Data Type | AOLIS：Acquisition→Setup Date Type | `1107,413,347,702` | 347×702 |
| Auto Save | Setup Acquisition 内 Auto-Save Setup... | `1015,504,531,520` | 531×520 |
| Batch Conversion | AOLIS：File→Batch Conversion | `896,527,768,474` | 768×474 |
| JPEG Configuation | Batch Conversion点Convert（官方拼写） | `1074,658,413,213` | 413×213 |
| 退出选项对话框 | 主窗口 X 点击后 title `ShowMessageBox` | `993,656,575,217` | 575×217 |

> 独立仪器 HWND 每次打开可能不同；不要写死句柄。只把它作为当前进程可见顶层窗口动态查找。AOLIS 是一个自绘软件窗口，其对话框是同一进程的独立顶层 WPF 窗口。

## 2. 主场景

| 动作 | 屏幕坐标（标定400,90） | 说明/成功标准 |
|---|---|---|
| 折叠实验仪器侧栏 | `(671,721)` | 左侧仅剩标题条，露出氦气瓶/信号源 |
| 折叠实验提示栏 | `(1524,989)` | 底部白色提示收起；实验状态右下可保持 |
| 关灯/开灯按钮 | `(1858,188)` | 点后按钮显示“开灯”，场景暗；全程只开这一次 |
| 打开信号发生器 | `(750,926)` 双击 | 出现信号发生器窗口 |
| 打开高压脉冲发生器 | `(1015,1010)` 双击 | 出现高压脉冲窗口 |
| 打开氦气瓶 | `(560,950)` 双击 | 出现氦气瓶窗口 |
| 打开流量控制显示仪 | `(730,1030)` 双击 | 出现黑色四路面板 |
| 打开示波器 | `(980,935)` 双击 | 出现示波器窗口 |
| 打开直流电源 | `(735,982)` 双击 | 出现橄榄色/数显电源窗口 |
| 打开AOLIS | `(1275,928)` 双击 | 出现 AOLIS 软件窗口，监视器显示AOLIS界面 |
| 点击主窗口右上X提交 | `(1904,114)` /相对主 `(1504,24)` | 出现“退出选项”不是直接退出 |
| 退出对话框点「是」 | `(1226,839)` /相对对话框 `(233,183)` | 确认提交退出；点「否」取消 |

> 小技巧：右上方关灯按钮在窗内相对 `(1458,98)`；主窗口 X 的精确位置用当前截图确认。旧笔记中的许多绝对坐标来自不同DPI/不同窗口尺寸，本次表才是实测标定。

## 3. 各仪器大视图控件（窗口相对坐标）

| 仪器 | 控件 | 相对窗口 `(rx,ry)` | 标定屏幕坐标 | 操作/反馈 |
|---|---|---|---:|---|
| 信号发生器 | 电源摇杆 | `(110,605)` | `(787,1028)` | 左击ON/OFF；ON蓝屏亮，OFF暗 |
| 高压脉冲 | POWER | `(156,486)` | `(833,934)` | 左击→GATED、POWER绿色；断电后全暗 |
| 高压脉冲 | OUTPUT ENABLE | `(246,485)` | `(923,933)` | ON：OUTPUT ENABLED亮绿；关时先点它再点POWER |
| 示波器 | 电源按钮（左下橙/绿） | `(92,637)` | `(769,1038)` | ON：黑底网格亮；OFF：屏幕暗、橙指示灯 |
| 流量控制显示仪 | 主电源红色竖拨片 | `(993,273)` | `(1670,792)` | ON四路红0.00；OFF四路全暗；若阀未关会拒绝并红字 |
| 流量控制显示仪 | MFC3 阀控 (第三路中间小圆) | `(645,310)` | `(1322,828)` | 左击切换开/关；通流后第三路显示1.50；关回0.00；不要点成大旋钮“设定” |
| 直流电源 | 主电源黑色摇杆（右侧） | `(1011,274)` | `(1688,802)` | ON两排黄显示亮；OFF暗。若先HV ON被拒先查示波器 |
| 直流电源 | kilovolts电压调节旋钮 | 中心`(565,267)`（半径约25px） | `(1242,795)` | **按住拖动**才变。左键右拖升压；右键左拖降压归零。单击/普通右击无效 |
| 直流电源 | HV ON按钮（上方红） | `(768,252)` | `(1445,780)` | 左击有效后红色亮、下方绿色暗；无报错 |
| 直流电源 | HV OFF按钮（下方绿） | `(767,289)` | `(1444,818)` | 电压必须为0否则红字“请先将电压降为0…”；成功底绿亮顶红灭 |
| 氦气瓶 | 气瓶阀手轮（右侧灰色多瓣） | 约`(888,211)` | `(1640,605)` | **重复左击**开（逐步旋转到指针偏转）；关闭**重复右击**直到回零 |
| 氦气瓶 | 减压阀金色旋钮（大表盘中心） | 约`(388,506)` | `(1140,900)` | **重复左击**开；关闭**重复右击**低压表回零；先关减压阀再关气瓶阀 |

### 拖拽怎么发

通用 InputAgent 的 `drag` 是左键拖动。降回零用的是**右键拖动**；可用本实验包 `iccd/tools/iccd_click_seq.ps1`：

```powershell
# 把仿真主窗口放回400,90后（脚本会按直流电源窗口标题定位它的实际位置）
# 右键按住从旋钮中心向左拖48px，900ms
powershell -File .\iccd\tools\iccd_click_seq.ps1 -Title "直流电源" -Actions "DR,565,267,-48,0,900"
```

`D,565,267,48,0,900` 为左键向右拖。脚本还支持 `L,rx,ry[,count,delay]` 真实点击、普通 `R` 右键；仅作为经本次实跑使用的辅助工具，换版本请先小步试看读数。**不要一次拖非常大**，出现电压过大保护提示时应停并降回。

### 氦气瓶读取指针

- 高量程表在右上大表盘（Psi / MPa 刻度），低量程表在左侧小表盘（MPa）。
- 新会话/开阀前后以手轮实际旋转和指针偏转为准；每点一次手轮/旋钮仅一小步，第一次可能只激活窗口。重复左击到不再变化并偏转即可；关闭重复右击到低/高压表回零。
- 最直观的气路验证不是猜指针，而是 **MFC3 = 1.50**；若打不开减压阀会弹“请先打开气瓶阀”，说明气瓶阀还没开到位。

## 4. AOLIS 主窗口控件与 UIA

主窗口 hwnd 每次启动 AOLIS不同。UIA `act` 使用名称优先，不要硬编码 AutomationId 以外的句柄。

| 元素 | 名称 / AutomationId | 实测位置/用法 |
|---|---|---|
| 菜单栏 | MenuItems: File, Acquisition, Calibrate, Command, Hardware, Window, Help | 用 `act name=Acquisition type=MenuItem do=click` 展开 |
| File→Batch Conversion | name `Batch Conversion`，aid `batchconversion` | 展开 File 后 `do=invoke` |
| Acquisition→Setup Acquisition | aid `setupacquisition` | 展开后 invoke，打开模态窗口 |
| Acquisition→Setup Date Type | aid `setupdatetype`（注意 Date） | 打开 Data Type 窗口 |
| Acquisition→Take Background | 父菜单（实际可用物理鼠标或ExpandCollapse） | 悬停出二级；只取 enabled 的第一个 |
| 二级 Photo-Cathode Off | name `Photo-Cathode Off`，aid `take_photo_off` | 实测物理点击最稳：(主窗口屏幕) Acquisition `(687,285)` → 悬停`(800,466)` → 点子项`(1100,502)` |
| Photo-Cathode On | 同菜单；通常 disabled/灰 | 背景用Off；不要点On |
| Take Signal | 菜单项长期灰/disabled | **用工具栏绿色圆点真实单击**（主窗口相对约`(153,103)`→屏幕`(722,336)`） |
| 工具条其它图标 | UIA images `lv0/hong2/lv2/hong1`等 | 仅用于定位绿色点；不必依赖名字 |
| 真实图像区 | Image aid `Real` | 截图核验噪声背景/信号/状态栏 |

主窗口屏幕四角: rect `(569,233)`；菜单栏 y≈285；工具栏绿点 y≈336。AOLIS置顶与主窗口共存，点击前确认 AOLIS 在上层可见；如被挪动读实际rect或调用 UIA 不需要坐标。

## 5. Setup Acquisition 对话框控件

实际 hwnd 每次打开会变；通过 `allwins` 找 title `Setup Acquisition` 的可见窗口取 hwnd。`sdump hwnd` 可看 enabled/当前值；有些只读/隐藏Tab项目在UIA树里暂时 en=False，不代表失去。

| 分组 | 显示名 | AutomationId | 本次实时模式 | 本次动力学模式 |
|---|---|---|---|---|
| 下拉 | Acquisition mode | `Am` → ListItem aid `Real_time` / `Kinetic_series`（Name: Real time / Kinetic series） | Real time | Kinetic series |
| 下拉 | Trigger | `Tr` → `Internal` / `External` | Internal | External |
| 下拉 | Gate mode | `Gm` → `Fire_only` / `DDG_on` | Fire only（Name: Fire only） | DDG on |
| CCD timings | Exposure time (secs) | Edit `box_Ex_time` | 0.100（默认即可） | 0.1 |
| CCD timings | Accumulate frame rate(Hz) | `box_fr`只读/禁用 | — | 自动 |
| CCD timings | Number in accumulation | Edit `box_nia` | 空（实时模式不需要） | 2 |
| CCD timings | Kinetic frame rate(Hz) | `box_kfr`只读 | — | 自动 |
| CCD timings | Number in series | Edit `box_nis` | 空 | 10 |
| CCD参数 | Fast External Mode? | `check_fem`（只读/自动） | — | 实测自动勾选灰色，无需操作 |
| Auto-Save | On/Off checkbox | `save_onoff` | 不勾（实时模式禁用） | **勾选 On** |
| Auto-Save | Setup... | `setup_autosave` | 禁用 | 点击打开 Auto Save |
| Setup Gater | Integrate on chip? | `ch_Ioc` | — | **勾选 On** |
| Setup Gater | Gate pulse delay（单位uS） | Edit `Gpd` | — | 10 |
| Setup Gater | Gate pulse width（单位nS） | Edit `Gpw` | — | 10 |
| Setup Gater | Output A delay | 默认0 nS只读/无需 | — | 0 |
| Setup Gater | Gate step→Step（单位nS） | Edit `step` | — | 10 |
| 确认 | OK / Cancel | aid/name `OK` / `Cancel` | 最后点OK才生效；Cancel放弃修改 | 最后点OK |
| 运行时长 | `Duration of acquisition is …secs` | Text aid `Doai` | — | 显示411.000 secs（模拟，不用等待真实分钟；以进度10/10为准） |

小贴士：`Setup CCD`/`Setup Gater`是 TabItem。选择 Gater 用 `act name="Setup Gater" type=TabItem do=select`；只做一次真实 click 曾被吞，随后 dump 仍看到 Setup CCD 控件。切换 Acquisition mode 后其它下拉可能被清空/禁用，按上表从模式→触发→门控顺序重设。

## 6. Data Type（数据类型）

- 标题 `Data Type`；root 有 RadioButton aid `Coun`（Counts）、`CBc`（Counts[Bg corrected]）等等。
- 选 `CBc`：`act aid="CBc" do="select"`；**截图核对第二项单选圈蓝点**。
- 点 OK（aid `OK`）关闭。官方明细两条名字一样但都与这一整套背景/CBc流程相关，两项都成功过。
- 选错/不选可能只丢第7项5分或影响后续信号。

## 7. Auto Save 对话框

| 项 | AutomationId/Name | 说明 |
|---|---|---|
| Location | Edit `txtNetUploadDir` | 只读；Value.SetValue抛“值为只读”。必须点 `...` 选择文件夹 |
| `...` 浏览 | Button name `...`，AutomationId `Save` | 打开原生「浏览文件夹」；默认“桌面”高亮，点“确定”后返回 |
| Stem name | Edit `name` | 写 `iccd`；右侧自动 `.sif` |
| Auto-Increment | 默认勾选On，Start Value16 | 实测最终输出 `iccd.sif`，不用改这个默认项；只按策略保留 |
| OK/Cancel | Button `OK` / `Cancel` | 先关AutoSave，再回Setup Acquisition点OK |

注意 `act aid=OK` 可能在多个可见窗口都有 OK；用 hwnd/枚举顺序或物理点击确认关闭的是哪个窗口。本次 AutoSave 在 z-order 上方、`act` 先找到它；最稳可点其 OK 屏幕相对 `(170,481)`。原生浏览文件夹在本次 `(977,448,605×632)`，确定约`(1328,1023)`；换布局时重新截图。

## 8. Batch Conversion 控件

| 控件 | AutomationId / name | 本次屏幕/相对 | 说明 |
|---|---|---|---|
| Source `...` | Button aid `Btn_source` | rect右下源选择 | 打开文件夹选择器，选桌面 |
| Source列表文件 | Text name `iccd`，aid `name1` | 行约屏幕 `(952,713)`/相对窗口 `(56,186)` | 单击选中成蓝底（不选Convert灰） |
| Destination `...` | Button aid `btn_destination` | | 打开选择器，选桌面 |
| Convert To | ComboBox aid `Convent_to`，ListItem `JPEG` | | 选JPEG |
| Convert 按钮 | aid `Convent`（官方拼写） | 屏幕矩形相对 | 选好文件和格式后enabled；invoke/点击打开JPEG窗口 |
| Close | aid `Close` | | 取消关闭 |

JPEG Configuation：RadioButton `bit8`（8-bit Grey）与 `Color`；选 `Color`，`OK` aid `JPEGOK`；`Cancel` aid `JPEGCancel`。成功后 Batch 与 JPEG 窗口自动关闭并生成桌面图。

## 9. 官方成绩页（发布前只看脱敏）

成绩查看主表行ICCD；操作列「查看详细」「查看数据」。弹窗为动态加载，等“正在请求数据请稍等...”消失再读。两项同名减背景分和第14项是否都能在最底部的文本里核对。证据截图在 `../assets/score-100-*.redacted.png`。

## 10. 截图索引（assets）

| 文件 | 内容 |
|---|---|
| `score-100-history.redacted.png` | 官方成绩查看：ICCD行100（个人信息已遮挡） |
| `score-100-itemized.redacted.png` | 官方查看实验数据：总分100本题100 |
| `aolis-realtime-signal.png` | 实时Take Signal成功后的等离子体信号 |
| `aolis-kinetic-10of10.png` | 动力学最终采集：信号与10 of 10 |
| `setup-realtime.png` | 实时模式参数 Real time/Internal/Fire only/0.100 |
| `setup-ccd-kinetic.png` | 动力学CCD timings参数（后续AutoSave还被勾） |
| `setup-gater-autosave.png` | Gater 10μs/10ns/10ns + Auto-Save勾选 |
| `mfc3-flow-1.50.png` | MFC3读数1.50 |
| `dc-voltage-after-drag.png` | 拖动DC电压旋钮后读数变化/指针 |
| `dc-hv-off-accepted.png` | 电压降零后HV OFF被接受（红灭/绿亮，无红字） |
| `pulse-output-power-off.png` | 脉冲发生器先禁输出再断电源后全灯灭 |
| `helium-regulator-open.png` | 打开到位后的氦气瓶高/低压表与阀门姿态 |
| `shutdown-all-off.png` | 关机后暗场景、各显示屏熄灭 |
