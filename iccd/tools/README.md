# ICCD 可选辅助工具（需管理员 PowerShell）

这些是 ICCD 实跑中用来快速点击/拖动/抓状态的提权小工具，**不是无人值守的一键通关脚本**；Agent 仍需按文档读取提示、判断读数、选择正确动作。换版/换分辨率后先校准坐标再使用。运行它们的终端必须已提权（或通过 `Start-Process powershell -Verb RunAs` 启动）；脚本本身不请求 UAC。只应在自己的授权实验上使用。

## `iccd_click_seq.ps1`

按**当前实际窗口矩形**定位并完成一串真实鼠标动作，最后把窗口截图保存到 `%LOCALAPPDATA%\USTCORILabAgent\clickseq.png`（可用 `-Out/-Log` 修改）。它会按标题在当前 `Main` 进程可见窗口里查找；空标题定位主窗口。

参数：

- `-Title`：窗口标题子串，如 `直流电源`、`信号发生器`、`流量控制显示仪`，或 `ShowMessageBox`。
- `-Actions`：用分号分隔的动作：
  - `L,rx,ry[,count[,delayMs]]`：在窗口相对坐标处左键单击 `count` 次（`count=2` 为双击）。
  - `R,rx,ry`：右键单击。
  - `D,rx,ry,dx,dy,durationMs`：从窗口相对 `(rx,ry)` 按住**左键**分步移动 `(dx,dy)` 后松开，适合旋钮。
  - `DR,rx,ry,dx,dy,durationMs`：同上但按**右键**，用于降回 DC 电压。

例（先确保仿真主窗口已置顶到标定位置、目标仪器视图已打开）：

```powershell
# 右击拖动 DC kilovolts 旋钮向左48px/约0.9秒：从工作值降回零
& .\iccd_click_seq.ps1 -Title '直流电源' -Actions 'DR,565,267,-48,0,900'

# 左键拖动升压（实际运行请先读取提示，防止过压）
& .\iccd_click_seq.ps1 -Title '直流电源' -Actions 'D,565,267,48,0,900'

# 在直流窗口点 HV OFF（相对767,289），等1秒截图
& .\iccd_click_seq.ps1 -Title '直流电源' -Actions 'L,767,289,1,1000'

# 主窗口（空Title）点退出对话框等自定义：标题 ShowMessageBox，相对233,183点“是”
& .\iccd_click_seq.ps1 -Title 'ShowMessageBox' -Actions 'L,233,183'
```

**注意**：`iccd_click_seq.ps1` 假定主窗口物理标定为 `400,90,1527×1110` 且为当前可见 `Main` 进程；先运行通用工具 `resize/top`。其日志/截图默认在 `%LOCALAPPDATA%\USTCORILabAgent`，不要提交到仓库。该脚本在当前环境实测用于拖旋钮、点仪器开关、点退出；新版本/不同分辨率请先 `-Actions 'L,安全位置'` 或只读探针确认相对坐标。

## `iccd_probe.ps1`

把主窗口恢复并置顶到标定位置，按 `-Device`（`scope`=示波器、`sig`=信号发生器、`pulse`=高压脉冲、`mfc`=流量控制显示仪、`dc`=直流电源、`helium`=氦气瓶）双击打开仪器大视图，截图到 `-Out`，然后点设备窗口X关闭；默认最后最小化主窗口。`-KeepOpen` 可保持主窗口显示。用来在操作后快速看“指示灯/读数是否真的变了”。

```powershell
# 在管理员 PowerShell 中
& .\iccd_probe.ps1 -Device mfc -Out "$env:LOCALAPPDATA\USTCORILabAgent\mfc-state.png" -KeepOpen
```

它依赖 ICCD 主窗口的相对场景坐标（见 `../docs/04-controls-and-coordinates.md`），不是通用探针。其他实验请用通用 `InputAgent` 的 `grab/sdump/rect`。同样，默认日志/截图用 `%LOCALAPPDATA%` 不进入版本库。

## 为什么不用这些脚本做“全自动一键运行”

真实界面会因首次激活吞点击、按钮异步动画、提示弹窗、窗口被其它程序移动、旋钮状态不同而偏离固定脚本；本次满分靠的是**每一步观察反馈+按提示修正**。这些工具是给 Agent/操作者的手脚，判断仍应由 Agent 按教程完成。不要把没验证的固定脚本包装成“必过”。
