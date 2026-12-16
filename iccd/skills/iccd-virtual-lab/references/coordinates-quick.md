# ICCD 标定坐标速查

> **不是通用常量！** 实测环境：2560×1600桌面、DPI-aware提权输入、仿真主窗口 `(400,90) 1527×1110` 且 topmost。窗口被移动/缩放后屏幕坐标失效。优先动态 `GetWindowRect` + 窗口相对偏移，其次UIA名称/aid。独立仪器HWND每次可能不同，不要写死。

## 场景坐标（主窗口@400,90）

| 操作 | 屏幕坐标 |
|---|---|
| 折叠左侧「实验仪器」箭头 | 671,721 |
| 折叠底部「实验提示」箭头 | 1524,989 |
| 关灯按钮 | 1858,188 |
| 双击信号发生器 | 750,926 |
| 双击高压脉冲发生器 | 1015,1010 |
| 双击氦气瓶 | 560,950 |
| 双击流量控制显示仪 | 730,1030 |
| 双击示波器 | 980,935 |
| 双击直流电源 | 735,982 |
| 双击显示器打开AOLIS | 1275,928 |
| 主窗口真实X提交 | 1904,114（窗口相对1504,24） |

## 仪器窗口、相对坐标、屏幕坐标

| 仪器（窗口rect） | 控件 | 相对(rx,ry) | 标定屏幕 | 操作/反馈 |
|---|---|---|---:|---|
| 信号发生器 677,423,1206×682 | 电源摇杆 | 110,605 | 787,1028 | 左击toggle；蓝屏亮/暗 |
| 高压脉冲 677,448,1206×633 | POWER | 156,486 | 833,934 | GATED/POWER绿 |
| 同上 | OUTPUT ENABLE | 246,485 | 923,933 | OUTPUT ENABLED绿；关先此再POWER |
| 示波器 677,401,1206×726 | 电源左下 | 92,637 | 769,1038 | 屏亮/暗，橙待机 |
| MFC 677,518,1206×493 | 主电源红竖拨片 | 993,273 | 1670,792 | 四路亮0.00/暗 |
| 同上 | MFC3中间小圆阀控 | 645,310 | 1322,828 | 左击toggle；通流第三路1.50；关回0 |
| 直流 677,528,1206×472 | 主电源右摇杆 | 1011,274 | 1688,802 | 显示亮/暗；先HV ON被拒查示波器 |
| 同上 | kilovolts旋钮中心 | 565,267 | 1242,795 | **拖动**：左键→右+48px升；**右键→左-48px降**；约900ms分步；读数/指针必须改变 |
| 同上 | HV ON上红 | 768,252 | 1445,780 | 红亮/绿暗；电压未够/work? 按提示先处理 |
| 同上 | HV OFF下绿 | 767,289 | 1444,818 | 先降零；成功绿亮，红字会拒绝 |
| 氦气瓶 752,394,1056×741 | 气瓶阀右侧手轮 | ≈888,211 | 1640,605 | 重复左击开、重复右击关；看指针/旋钮 |
| 同上 | 减压阀金旋钮 | ≈388,506 | 1140,900 | 重复左击开、右击关；低压表偏转/回零 |
| AOLIS 569,233,1422×1063 | Acquisition菜单 | 118,52 | 687,285 | UIA或真实点击打开 |
| 同上 | Take Background父项悬停 | ≈231,233 | ≈800,466 | 等二级菜单出现 |
| 同上 | Photo-Cathode Off二级 | ≈531,269 | ≈1100,502 | 物理点击；成功=灰白噪声帧 |
| 同上 | 工具栏Take Signal绿点 | ≈153,103 | ≈722,336 | 真实单击；成功=彩色信号/10of10 |
| 退出对话框993,656,575×217 | 「是」 | 233,183 | 1226,839 | 提交；左按钮「是」蓝高亮/右「否」 |

## AOLIS 对话框相对/窗口

| 窗口 | rect（标定后） | 关键控件 |
|---|---|---|
| Setup Acquisition | 889,437,782×654 | UIA见下 |
| Data Type | 1107,413,347×702 | Radio `Coun`/`CBc`；OK aid OK |
| Auto Save | 1015,504,531×520 | `txtNetUploadDir`只读、`name`可写、按钮`...` aid Save、OK |
| 原生浏览文件夹 | 977,448,605×632 | 默认桌面高亮；确定屏约1328,1023；真实点击 |
| Batch Conversion | 896,527,768×474 | `Btn_source`,`btn_destination`,`Convent_to`,`Convent` |
| JPEG Configuation | 1074,658,413×213 | Color/Bit8、JPEGOK |

### UIA 名称/AutomationId

- 主菜单：Name `Acquisition` Click展开；子项 `Setup Acquisition` aid `setupacquisition` invoke；`Setup Date Type` aid `setupdatetype`；File `batchconversion`。
- Setup Acquisition：Combo `Am/Tr/Gm` 的 ListItems（Name）：`Real time`,`Kinetic series`,`Internal`,`External`,`Fire only`,`DDG on` → do select。
- Edit：`box_Ex_time`,`box_nia`,`box_nis`；CheckBox：`save_onoff`,`ch_Ioc`；Button：`setup_autosave`,`OK`。
- Setup Gater TabItem Name `Setup Gater` do select；Edit：`Gpd`(μs),`Gpw`(ns),`step`(ns)。
- Auto Save：Edit `name`写`iccd`；`txtNetUploadDir`只读；Button aid `Save`（name `...`）打开浏览文件夹。
- Data Type：Radio aid `CBc` do select；Button aid OK do invoke。
- Batch：Source按钮aid`Btn_source`，文件text `iccd`点屏幕/相对高亮，Destination aid`btn_destination`，ComboBox aid`Convent_to` ListItem JPEG，Button aid`Convent`（官方拼写）→JPEG配置Radio aid`Color`、Button aid`JPEGOK`。

## 拖动命令示例

通用 InputAgent `drag` 为左键；右键拖动用 `iccd/tools/iccd_click_seq.ps1`：

```powershell
# 请在标定主窗口后运行；脚本按标题定位直流电源窗口的实际rect
powershell -File .\iccd\tools\iccd_click_seq.ps1 -Title "直流电源" -Actions "DR,565,267,-48,0,900"
# D=左键拖动: 升压
powershell -File .\iccd\tools\iccd_click_seq.ps1 -Title "直流电源" -Actions "D,565,267,48,0,900"
# 单击/右键：L,rx,ry[,count] / R,rx,ry
```

动作字段 `D,rx,ry,dx,dy,durationMs`：从窗口相对(rx,ry)按住后分~30ms步移动dx,dy；`DR` 为右键拖动。完成后截图验证读数/指针；若提示过压立即停并用相反方向回降。
