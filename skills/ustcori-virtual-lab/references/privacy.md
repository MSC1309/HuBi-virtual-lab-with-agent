# 隐私与公开发布检查

## 黄金规则

> 如果某文件或截图需要犹豫是否含个人信息，就不要放进公开仓库。

- 只发布**你自己写的文档、无敏感数据的脚本、已脱敏截图**。别人的指导书/商标遵循 `NOTICE.md`。
- 截图可能含：真实姓名/学号/头像、浏览器其他标签、URL 中 token、登录邮箱、任务栏通知、桌面文件名。用最小区域 + 色块覆盖，不用低强度模糊。
- 不公开任何 Cookie、Session、Local Storage、Login Data、Local State、DPAPI 密文或解密密钥。
- 不公开 `C:\Users\<你的用户名>` 等个人路径；脚本默认用 `$PSScriptRoot` / `%LOCALAPPDATA%` / 环境变量。
- 仓库 `.gitignore` 只是底线，不代替 `git status --ignored` 和图片复核。

## 发布前核对表

- [ ] `README.md` 示例是占位 URL/邮箱，不含真实学号姓名。
- [ ] 代码无内网账号、Cookie读取、令牌、浏览器配置副本。
- [ ] `iccd/assets` 成绩截图已遮挡账号、姓名与欢迎语。操作截图只含软件自身窗口。
- [ ] `reference/` 第三方资料合法或已替换为链接；`NOTICE.md` 清楚说明。
- [ ] `.gitignore` 排除日志、raw截图、state、临时目录、工具依赖。
- [ ] `git status --ignored` 人工检查没有意外包含的大文件/凭据。
- [ ] 运行 `Stop-Agent.ps1` 结束本地后台提权脚本。
- [ ] 在所有脚本中跑静态语法检查；中文 `.ps1` 以 UTF-8 BOM 保存。
- [ ] 文档注明实测日期、客户端版本与适用范围，不夸大“永久可用/保证满分”。
