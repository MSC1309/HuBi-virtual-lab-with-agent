# InputAgent 命令速查

所有 JSON 经 `scripts\win32\Invoke-Agent.ps1 -Json '<json>'` 发送。`sx/sy` 为**屏幕物理像素**。窗口句柄默认是 Start-Agent 绑定的 Main；很多命令可带 `"hwnd":<整数>` 重绑到可见子窗口。推荐用 `Get-Process Main`/`allwins` 查当前句柄，不硬编码。

## 观察与窗口

| op | 示例/参数 | 说明 |
|---|---|---|
| `cursor` | `{"op":"cursor"}` | 返回当前指针屏幕坐标 |
| `rect` | `{"op":"rect"}` | 当前绑定窗口 outer rect / client origin |
| `allwins` | `{"op":"allwins"}` | 枚举所有顶层窗口（含其他程序；发布日志前要筛掉个人信息） |
| `at` | `{"op":"at","sx":700,"sy":500}` | 某屏幕点命中的 HWND/类/根窗口/前景窗口 |
| `resize` | `{"op":"resize","x":400,"y":90,"w":1527,"h":1110}` | SetWindowPos 主窗口 |
| `top` / `untop` | `{"op":"top"}` | 置顶/取消置顶当前绑定窗口 |
| `grab` | `{"op":"grab","path":"C:/.../raw.png"}` | 提权 CopyFromScreen 抓全屏（最可靠） |
| `shot` | `{"op":"shot","path":"C:/.../main.png"}` | PrintWindow 当前窗口（子窗口/叠加层可能缺） |
| `sdump` | `{"op":"sdump","hwnd":12345}` | 单窗口 UIA 树（只列有 Name/AutomationId 的控件） |
| `find` | `{"op":"find","name":"OK","type":"Button"}` | 跨可见窗口按条件找元素 |
| `childs` | `{"op":"childs","hwnd":12345}` | 原生 Win32 子窗口（按钮 Edit 等） |

## 真实鼠标

| op | 参数 | 说明 |
|---|---|---|
| `riclick` | `{"op":"riclick","sx":700,"sy":500,"n":1}` | 真实左键单击；`n:2` 发两次点击（工具 double-click） |
| `rirclick` | `{"op":"rirclick","sx":700,"sy":500}` | 真实右键单击 |
| `rimove` | `{"op":"rimove","sx":700,"sy":500}` | 仅移动鼠标悬停（菜单展开） |
| `wheel` | `{"op":"wheel","sx":...,"sy":...,"n":1,"dir":"down","up"}` | 鼠标滚轮一格（WPF 下拉可选下一项） |
| `drag` | `{"op":"drag","x1":...,"y1":...,"x2":...,"y2":...,"steps":18}` | 真实左键按住拖动，分步移动后释放。用于旋钮/滑块等 |
| `draghold` + `mouseup` | `{"op":"draghold","x1":..,"y1":..,"x2":..,"y2":..,"steps":18}` 然后 `{"op":"mouseup"}` | 按住不放，适合需要分段观察/复杂拖动 |
| `hold`/原生脚本 | — | 更多自定义拖拽（右键拖动等）可参考 `iccd/tools/iccd_click_seq.ps1` |

> 真实鼠标命令不保证跨会话持久；任何脚本异常时都应确认鼠标键已释放（`mouseup`）。

## UIA 动作：`act`

```json
{"op":"act","name":"Setup Acquisition","type":"MenuItem","do":"invoke"}
{"op":"act","name":"Real time","type":"ListItem","do":"select"}
{"op":"act","aid":"save_onoff","do":"toggle"}
{"op":"act","aid":"OK","do":"invoke"}
{"op":"act","aid":"box_Ex_time","do":"get"}
{"op":"act","name":"Acquisition","type":"MenuItem","do":"click"}
```

- `type`：ControlType 名，如 `Button` `MenuItem` `ListItem` `TabItem` `CheckBox` `RadioButton` `Edit` `TabItem`；可省。
- `do`：`click` 真实左键/鼠标点击（自绘菜单用）；`invoke` 调 UIA InvokePattern；`select` SelectionItem；`toggle` Toggle；`get` 读 ValuePattern；`state` 看状态。
- `name`：精确匹配，`*` 结尾通配前缀，`/正则` 匹配 Name。`en:true` 只匹配 enabled。
- `nth`：第几个匹配，默认0。
- `aid`：AutomationId，WPF 推荐优先 aid。
- **重要**：`act` 搜的是当前绑定 HWND 所属进程的可见顶层窗口；若刚关闭过一个指定 `hwnd` 的子窗口，旧的全局 `Hwnd` 可能失效，下一条带 `"hwnd":<main>` 复位。

## 数值写入：`sset`

```json
{"op":"sset","hwnd":13568898,"aid":"box_Ex_time","text":"0.1"}
{"op":"sset","hwnd":13568898,"aid":"name","text":"iccd"}
```

仅对有 ValuePattern 且非只读的 Edit 有效。写入后仍要 `get` 或截图确认。触发绑定可能需要按 Tab/点击别处再点 OK；如没生效尝试真实键盘输入。

## 其它实用操作

- `key`：`{"op":"key","text":"{ENTER}"}` 发 SendKeys 到当前焦点窗口（不要对不确定焦点使用）。
- `fillcell`：点击+可选Ctrl+A+输入文字，适合普通输入框。
- `settxt`：WM_SETTEXT 原生 Edit（对 WPF 无效）。
- `postclick/postdbl/sclick/sdbl/smove/rmouse/raw`：消息注入实验性操作，本类 WPF 一般不工作，仅留作兼容。
- `wclass`：窗口类名/样式；`wins`：当前进程顶层窗口。
- `exit`/`quit`：结束执行器。

状态文件默认在 `%LOCALAPPDATA%\USTCORILabAgent`。发送者 `Invoke-Agent.ps1` 通过自增 id 与执行器串行握手；超时后先查界面/日志再决定是否重发非幂等命令。
