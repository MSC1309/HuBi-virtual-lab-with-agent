# Evidence

本目录的机器可读答案只含固定题库的参考数值，无姓名、账号、Cookie或本机路径。

- [`reference-run-answers.json`](reference-run-answers.json)：r10 官方100分轮填写的干涉计数/Visibility、Bell矩阵和S。对应题面的屏幕行列顺序在[json](reference-run-answers.json) `columns_deg` / `rows_deg` / `row_labels_deg` 中保存；请在填表时按屏幕位置映射，不要假定为物理坐标排序。
- 原始 r01–r10 运行在原始工作区保留了大量截图与日志。因其含本机路径、桌面画面或账号字段，**没有整目录复制进开源仓库**；只收录经过裁剪/脱敏的以下证据：
  - `../assets/score-100-redacted.png`：官方成绩表，紧密裁剪到表头和唯一一条 QLab 100分记录（4:12:25），不含姓名、账号、浏览器chrome、其它无关行。
  - `../assets/minimal-run-step2-credited-redacted.png`：r09最小对照的官方明细，已裁剪并遮盖账号/姓名；可见“本题得分15”，第1步已完成、第2步已完成。
  - `../assets/pump-hwp-45-readback.png`：泵浦404半波片重开回读45，红色下偏光已出现。
  - `../assets/red-path-measurement-aligned.png`：测量臂搭建并调好两镜后的完整红光路。
  - `../assets/all-seven-states-saved.png`：七项本地按钮均为已保存；仅UI状态，不是官方成绩。

详细轮次和官方分数见[`../docs/05-verification-and-evidence.md`](../docs/05-verification-and-evidence.md)。
