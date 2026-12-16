# scripts/ — 通用 Windows 仿真自动化脚本

本目录只含文本脚本（PowerShell / P/Invoke），没有编译产物或第三方可执行文件。

## 文件

| 文件 | 运行身份 | 作用 |
|---|---|---|
| `win32/InputAgent.ps1` | 管理员 | 常驻执行器。轮询 `%LOCALAPPDATA%\USTCORILabAgent\cmd.json`，对目标 PID 的可见顶层窗口执行真实鼠标、UIA、截图等命令；结果写 `res.json`。 |
| `win32/Start-Agent.ps1` | 普通/管理员均可 | 自动请求 UAC；绑定指定进程（默认 `Main`）可见主窗口并重启执行器。 |
| `win32/Invoke-Agent.ps1` | 普通 | 发送一条 JSON 命令并等待返回的消息（超时默认25s）。 |
| `win32/Stop-Agent.ps1` | 普通/管理员 | 结束 `InputAgent.ps1` 后台实例。 |

运行时目录可用 `-StateDir` 统一修改；默认在 `%LOCALAPPDATA%\USTCORILabAgent`。不要把 `cmd.json/res.json/log` 提交到仓库。

## 依赖

- Windows 内置 Windows PowerShell 5.1；
- .NET Framework 自带程序集 `UIAutomationClient`、`UIAutomationTypes`、`System.Drawing`/`System.Windows.Forms`；
- 提权（由 UAC 弹窗授权，脚本不绕过）。

## 最小验证

```powershell
# 先正常启动仿真，使进程 Main 有可见主窗口；然后：
.\win32\Start-Agent.ps1 -ProcessName Main
.\win32\Invoke-Agent.ps1 -Json '{"op":"rect"}'
.\win32\Invoke-Agent.ps1 -Json '{"op":"cursor"}'
.\win32\Stop-Agent.ps1
```

预期 `rect` 返回类似 `win=400,90,1527,1110 client=1527x1110 origin=400,90`（实际位置受你的窗口管理影响）。

## 常用操作范例

```powershell
$A = '.\win32\Invoke-Agent.ps1'
& $A -Json '{"op":"resize","x":400,"y":90,"w":1527,"h":1110}'
& $A -Json '{"op":"top"}'
& $A -Json '{"op":"riclick","sx":750,"sy":926,"n":2}'       # 真实双击
& $A -Json '{"op":"drag","x1":1242,"y1":795,"x2":1290,"y2":795,"steps":18}' # 左键拖动
& $A -Json '{"op":"sdump","hwnd":13568898}'                  # 局部 UIA 树
& $A -Json '{"op":"act","hwnd":986090,"name":"Acquisition","type":"MenuItem","do":"click"}'
& $A -Json '{"op":"sset","hwnd":13568898,"aid":"box_Ex_time","text":"0.1"}'
& $A -Json '{"op":"grab","path":"C:/Users/me/Pictures/raw.png"}'
```

完整命令表见 `../skills/ustcori-virtual-lab/references/command-cheatsheet.md`。

## 注意

- `grab` 是整个虚拟桌面的原始图，可能含其他个人窗口，仅保存在本地临时位置；公开前裁剪/脱敏。
- `InputAgent.ps1` 的部分实验性 op（PostMessage 等）对 WPF 无效，保留只为兼容；优选 `riclick/drag/act/sset`。
- 目标切到新仪器窗口后某些 op 可用 `"hwnd":<新句柄>` 定向；句柄会变，需动态查询，不要发行时硬编码。
- 此输入执行器能像真人一样操作本机；只在自己授权的桌面使用。参见 `../docs/safety-privacy.md`。
