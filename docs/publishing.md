# 发布到 GitHub / Gitee 前的操作手册

本仓库整理完成时**没有自动推送到任何远程**；公开地址、作者署名、许可证归属由维护者决定。以下是发布步骤与预检。

## 1. 先确定三件事

1. **远程仓库地址与可见性**：公开（public）还是校内私有（private）。
2. **版权归属**：原创代码/文档用 MIT 需保留 `LICENSE`；`NOTICE.md` 说明第三方资料不属于 MIT。
3. **指导书 PDF 能否公开再分发**：不确定就先从公开版本移除各实验 `reference/` 下的官方 PDF/文字版（`iccd/reference/ICCD*.pdf/txt`、`mri/reference/MRI*.pdf/txt`、`qlab/reference/QLab*.pdf/txt`；各实验 README 已注明可换官方链接），只发布自己写的攻略/脱敏截图；不要因为附了 NOTICE 就默认合法。

## 2. 本地预检（在仓库根目录）

```powershell
# 1) 人工看所有待公开文件
Get-ChildItem -Recurse -Force | Select-Object FullName,Length

# 2) 搜个人数据关键词（把尖括号替换成你自己的真实信息；不要把真实关键词写进仓库文件）
Select-String -Path (Get-ChildItem -Recurse -File -Include *.md,*.ps1,*.txt).FullName -Pattern '<你的姓名>','<你的学号>','@qq.com','C:\Users\<你的用户名>' -SimpleMatch

# 3) 检查是否混入浏览器/凭据/运行目录
Get-ChildItem -Recurse -Force -Include Cookies*,*Login*,Local State*,cmd.json,res.json,*.log | Select-Object FullName

# 4) 脚本语法检查
$errorsAll=@()
Get-ChildItem .\scripts,.\iccd\tools -Filter *.ps1 -Recurse | ForEach-Object {
  $tokens=$null; $errors=$null
  [void][System.Management.Automation.Language.Parser]::ParseFile($_.FullName,[ref]$tokens,[ref]$errors)
  if($errors.Count){ $errorsAll += $errors }
}
if($errorsAll.Count){ $errorsAll | Format-List } else { 'PowerShell syntax OK' }

# 5) 检查中文 .ps1 为 UTF-8 BOM（只有 iccd/tools/iccd_probe.ps1 等含中文者需要）
Format-Hex .\iccd\tools\iccd_probe.ps1 -Count 3
```

人工打开每一张 `iccd/assets/*.png`：本次整理者已检查官方成绩截图上的账号/姓名已覆盖，其它只保留软件窗口主体；如你新增截图请同样处理。

## 3. 初始化并提交

```powershell
git init -b main
git add .
git status --short             # 应看到所有预期文件；没有 state/log/cookies/未脱敏原图
git commit -m "feat: reusable USTCORI virtual-lab agent workflow with ICCD 100/100 playbook"
git remote add origin <你的远程仓库URL>
git push -u origin main
```

若 `.gitignore` 阻止了想发布的文件，用 `git check-ignore -v <path>` 核对；不要把 `.gitignore` 改成允许所有 png/log。`iccd/assets/*.png` 已被显式白名单允许，`iccd/tools/*.ps1` 应正常被跟踪。

## 4. 发布后的仓库卫生

- 不要把测试时的原始全屏截图、聊天记录、账号 Cookie、浏览器副本、本地 Python 依赖目录（tools_py/tools）提交。
- 发布版本建议打 tag：`git tag v0.1.0 && git push origin v0.1.0`。
- 如果学校系统/客户端更新后步骤有变化，提交 PR 更新文档并在复盘注明日期；不要删除他人的证据，除非确属隐私/版权问题。
- 如果公开仓库不打算接收贡献，可关闭 issues/PR；希望共建则保留 `CONTRIBUTING.md` 的流程。

## 5. 给其他同学的使用说明（可放在 Release Notes）

1. clone 后把 `skills/ustcori-virtual-lab` 和 `iccd/skills/iccd-virtual-lab` 复制到自己 Agent 的 skills 目录；
2. 给 Agent 的提示：先读两份 SKILL.md；按 `iccd/docs/03-full-runbook.md` 操作；以官方成绩页逐项核对；
3. 手动做实验的同学直接看 `iccd/docs/05-perfect-score.md` 的满分清单即可，不需要运行任何脚本；
4. 脚本需要 Windows + 用户本人确认 UAC，只操作自己的账号；macOS/Linux 不适用提权输入部分。

## 6. 本次发布的建议版本说明

- **v0.1.0**：通用 workflow + `ustcori-virtual-lab` Skill + Win32 InputAgent 脚本 + ICCD 官方100分实测包（脱敏成绩截图、指导书参考、全部步骤/攻略/排错）。
- 实测日期 2026-12-15；成绩证据来自官方页面。不要把“100分”解释为未来所有版本/所有账号自动满分保证，它是该版本下按攻略正确操作的实测结果。
