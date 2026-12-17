# QLab tools

## `drag_real_v3.ps1`

已验证的真实拖拽原语。必须在**已提权的 Windows PowerShell** 中运行，且 QLab `Main.exe` 可见、在前台、主屏左上 `(0,0)`，参考分辨率2560×1440、缩放100%。

```powershell
# 示例：把泵浦404半波片从待选托盘拖到目标位
powershell -NoProfile -ExecutionPolicy Bypass -File .\qlab\tools\drag_real_v3.ps1 `
  -SourceX 1832 -SourceY 697 -TargetX 1133 -TargetY 274 `
  -Tag p02 -Out .\qlab-local-run\evidence
```

参数：

- `SourceX,SourceY`：在原始托盘里按在仪器**底座**上的点，不是悬浮提示文字。
- `TargetX,TargetY`：要释放的**真实光标位置**，来自参考平面表的标定列。它不是绿色虚影质心；要把按下时“鼠标相对抓持锚点”的偏移一起考虑。我们的标定值来自多次实测的 `目标光标 = 起始稳抓位移点 + (虚影质心−真实手持轮廓质心)`。
- `Tag,Out`：输出前缀和目录。会保存 `*_v3_hold.png`、`*_v3_over.png`、`*_v3_placed.png`；不要把这些原始运行截图都提交到公开仓库。

实现要点：

1. `SetCursorPos` 仅用于按之前定位与按后大方向移动；
2. 左键按下后，每次移动都用 `mouse_event(MOUSEEVENTF_MOVE, dx, dy)` 的相对位移；
3. Windows指针加速会让请求位移≠实际位移，因此用 `GetCursorPos` 反复闭环到目标误差≤1 px；
4. 在目标处有1 px微动并停稳后，才发 `LEFTUP`；
5. 若进程报错退出，不再自动重放拖动；先看最后截图和模型实际位置。

## `send.ps1`

与 `mri/tools/send.ps1` 相同的仓库通用 InputAgent 封装，把 JSON 命令交给 `scripts/win32/Invoke-Agent.ps1`：

```powershell
.\qlab\tools\send.ps1 -Json '{"op":"cursor"}'
.\qlab\tools\send.ps1 -Json '{"op":"rimove","sx":855,"sy":330}'
.\qlab\tools\send.ps1 -Json '{"op":"riclick","sx":1971,"sy":1200,"n":1}'
.\qlab\tools\send.ps1 -Json '{"op":"fillcell","sx":1269,"sy":738,"text":"45","clear":true}'
.\qlab\tools\send.ps1 -Json '{"op":"key","text":"{ENTER}"}'
```

Agent 的启动/提权/清理见仓库 `scripts/win32/`。`fillcell` 是真实点击输入框、Ctrl+A、按字面发送文本；输入角度后要单独发 `{ENTER}`，关闭弹窗再重开读回值。`riclick n` 可重复真实点击；`rimove` 只悬停不改按钮状态。

## 没有发布的旧实验脚本

本机探索阶段的 `drag_once.ps1`（按住时以 `SetCursorPos` 插值）、`drag_precise_v2.ps1`（仍以 `SetCursorPos` 追赶虚影）、`Invoke-Build.ps1` 等已被证实不可靠/有缺陷，故意不放进开源包，避免别人重复旧错。根因和对照实验见 [`../docs/04-automation-and-troubleshooting.md`](../docs/04-automation-and-troubleshooting.md)。
