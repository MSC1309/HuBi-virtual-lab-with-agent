# 入门与安装

## 1. 环境要求

| 组件 | 作用 | 说明 |
|---|---|---|
| Windows 10/11 | 桌面自动化目标 | 本项目输入工具基于 Win32；macOS/Linux 不适用 |
| Windows PowerShell 5.1 | 运行提权执行器 | 系统自带；含中文的脚本请用 UTF-8 BOM |
| Agent 客户端 | 理解文档、观察界面、作决策 | 推荐具备 CUA / 截图 / UI Automation 的 Agent |
| 浏览器 | 登录学校实验入口、拉起客户端 | Edge/Chrome 均可，需正常登录本人账号 |
| USTCORi 虚拟仿真运行环境 | 实际实验 | 通常从课程页面下载；首次由用户自行安装 |
| Python + Pillow（可选） | 裁剪/拼接/脱敏截图 | 只用于辅助看图，不是操作实验的必需项 |

不需要安装第三方 Python 包或编译软件。本仓库的脚本只调用系统自带的 `user32.dll`、UIAutomationClient、System.Drawing。

## 2. 获取与安装 Skill

```powershell
git clone https://example.invalid/your-account/HuBi-virtual-lab-with-agent.git
$repo = ".\HuBi-virtual-lab-with-agent"
$dst  = "$env:USERPROFILE\.dsh\skills"
New-Item -ItemType Directory -Force -Path $dst | Out-Null
Copy-Item "$repo\skills\ustcori-virtual-lab" $dst -Recurse -Force
Copy-Item "$repo\iccd\skills\iccd-virtual-lab" $dst -Recurse -Force
```

（把示例 URL 换成实际发布地址。）安装后重新打开会话或让 Agent 重新扫描技能；确认它能看到 `ustcori-virtual-lab` 和 `iccd-virtual-lab`。其他 Agent 产品若不支持 `SKILL.md`，可直接把对应文件作为项目指令传入。

## 3. 第一次先做只读检查

进入 `scripts\win32` 所在目录，先确认能够看到目标窗口：

```powershell
Get-Process | Where-Object { $_.MainWindowTitle } | Select-Object Id,ProcessName,MainWindowTitle
```

当仿真尚未启动时，`Start-Agent.ps1 -ProcessName Main` 会报告找不到窗口，这是正常的。先从浏览器正常进入实验。

## 4. 启动提权执行器

### 4.1 推荐：自动请求 UAC

```powershell
.\scripts\win32\Start-Agent.ps1 -ProcessName Main
```

它做四件事：

1. 如当前不是管理员，用 `Start-Process -Verb RunAs` 自提权（会弹 UAC，由你本人确认）。
2. 结束旧的 `InputAgent.ps1` 实例；
3. 找到 `Main.exe` 的可见主窗口句柄；
4. 启动新的 `InputAgent.ps1 -Hwnd <hwnd> -StateDir <dir>`。

默认状态目录：`%LOCALAPPDATA%\USTCORILabAgent`。

### 4.2 手动（等价）

在“以管理员身份运行”的 PowerShell 窗口中：

```powershell
$hwnd = (Get-Process Main | Where-Object MainWindowHandle -ne 0 | Select-Object -First 1).MainWindowHandle.ToInt64()
.\scripts\win32\InputAgent.ps1 -Hwnd $hwnd
```

另开一个普通 PowerShell 发命令：

```powershell
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"rect"}'
```

## 5. 第一条命令与截图

```powershell
# 查询窗口矩形
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"rect"}'

# 调整仿真主窗口到标定尺寸/位置，并置顶
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"resize","x":400,"y":90,"w":1527,"h":1110}'
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"top"}'

# 抓整屏到文件
.\scripts\win32\Invoke-Agent.ps1 -Json '{"op":"grab","path":"C:/Users/me/Pictures/lab-raw.png"}'
```

`grab` 给的是**完整虚拟屏幕**。如果主窗口在 `(400,90)`、大小 `1527×1110`，通常只需用 Pillow 裁 `(400,90,1927,1200)`。注意：有些环境把 `CopyFromScreen` 的桌面原点按多显示器/远程会话偏移；不要照抄别人的 `+2560` 偏移，直接查看原图尺寸和内容。

## 6. 坐标、DPI 与窗口几何

- 对截图或点击而言，**物理像素坐标**必须一致：脚本启动时调用 `SetProcessDPIAware()` 与 `SetThreadDpiAwarenessContext(-4)`。
- 不声明 DPI 感知的进程在 150% 缩放的屏幕上可能看到 1018×740 而不是 1527×1110，导致点击错位。这是实跑中真实踩过的坑。
- 每次动作前读取实际窗口矩形；不要假定窗口永远不动。其他程序/用户可能同时移动窗口。
- 页面/仪器窗口换了尺寸后，**相对坐标可能不再成立**；重新截图定位，不要盲目复用。

## 7. 关闭与清理

```powershell
.\scripts\win32\Stop-Agent.ps1
```

把所有含个人信息的截图、日志、cookie 副本放在仓库之外；本仓库 `.gitignore` 已阻止大多数误提交，但仍需人工审查。

## 8. 下一步

- 读 [架构说明](architecture.md) 了解浏览器/CUA/Win32/UIA 的分工；
- 做 ICCD：直接进入 [iccd/README.md](../iccd/README.md)。
