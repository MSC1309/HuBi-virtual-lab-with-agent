# 贡献指南

感谢你愿意补充其他实验或改进通用工具！请以“其他同学能照着做、不会泄露隐私、不会误导评分”为第一原则。

## 可以贡献什么

- 新的实验子目录（推荐从 `templates/experiment-README.md` 开始）。
- 通用脚本的可靠性修复、兼容性改进（新 Windows 版本/DPI/多显示器）。
- 官方指导书解读、评分规则核对、故障对照。
- 不涉及个人数据的演示截图或手绘图。

## 实验资料的最低标准

每个新实验至少包含：

1. **官方评分表**：项目、分值、官方判定文案；
2. **实测证据**：官方成绩页逐项结果（必须脱敏）；
3. **步骤**：别人不看聊天记录也能独立走完；
4. **控件与坐标**：写清窗口尺寸、参照点和坐标的相对含义；
5. **排错表**：至少覆盖你亲自踩过的坑；
6. **版本信息**：客户端版本/日期/屏幕与缩放；不同版本 UI 可能变化。

## 事实与证据规则

- 把“我观察到什么”“我推断原因”“已验证的修复”分开写。
- 未经过官方成绩表验证的判断标成「待验证」。
- 不把偶然成功当必然；凡是依赖顺序/次数的地方写出原因和可观察反馈。
- 如果旧结论被推翻，请更新文档并保留简短复盘，不要继续传播旧结论。
- 不得声称能修改成绩、代考、绕过验证码/监考/授权或绕过平台限制。欢迎自动化正常 UI，但不欢迎攻击平台。

## 隐私清单（提交前逐张检查）

- [ ] 截图中没有姓名、账号、学号、头像、课程班级、手机号、邮箱；
- [ ] 没有浏览器 Cookie、Token、Local Storage、Windows 凭据、DPAPI 密文；
- [ ] 没有 `Cookies`、`Login Data`、`Local State`、`history` 等浏览器配置副本；
- [ ] PowerShell 日志/脚本中没有本机用户名、内网 IP、个人绝对路径；
- [ ] 第三方教材、图片、商标的使用符合许可；如不确定，只放链接与自写摘要。

仓库 `.gitignore` 已排除常见运行日志、浏览器数据库和本地工具，但**不要依赖 `.gitignore` 保护隐私**——提交前仍要人工检查 staged diff 和图片。

## 代码与格式

- 脚本目标：Windows PowerShell 5.1 可运行；含中文的 `.ps1` 请保存为 **UTF-8 with BOM**，纯 ASCII 脚本可无 BOM。
- Markdown 使用 UTF-8、相对链接；不要写死某位同学的本机绝对路径。
- 提交说明建议：`iccd: 修正直流电源调压旋钮说明`、`shared: 增加窗口拖动命令示例`。

## 本地检查

```powershell
$files = Get-ChildItem .\scripts,.\iccd\tools -Filter *.ps1 -Recurse
foreach ($f in $files) {
  $errors = $null
  [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName,[ref]$null,[ref]$errors)
  if ($errors.Count) { Write-Host "语法错误: $($f.FullName)`n$($errors | Out-String)" }
}
```

如提供纯文档/截图，也请确认相对链接可打开。
