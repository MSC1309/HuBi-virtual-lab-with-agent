# 本仓库介绍（给人看的）

本仓库旨在帮助同学们使用agent完成HuBi的大物虚仿实验，一般来说agent的computer use由于虚仿实验窗口的高权限无法完成虚仿实验中的点击等交互，本仓库通过PowerShell脚本提权解决了这个问题，使得虚仿实验可仅靠agent完成，并且在反复尝试下可以取得满分


另外，本仓库内附大量skill，以及"iccd"，"核磁成像"两个实验的满分攻略（注意这个攻略是给ai看的，人看不懂），后续预计还会更新"QLab"等虚仿实验的满分攻略


# 本仓库使用教程（给人看的）

推荐使用dsh，接下来也以dsh为例

1. 下载并安装dsh

2. 模型选择deepseek v4\.1 flash 1214，思考强度推荐high

3. 权限给完全权限

4. 重点：一定要开启内置插件中的"自动电脑操作"，并在该插件配置中开启"允许请求使用系统鼠标和键盘"，以便agent接管电脑完成实验

5. 将本仓库下载并放入工作区

6. 提前安装好虚仿实验的软件，提前在浏览器打开并登录虚仿实验平台的网页

7. 让agent根据仓库中的内容完成你需要完成的实验即可

## 给 Agent 的起点

- 做任意科大奥锐／USTCORi 实验前，先加载 `skills/ustcori-virtual-lab/SKILL.md`。
- 做 ICCD 时加载 `iccd/skills/iccd-virtual-lab/SKILL.md`。
- 做核磁成像时加载 `mri/skills/mri-virtual-lab/SKILL.md`；不同机器先按 [mri/prompts/ADAPT_AND_RUN.md](mri/prompts/ADAPT_AND_RUN.md) 做环境探测和适配，不要直接照抄参考机器坐标。
- 更多仓库结构、通用提权输入脚本、贡献与隐私要求见 [docs/project-guide.md](docs/project-guide.md)。