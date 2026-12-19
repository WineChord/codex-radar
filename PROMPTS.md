# Prompt Log

这份文件收录 Codex Radar Sentinel 从想法到实现过程中，用户直接发给 Codex 的产品需求和反馈 prompt。

为了让项目更透明，也为了保留一点“这个小工具是怎么被磨出来的”的现场感，我们把这些 prompt 一起开源。内容做了最小必要整理：

- 去掉了时间戳。
- 去掉了本地文件路径、截图缓存路径、账号环境、仓库内部操作说明和其他可能带来安全风险的信息。
- 只保留用户直接写给 Codex 的产品需求、设计反馈、验证要求和开源要求。
- 截图只用文字说明代替，不在这里复刻原始图片路径。

## Maintenance Rule

从这条规则开始，后续每个由用户 prompt 驱动的仓库变更都要维护两件事：

- 在 `PROMPTS.md` 追加对应的用户 prompt，继续遵守上面的脱敏规则。
- 在下面的映射表里记录 prompt 和实际 commit 的关系；commit 必须写成可点击的 GitHub commit 链接。功能或文档 commit 的 commit message 应该带上 `Prompt-Id: N` trailer，方便从 `git log` 反查。

Git commit 的 hash 由提交内容决定，所以一个 commit 无法在自己的文件内容里稳定写入自己的最终 hash。遇到“新增 prompt log 本身”这种提交时，用 commit message 的 `Prompt-Id` 先建立关联，也可以先放一个可点击的 `Prompt-Id` commit search 链接，并在下一次 prompt log 维护时把已经确定的 commit 直链补进表里。

## Prompt To Commit Map

| Prompt | Commit(s) | Notes |
| --- | --- | --- |
| 1-4 | [27677cc](https://github.com/WineChord/codex-radar/commit/27677cc) | 初版 macOS 菜单栏 app。 |
| 5 | [e832074](https://github.com/WineChord/codex-radar/commit/e832074) | release 包和安装能力。 |
| 6 | [ae5eed9](https://github.com/WineChord/codex-radar/commit/ae5eed9) | 紧凑状态栏。 |
| 7 | [7e08bf2](https://github.com/WineChord/codex-radar/commit/7e08bf2) | 速蹬预览、强调样式和 app branding。 |
| 8 | [69e55fd](https://github.com/WineChord/codex-radar/commit/69e55fd) | 双语、按钮说明、可配置项。 |
| 9 | [72ecc5a](https://github.com/WineChord/codex-radar/commit/72ecc5a) | 自动更新和更紧凑的文档展示。 |
| 10 | [b0fff69](https://github.com/WineChord/codex-radar/commit/b0fff69) | 中英文 README 和安装 prompt。 |
| 11 | [5c5aecf](https://github.com/WineChord/codex-radar/commit/5c5aecf) | README 开头 CodexRadar credit。 |
| 12 | [c8b5f7a](https://github.com/WineChord/codex-radar/commit/c8b5f7a) | 中英文完整菜单截图。 |
| 13 | [2a0e886](https://github.com/WineChord/codex-radar/commit/2a0e886) | GitHub API 403 fallback、高清菜单截图、更新验证。 |
| 14 | [bf85a69](https://github.com/WineChord/codex-radar/commit/bf85a69) | reset 绝对时间、手动更新测试、更新循环修复。 |
| 15 | [d2e2a09](https://github.com/WineChord/codex-radar/commit/d2e2a09) | 更新安装失败 fallback。 |
| 16 | [b82b960](https://github.com/WineChord/codex-radar/commit/b82b960) | prompt log 开源。 |
| 17 | [c299a80](https://github.com/WineChord/codex-radar/commit/c299a80), [c9941ea](https://github.com/WineChord/codex-radar/commit/c9941ea) | prompt/commit 映射维护规则；commit message 带 `Prompt-Id: 17`。 |
| 18 | [fab26dc](https://github.com/WineChord/codex-radar/commit/fab26dc), [`Prompt-Id: 18 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+18%22&type=commits) | commit 链接要求；直达链接加可点击 search 链接覆盖后续 bookkeeping。 |
| 19 | [099b672](https://github.com/WineChord/codex-radar/commit/099b672), [`Prompt-Id: 19 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+19%22&type=commits) | 菜单更新区增加可点击 PROMPTS.md 入口。 |
| 20 | [066d2ea](https://github.com/WineChord/codex-radar/commit/066d2ea), [`Prompt-Id: 20 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+20%22&type=commits) | CodexRadar 数据格式同步 skill、IQ 小数兼容和发版前 live/UI 检查。 |
| 21 | [2e41bb5](https://github.com/WineChord/codex-radar/commit/2e41bb5), [`Prompt-Id: 21 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+21%22&type=commits) | 状态栏 IQ 默认截断为整数，并提供精确小数显示开关。 |
| 22 | [4ec0c87](https://github.com/WineChord/codex-radar/commit/4ec0c87), [`Prompt-Id: 22 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+22%22&type=commits) | 精简 README 中给 Codex 的自然语言安装 prompt。 |
| 23 | [56726d7](https://github.com/WineChord/codex-radar/commit/56726d7), [`Prompt-Id: 23 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+23%22&type=commits) | 状态栏增加可选 5h 短窗额度 segment，默认关闭。 |
| 24 | [1a60bdf](https://github.com/WineChord/codex-radar/commit/1a60bdf), [`Prompt-Id: 24 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+24%22&type=commits) | 进一步压缩 README 中给 Codex 的下载安装 prompt。 |
| 25 | [e1fbb24](https://github.com/WineChord/codex-radar/commit/e1fbb24), [`Prompt-Id: 25 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+25%22&type=commits) | 全量功能检查、CodexRadar schema v2 兼容和新版发布。 |
| 26 | [e132dd9](https://github.com/WineChord/codex-radar/commit/e132dd9), [`Prompt-Id: 26 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+26%22&type=commits) | 明确 reset 顶部状态文案，避免“已确认”歧义。 |
| 27 | [b90a45d](https://github.com/WineChord/codex-radar/commit/b90a45d), [`Prompt-Id: 27 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+27%22&type=commits) | 明确顶部状态副标题，移除含糊的“更新”时间。 |
| 28 | [e311a43](https://github.com/WineChord/codex-radar/commit/e311a43), [`Prompt-Id: 28 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+28%22&type=commits) | 顶部 reset 状态直接显示“上次 reset 时间”。 |
| 29 | [4dc1a0f](https://github.com/WineChord/codex-radar/commit/4dc1a0f), [`Prompt-Id: 29 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+29%22&type=commits) | 底部工具栏增加 GitHub 跳转按钮。 |
| 30 | [9120e72](https://github.com/WineChord/codex-radar/commit/9120e72), [`Prompt-Id: 30 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+30%22&type=commits) | 增加默认收起的状态栏高级压缩选项。 |
| 31 | [a8d7268](https://github.com/WineChord/codex-radar/commit/a8d7268), [`Prompt-Id: 31 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+31%22&type=commits) | 增加周额度用量节奏建议和可选状态栏 segment。 |
| 32 | [ee34583](https://github.com/WineChord/codex-radar/commit/ee34583), [`Prompt-Id: 32 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+32%22&type=commits) | 把用量节奏改为建议剩余，并压缩状态栏含义块为一行。 |
| 33 | [9289c16](https://github.com/WineChord/codex-radar/commit/9289c16), [`Prompt-Id: 33 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+33%22&type=commits) | 增加默认折叠的应剩策略说明和切换面板。 |
| 34 | [61dd38d](https://github.com/WineChord/codex-radar/commit/61dd38d), [`Prompt-Id: 34 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+34%22&type=commits) | 设计并实现更多应剩策略。 |
| 35 | [842731b](https://github.com/WineChord/codex-radar/commit/842731b), [`Prompt-Id: 35 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+35%22&type=commits) | README 靠前增加折叠 News 和新功能小截图。 |
| 36 | [0750ac3](https://github.com/WineChord/codex-radar/commit/0750ac3), [`Prompt-Id: 36 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+36%22&type=commits) | 修复应剩策略在菜单栏弹窗中无法点击切换的问题。 |
| 37 | [0221266](https://github.com/WineChord/codex-radar/commit/0221266), [`Prompt-Id: 37 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+37%22&type=commits) | 让默认折叠区点击整行标题即可展开或收起。 |
| 38 | [c927563](https://github.com/WineChord/codex-radar/commit/c927563), [`Prompt-Id: 38 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+38%22&type=commits) | README News 往前补充重点功能时间线。 |
| 39 | [5e13866](https://github.com/WineChord/codex-radar/commit/5e13866), [`Prompt-Id: 39 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+39%22&type=commits) | 把 Prompt Log 开源作为 README News 条目。 |
| 40 | [a6ceb24](https://github.com/WineChord/codex-radar/commit/a6ceb24), [`Prompt-Id: 40 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+40%22&type=commits) | 删除 README 顶部重复的 Prompt Log 独立章节。 |
| 41 | [e2a5cb7](https://github.com/WineChord/codex-radar/commit/e2a5cb7), [`Prompt-Id: 41 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+41%22&type=commits) | 显示 GitHub Star 数量，明确不做自动 Star。 |
| 42 | [278235c](https://github.com/WineChord/codex-radar/commit/278235c), [`Prompt-Id: 42 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+42%22&type=commits) | 不再显示 Star 数，GitHub 入口恢复为文字。 |
| 43 | [7ba88a2](https://github.com/WineChord/codex-radar/commit/7ba88a2), [`Prompt-Id: 43 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+43%22&type=commits) | 调试预览默认折叠。 |
| 44 | [d734f2f](https://github.com/WineChord/codex-radar/commit/d734f2f), [`Prompt-Id: 44 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+44%22&type=commits) | 健康检查发现 CodexRadar JSON/RSS 下架，增加首页 fallback 并发布新版。 |
| 45 | [44e942f](https://github.com/WineChord/codex-radar/commit/44e942f), [`Prompt-Id: 45 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+45%22&type=commits) | CodexRadar 已转向模型质量，状态栏和菜单改为质量优先。 |
| 46 | [14247c9](https://github.com/WineChord/codex-radar/commit/14247c9), [`Prompt-Id: 46 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+46%22&type=commits) | 对齐 CodexRadar 实际网页新增的质量指标和社区体感分。 |
| 47 | [34aac42](https://github.com/WineChord/codex-radar/commit/34aac42), [`Prompt-Id: 47 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+47%22&type=commits) | 自动健康检查发现官方速蹬窗口开启，修复长期运行时轮询可能卡住的问题。 |
| 48 | [0022246](https://github.com/WineChord/codex-radar/commit/0022246), [`Prompt-Id: 48 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+48%22&type=commits) | 降低周额度低余额通知频率，避免重复弹窗。 |
| 49 | [4e55817](https://github.com/WineChord/codex-radar/commit/4e55817), [`Prompt-Id: 49 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+49%22&type=commits) | 修正工作日应剩策略按小时低估当天预算的问题。 |
| 50 | [0abc4d0](https://github.com/WineChord/codex-radar/commit/0abc4d0), [`Prompt-Id: 50 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+50%22&type=commits) | 工作日应剩策略增加默认开启的中国节假日/调休覆盖。 |
| 51 | [f8a8afe](https://github.com/WineChord/codex-radar/commit/f8a8afe), [`Prompt-Id: 51 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+51%22&type=commits) | 自动健康检查发现 CodexRadar 新增 `medium_low` 预测等级，补充 UI 映射。 |
| 52 | [1d1dac0](https://github.com/WineChord/codex-radar/commit/1d1dac0), [`Prompt-Id: 52 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+52%22&type=commits) | 自动健康检查发现 CodexRadar 新增 GPT-5.4 high 与多模型 IQ，对齐菜单展示。 |
| 53 | [6c35484](https://github.com/WineChord/codex-radar/commit/6c35484), [`Prompt-Id: 53 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+53%22&type=commits) | 自动健康检查发现 reset payload 临时不带 Model IQ，补充首页 IQ fallback 和 reset_completed 提醒。 |
| 54 | [06d4fb2](https://github.com/WineChord/codex-radar/commit/06d4fb2), [`Prompt-Id: 54 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+54%22&type=commits) | README News 增加历史版本总折叠，避免开头无限增长。 |
| 55 | [b0d8202](https://github.com/WineChord/codex-radar/commit/b0d8202), [`Prompt-Id: 55 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+55%22&type=commits) | 自动健康检查发现 CodexRadar 新增额度雷达，将公开额度估算映射到菜单并发布新版。 |
| 56 | [a2c6db6](https://github.com/WineChord/codex-radar/commit/a2c6db6), [`Prompt-Id: 56 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+56%22&type=commits) | 自动健康检查发现 CodexRadar 首页恢复重置雷达，将 reset 研判映射到菜单并发布新版。 |
| 57 | [122ccdf](https://github.com/WineChord/codex-radar/commit/122ccdf), [`Prompt-Id: 57 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+57%22&type=commits) | 自动健康检查发现 CodexRadar 新增重置卡过期时间自查 prompt，将社区知识映射到菜单并发布新版。 |
| 58 | [e85ba9a](https://github.com/WineChord/codex-radar/commit/e85ba9a), [`Prompt-Id: 58 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+58%22&type=commits) | 下拉菜单增加手动查询并缓存重置卡过期时间。 |
| 59 | [2671ebe](https://github.com/WineChord/codex-radar/commit/2671ebe), [`Prompt-Id: 59 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+59%22&type=commits) | 重置雷达长摘要支持点击查看全文。 |
| 60 | [df7d08a](https://github.com/WineChord/codex-radar/commit/df7d08a), [`Prompt-Id: 60 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+60%22&type=commits) | 重置卡过期查询改为默认低频自动刷新，并优化失败提示。 |
| 61 | [555ffc9](https://github.com/WineChord/codex-radar/commit/555ffc9), [`Prompt-Id: 61 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+61%22&type=commits) | 菜单内摘要/说明/错误等长文本统一支持点击展开全文。 |
| 62 | [7316af2](https://github.com/WineChord/codex-radar/commit/7316af2), [`Prompt-Id: 62 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+62%22&type=commits) | 全文入口只在实际渲染截断时显示。 |
| 63 | [bc88010](https://github.com/WineChord/codex-radar/commit/bc88010), [`Prompt-Id: 63 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+63%22&type=commits) | 自动健康检查发现 CodexRadar 首页新增公告，将公告同步到菜单。 |
| 64 | [107e526](https://github.com/WineChord/codex-radar/commit/107e526), [ca052c5](https://github.com/WineChord/codex-radar/commit/ca052c5), [`Prompt-Id: 64 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+64%22&type=commits) | 发布周额度恢复提醒二次确认修复，并同步文档和 release 包。 |
| 65 | [c0e0a37](https://github.com/WineChord/codex-radar/commit/c0e0a37), [`Prompt-Id: 65 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+65%22&type=commits) | 修复 Codex 二进制定位 fallback，恢复本机额度显示。 |
| 66 | [e7dfb54](https://github.com/WineChord/codex-radar/commit/e7dfb54), [`Prompt-Id: 66 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+66%22&type=commits) | 自动健康检查发现 CodexRadar 官方窗口 action 变更，修复速蹬漏报。 |
| 67 | [53d5ae0](https://github.com/WineChord/codex-radar/commit/53d5ae0), [`Prompt-Id: 67 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+67%22&type=commits) | 自动健康检查发现 CodexRadar 社区知识卡结构变更，兼容指南卡并修正菜单语义。 |
| 68 | [3592eeb](https://github.com/WineChord/codex-radar/commit/3592eeb), [`Prompt-Id: 68 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+68%22&type=commits) | 自动健康检查发现 CodexRadar 新增 Fast 雷达，将公开性能对比映射到菜单。 |
| 69 | [`Prompt-Id: 69 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+69%22&type=commits) | 每日巡检发现 CodexRadar 新增智力效率矩阵与动态数据源，补齐全模型配置并修复首页兜底。 |
| 70 | [`Prompt-Id: 70 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+70%22&type=commits) | 增加严格默认关闭、显式授权并经过离线编排验证的重置卡到期保护。 |
| 71 | [`Prompt-Id: 71 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+71%22&type=commits) | 把负数超用差值改成无符号“超用 33%”，并同步解释文案和截图。 |
| 72 | [`Prompt-Id: 72 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+72%22&type=commits) | 修复正常系统校时误关到期保护，并全面核对时钟、多进程和未决对账状态。 |
| 73 | [`Prompt-Id: 73 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+73%22&type=commits) | 每日巡检发现 CodexRadar 新增场景推荐与降智预警，将实时智能洞察紧凑映射到菜单。 |
| 74 | [`Prompt-Id: 74 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+74%22&type=commits) | 每日巡检修正临时公告缺席时的 live contract 误报，恢复可靠发布检查。 |
| 75 | [443fb42](https://github.com/WineChord/codex-radar/commit/443fb424b57de0b6ecf44584a859b8dd666c3c74), [`Prompt-Id: 75 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+75%22&type=commits) | 把 README 重构为用户优先的产品首页，并固化 README、Prompt History 与自动 Git 收尾的仓库维护边界。 |
| 76 | [661c997](https://github.com/WineChord/codex-radar/commit/661c9978b29ec28e8a85726205a5b2960c81e257), [`Prompt-Id: 76 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+76%22&type=commits) | 将“到期保护”改成直观的“重置卡到期前自动使用”，统一菜单、状态、通知、文档和截图。 |
| 77 | [e067f5e](https://github.com/WineChord/codex-radar/commit/e067f5e6c5a2b424511d2defdd27a8a74c89e314), [`Prompt-Id: 77 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+77%22&type=commits) | 将核心额度与 Codex IQ 前置、低频信息默认折叠，并固化 Issue/PR 的证据化维护流程。 |
| 78 | [bf6d6c4](https://github.com/WineChord/codex-radar/commit/bf6d6c4b211e3a158ccd57f8cc986db94c1a984f), [`Prompt-Id: 78 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+78%22&type=commits) | 修复全部模型 IQ 表格在较大字号下拆分通过数值的问题，并增加全字号列宽回归检查。 |
| 79 | [acee3fb](https://github.com/WineChord/codex-radar/commit/acee3fb5a403a99a4b0600090aa88bd056f91218), [`Prompt-Id: 79 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+79%22&type=commits) | 将多模型表格可读性修复作为 v0.1.58 发布，并让下载后的 SHA256 清单可直接校验同目录资产。 |
| 80 | [7ca9744](https://github.com/WineChord/codex-radar/commit/7ca9744566bf9862f9f7d54a67d2c6a1ebf811f1), [ead074c](https://github.com/WineChord/codex-radar/commit/ead074c1e9116a9ea027e7ff7fc1efb7b3b3cf06), [`Prompt-Id: 80 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+80%22&type=commits) | 保留核心信息优先的默认层级，并增加可持久化、可恢复且不会隐藏关键状态的菜单布局编辑。 |
| 81 | [be8c043](https://github.com/WineChord/codex-radar/commit/be8c043958cd1f7a7f59440faffe745c3318fbd5), [`Prompt-Id: 81 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+81%22&type=commits) | 将菜单布局自定义、持久化展开偏好和关键状态保护作为 v0.1.59 发布。 |
| 82 | [4997235](https://github.com/WineChord/codex-radar/commit/4997235ef34a09a088cacd1ccaaaa93dba3aa77a), [`Prompt-Id: 82 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+82%22&type=commits) | 让布局编辑器统一管理顶层模块和可折叠子项，并将该改进作为 v0.1.60 发布。 |
| 83 | [869337b](https://github.com/WineChord/codex-radar/commit/869337b9a93dfe95cb8aa49eb7d236b5f5cf8c41), [`Prompt-Id: 83 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+83%22&type=commits) | 用一次性、可关闭的轻提示提高布局编辑器的可发现性，并将该改进作为 v0.1.61 发布。 |
| 84 | [52ce48e](https://github.com/WineChord/codex-radar/commit/52ce48e4f4a593040d0f960f56be9f1e15d533ba), [820a74c](https://github.com/WineChord/codex-radar/commit/820a74c139fc95c13ce89cc1605b59b300a3856e), [`Prompt-Id: 84 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+84%22&type=commits) | 增加可逐点检查、保留重置与断档语义的本机周额度余量历史，并补充隔离逻辑、交互与视觉验证。 |
| 85 | [288f436](https://github.com/WineChord/codex-radar/commit/288f436a94cc624c38634e42149be6e690c8f886), [`Prompt-Id: 85 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+85%22&type=commits) | 让布局编辑器统一控制模块与子项是否显示，同时保留后台能力、默认折叠和关键状态保护。 |
| 86 | [528cbe3](https://github.com/WineChord/codex-radar/commit/528cbe3e8ce2bba36794df0b437d47bc06df55af), [`Prompt-Id: 86 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+86%22&type=commits) | 将布局编辑器的显示与默认展开选项收进对应标题行，降低滚动和视觉噪声。 |
| 87 | [`Prompt-Id: 87 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+87%22&type=commits) | 将额度历史、布局显示控制与紧凑单行编辑器作为 v0.1.62 正式发布。 |
| 88 | [`Prompt-Id: 88 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+88%22&type=commits) | 例行兼容检查发现 CodexRadar 更新重置雷达卡片结构，恢复状态、结论和说明解析并加强在线契约验证。 |
| 89 | [`Prompt-Id: 89 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+89%22&type=commits) | 修复升级或重启后独立会话无登录态导致额度未知的问题，优先复用当前用户已登录的 Codex 受管会话，并保留安全回退。 |
| 90 | [`Prompt-Id: 90 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+90%22&type=commits) | 根据本机崩溃证据修复 Codex 子进程提前关闭输入通道时的应用退出，将断连转为可恢复错误并增加确定性回归验证。 |
| 91 | [7a12079](https://github.com/WineChord/codex-radar/commit/7a120794b402b3fa12c8b0ab91bdfad7c34ebc2a), [`Prompt-Id: 91 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+91%22&type=commits) | 将降智预警对齐到当前 24 / 48 小时均值口径，保留旧格式兼容，并加强双语多字号验证。 |
| 92 | [f6edbc0](https://github.com/WineChord/codex-radar/commit/f6edbc0aad3abb92cc90d14af85c3f7edcad3cd2), [`Prompt-Id: 92 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+92%22&type=commits) | 让本机额度读取从短暂网络或连接中断中有界恢复，保留最近有效结果并避免旧刷新覆盖新状态。 |
| 93 | [`Prompt-Id: 93 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+93%22&type=commits) | 发送前会话中断时保留原有显式授权并自动重新核对后重试，同时持久化不含敏感标识的安全关闭原因与时间。 |
| 94 | [`Prompt-Id: 94 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+94%22&type=commits) | 例行兼容检查对齐 CodexRadar 当前社区知识卡，补齐图片说明和官方指南链接，并将已下架的重置雷达视为可选模块。 |
| 95 | [`Prompt-Id: 95 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+95%22&type=commits) | 例行兼容检查对齐 CodexRadar 新版官方重置公告结构，恢复标题、时间、说明和安全来源链接。 |
| 96 | [`Prompt-Id: 96 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+96%22&type=commits) | 例行兼容检查对齐 CodexRadar 当前 Fast 雷达结构，恢复速览摘要与测试方法解析。 |
| 97 | [`Prompt-Id: 97 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+97%22&type=commits) | 例行兼容检查对齐 CodexRadar 当前重要公告结构，保留多段正文并安全解析同源图片链接。 |
| 98 | [ff69e39](https://github.com/WineChord/codex-radar/commit/ff69e3905863a41465746f6db56b0d61bbcd3d9d), [`Prompt-Id: 98 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+98%22&type=commits) | 补齐云端 macOS 双架构测试、通用安装包校验与发布草稿流程；兼容 Fast 雷达分档速度摘要。 |
| 99 | [19fba2f](https://github.com/WineChord/codex-radar/commit/19fba2f1079f07dd8b86adc38e47caf2b129d320), [`Prompt-Id: 99 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+99%22&type=commits) | 支持版本标签和 Actions 按钮正式发布，完整上传校验后发布 Latest，并保留验证与草稿模式。 |
| 100 | [`Prompt-Id: 100 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+100%22&type=commits) | 对齐服务端用量权限和支出限制，避免受限或权限未知时误报额度恢复。 |
| 101 | [`Prompt-Id: 101 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+101%22&type=commits) | 例行兼容检查对齐 Fast 加速雷达卡片结构，恢复摘要、模型指标与测试方法解析。 |
| 102 | [`Prompt-Id: 102 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+102%22&type=commits) | 将已验证的用量状态和 Fast 雷达兼容性修复作为 v0.1.73 发布，并核验可下载安装资产。 |
| 103 | [`Prompt-Id: 103 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+103%22&type=commits) | 为只能更新分支的受信集成增加严格受限的正式发布入口，复用完整验证且不覆盖既有版本。 |

| 104 | [`Prompt-Id: 104 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+104%22&type=commits) | 兼容桌面应用新版内嵌 CLI，恢复本机额度读取并发布修复。 |

| 105 | [`Prompt-Id: 105 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+105%22&type=commits) | 自动发现 Codex 安装与内嵌 CLI，兼容应用移动及目录变化。 |

| 106 | [`Prompt-Id: 106 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+106%22&type=commits) | 稳定较慢 runner 上的异步额度保护回归测试，同时保留完整业务断言。 |

| 107 | [`Prompt-Id: 107 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+107%22&type=commits) | 将评分条目存在但尚无投票视为正常空状态，避免实时契约误报。 |

| 108 | [cd7b8a7](https://github.com/WineChord/codex-radar/commit/cd7b8a7), [de9d2be](https://github.com/WineChord/codex-radar/commit/de9d2be), [`Prompt-Id: 108 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+108%22&type=commits) | 跟随 CodexRadar 智能洞察迁移到当前同源接口，恢复场景推荐与降智预警。 |

| 109 | [aecba25](https://github.com/WineChord/codex-radar/commit/aecba25), [a0b6047](https://github.com/WineChord/codex-radar/commit/a0b6047), [`Prompt-Id: 109 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+109%22&type=commits) | 自动重建凭证过期的独立额度连接，并区分保存的额度与实时数据。 |
| 110 | [`Prompt-Id: 110 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+110%22&type=commits) | 完成额度连接恢复、洞察故障降级、验证与发布。 |
| 111 | [628b62a](https://github.com/WineChord/codex-radar/commit/628b62a) | 断网额度缓存、成功时间与重启恢复。 |
| 112 | [`Prompt-Id: 112 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+112%22&type=commits) | 对 GitHub 草稿与资产的短暂可见延迟进行有限重试，减少可恢复的首次发布失败。 |
| 113 | [`Prompt-Id: 113 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+113%22&type=commits) | 兼容 Fast 雷达当前定义列表形式的测试方法与新增标记，保持实时契约有效。 |
| 114 | [`Prompt-Id: 114 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+114%22&type=commits) | 将已验证修复准备为 v0.1.78，并完成正式发布门禁与产物核验。 |
| 115 | [`Prompt-Id: 115 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+115%22&type=commits) | 兼容 Fast 雷达三档表格，恢复 Standard 到 Fast 的模型指标与摘要，并在验证后发布。 |
| 116 | [`Prompt-Id: 116 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+116%22&type=commits) | 兼容额度雷达 schema 3 套餐矩阵，保留旧版额度等价值格式并恢复实时契约。 |
| 117 | [`Prompt-Id: 117 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+117%22&type=commits) | 将 Fast 与额度雷达兼容修复准备为 v0.1.79，并完成正式发布门禁与产物核验。 |
| 118 | [`Prompt-Id: 118 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+118%22&type=commits) | 已有额度正常显示，连接在后台自动恢复。 |
| 119 | [`Prompt-Id: 119 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+119%22&type=commits) | 基于近期消耗速率的额度用尽时间预估。 |
| 120 | [`Prompt-Id: 120 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+120%22&type=commits) | 发布额度用尽时间预估版本。 |
| 121 | [`Prompt-Id: 121 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+121%22&type=commits) | 放宽额度预估对记录完整性的要求。 |
| 122 | [`Prompt-Id: 122 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+122%22&type=commits) | 兼容旧 Fast 雷达迁移后的全站实时均速表。 |
| 123 | [`Prompt-Id: 123 commits`](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+123%22&type=commits) | 将全站实时均速兼容修复准备为 v0.1.83，并完成正式发布门禁与产物核验。 |
| 124 | [Prompt-Id: 124 commits](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+124%22&type=commits) | 已有数据时正确显示就绪状态，并明确更新时间与获取失败。 |
| 125 | [Prompt-Id: 125 commits](https://github.com/WineChord/codex-radar/search?q=%22Prompt-Id%3A+125%22&type=commits) | 自动更新失败时恢复旧版。 |

## Prompts

### 1. 初始想法

```text
https://codexradar.com/

你读读这个网站，看看我们能在上面做一个什么辅助或者应用之类的，能让我们在 codex 界面什么地方或者是 mac 上什么地方或者是怎么样，能够非常及时地得到应该“速蹬“以及 limit 确实发生了 reset（而不是需要我自己去看当前的剩余额度这样），你发挥你的想象力，怎么才是最方便最佳的做法？
```

### 2. 菜单栏 app、IQ 和产品设计

```text
macOS 菜单栏常驻小工具 这个开发需要什么东西吗？本地环境你看支持开发吗？以及开发完了之后，本机支持运行吗（不需要发布就能运行是吧）。对了，IQ 那个我感觉也可以利用起来，这个页面能利用的并且比较友好的，我感觉是不是都可以尝试利用下，好好做做产品设计
```

### 3. 周额度百分比

```text
我还想让状态栏常驻显示我现在的 week 剩余的 token 百分比，把这个也加上吧
```

### 4. 开始实现

```text
那你设计产品和实现，好好搞吧，用 git 做管理，直接在当前项目做各种 git add commit 直接 push 到 main 分支上。
```

### 5. Credit、release 和本机安装

```text
对了，把那个 https://codexradar.com/ 链接都带上，搞上鸣谢之类的，该 cite 的都 cite，push to main，对了，可以搞 release 啥的，release 能安装的包让用户直接安装使用。你直接在我现在的机器上直接尝试帮我安装好？并自己调试调试看看效果啥的是否符合预期？
```

### 6. 状态栏要更紧凑

```text
感觉有些东西都挡住了。而且感觉状态部分太占地方了，可不可以直接就是显示 97%/75/低 这种，然后加上合理美观高可读的颜色

[附图：状态栏和下拉菜单 UI 反馈截图，原始图片路径已隐去]
```

### 7. 字体、图标、速蹬强调和 README 截图

```text
然后下拉的字体感觉也有点小，改大一点，并且看看怎么可以调节。以及这个 macos app 的图标太没有辨识度了。。。。你看看怎么优化一下？你不是有图片生成工具吗？发挥你的聪明才智，生成一个极具美感符合 macos 设计的 app 图标。对了，需要速登的时候你要不要搞个什么全红醒目提示的效果啥的（可以手动关，也可以默认自动过合理的时长关掉（比如确实 reset 或者确实不会提前 reset 等）），或者你用第二张截图的那个作为 macos app  的图标？你看看怎么合适怎么来？第三张截图里面中间这种红色总感觉有点跳。。。对了此外，有没有办法让我怎么 debug 就是手动触发看一下假如变成速登啥的具体效果会是啥样子？对了对了，你可以把这个 app 的状态栏以及点击之后的下拉栏啥的内容做截图，放到 github readme 里面明显的地方来吸引用户（之后有任何 UI 更新都动态更新截图）？此外就是下拉里面是不是要在比较靠上的地方就告诉用户这是三个值都是啥意思，尤其中间是表示 IQ，不在开始就标注下用户可能不知道状态栏这三都是啥意思

[附图：macOS app 图标、状态栏图标和颜色反馈截图，原始图片路径已隐去]
```

### 8. 双语、按钮说明和可配置项

```text
下面这一排按钮也没有说明是表示什么意思的，此外就是感觉这些按钮是不是比例不太美观？你看呢？对了支持下切换中英文双语呗，默认中文，然后中文的时候除了一些英文术语确实用英文非常方便，通用描述用中文就好。对了像状态栏的不同状态，你也都截图放到 readme 里面展示效果，比如正常啥样子，速登的时候会显示的效果等（要放声音吗？是不是可以默认不放声音，可以让用户开启？），展示不同阶段都是什么样子的。对了，支持下状态栏可以选择显示这三个指标中的哪几个，比如用户可以选择只显示 97%/低 这种，灵活一点，但是也要好用一点，用户友好一点。对了，里面下拉的展示的东西要尽可能地清晰易懂，让用户能够很好地理解，降低使用门槛，就是一看就能懂的那种。然后各种可以做更改可以配的地方可以适度地放出来让用户能自己改改配置等，也先不用太复杂，关注用户好用易用易懂非常清晰明了。

[附图：底部按钮区域反馈截图，原始图片路径已隐去]
```

### 9. 状态栏截图、XL 字体和自动更新

```text
你把这几个实际展示在 status line 上的效果截图放到 readme 里呗，避免用户以为会在 status bar 上面占据过大的空间。此外就是这里的第四章节图字体切换成 XL 之后，整体感觉不太协调不太美观，好好修修。此外，加个自动更新版本的功能？可以选择是否自动更新，默认选择“是”，自动更新的话就是检查有最新版本就会直接更新到最新版本（不用用户点确认以及感知之类的，然后有地方可以点击查看 changelog 啥的，并且跳转到 github 啥的（求 star 啥的你懂的）），然后也可以手动点击哪里触发更新啥的。你懂，都好好做做

[附图：不同状态栏样式和 XL 字体布局反馈截图，原始图片路径已隐去]
```

### 10. 中英文 README 和安装 prompt

```text
github 上搞成中英文 readme，点击可以切换，默认中文。对了，在 readme 很开头的地方可以直接教用户怎么让 codex 帮他装我们当前的这个项目（直接让用户把某个什么 prompt 复制给 codex 然后执行（需要让 codex 有一些对应的权限）），中文的时候显示中文 prompt，英文的时候显示英文的 prompt，然后 readme 里面的各种截图也用对应语言的。最好是实际的跑起来之后在 mac 系统上的截图。。。。你懂。。。。尤其是我给你的截图里面展示的，最好是真实的 status bar 里面的对应状态的截图。。。千万不要自己手画，只展示我们本身的 status bar 就行了，就是最多那三个数字，右边的那些其他的其实不需要展示

[附图：README 截图展示方式反馈图，原始图片路径已隐去]
```

### 11. README 开头给足 CodexRadar credit

```text
在 readme 开头就给满 credit 给 https://codexradar.com/ ，不要说什么无需打开之类的话你懂的（懂？）
```

### 12. 全量中英文截图和尺寸维护

```text
这种相关的中英文截图全量带上吧并实时维护？现在已经有的 status bar 的截图我非常满意，就不需要动了，整体的这个界面中英文啥的最好截图带到 readme 里面，并且注意尺寸长宽高等你懂

[附图：完整菜单截图反馈图，原始图片路径已隐去]
```

### 13. 高清菜单截图和 HTTP 403 更新问题

```text
上一条那个，我建议你在我的高清的屏幕上去截图那两张中英文菜单图。此外你看看我现在给你的截图，更新失败显示 http 403 会是因为什么？现在自动更新的时间间隔是多少？有怎么测试过确实可以自动更新或者手动触发更新可以成功吗？比如你去发一个版本，然后在本机上试试更新的功能，看看能不能运行成功

[附图：更新失败 HTTP 403 截图，原始图片路径已隐去]
```

### 14. Reset 绝对时间和手动更新测试

```text
这里搞成不但显示几天后多少小时后，也同样显示具体的日期时刻吧。然后你顺便测测通过点击手动触发更新是否有问题。此外，好像开机更新会陷入循环，不断下载最新然后更新。。。。。

[附图：额度 reset 时间显示反馈截图，原始图片路径已隐去]
```

### 15. 更新失败 fallback

```text
我感觉也要做一些 fallback，避免出现因为一些原因更新失败的话反复退出重启这种 bug？对了，帮我确认下假如背景的自动更新触发的时候，因为一些原因失败的话，不会导致这个 status bar 出错退出就行了，你懂我意思？
```

### 16. 开源 prompt log

```text
现在我决定做非常彻底的开源，那就是把我们造这个项目我写给你的所有 prompt（包括我现在写的这条），也全部开源到这个仓库，并且要在 readme 里面给个显眼的引用位置，标注一下算是博大家一个开心哈哈哈，你懂我意思？懂？好好揣摩我想要干什么，好好干！直接 push to main！对了，要注意隐去一些可能导致安全问题的一些东西，并且只记录包含我直接给你发的给你写的 prompt。对了，时间信息可以隐去不要带（你懂吗？你懂的）。
```

### 17. Prompt 和 commit 一一映射

```text
对了，还要记上这样一个点，以后每个 commit 或者啥东西，也都把对应的 prompt 给带到仓库那个记录 prompt 的地方（并和实际的 commit 做一一映射）
```

### 18. Commit 映射要可点击

```text
commit 要求是可以点击的链接
```

### 19. 菜单里加 PROMPTS.md 跳转

```text
这里把 prompts.md 也带上能点击跳转的？
```

### 20. CodexRadar 数据格式同步 skill、IQ 修复和发版检查

```text
数据格式等有更多的信息更新，你可以再看看怎么和最新的网站各种数据对齐。这样，我们搞一个 skill 存在当前 repo 中吧，这个 skill 的能力就是当你执行这个 skill 的时候，可以自己去对应的网站 https://codexradar.com/ 上去看最新的数据格式等是否有什么变化之类的或者是否网站功能本身有什么增加之类的，然后把相关的东西更新映射到我们的现在这个 mac 控件上。这次版本更新后，中间的 IQ 好像显示有问题。你每次发版之前都要系统查一下整体的效果看看是否有异常。懂？

[附图：CodexRadar IQ 62.5 与菜单栏 IQ 显示 -- 的反馈截图，原始图片路径已隐去]
```

### 21. 状态栏 IQ 默认整数并可切换小数

```text
我感觉 status bar 展示可以默认做整数截断以节约空间，然后点击下拉里面可以展示精确值。（给选项让用户可以切换 status bar 显示精确的小数数字？默认截断只显示整数）
```

### 22. 精简 Codex 安装 prompt

```text
我感觉是不是可以极致精简一下仓库里的自然语言安装的指令？你要考虑的对象是 codex，他是非常聪明的，你应该不需要写很多 prompt？懂？但是也要确保安装任务能够完成
```

### 23. 状态栏可选 5h 短窗

```text
实现这个需求：状态栏显示的内容多加一个 5h 短窗的[旺柴]，默认不打开，可以手动打开

[附图：状态栏显示开关区域反馈截图，原始图片路径已隐去]
```

### 24. 极致精简下载安装 prompt

```text
用于下载安装的 prompt 是否还能更加简短，达到极致的 token efficiency，同时保证执行不会有任何问题
```

### 25. 功能检查、修复和发版

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。
```

### 26. Reset 顶部状态文案不清晰

```text
这个是啥意思？我感觉是不是不很清晰理解这个“已确认”具体说的是啥？

[附图：顶部状态显示“limit reset 已确认”的反馈截图，原始图片路径已隐去]
```

### 27. 顶部状态里的“更新”不清晰

```text
“已记录 reset” 然后有个 “更新 xxx 时间” 我感觉这个“更新”非常难理解，你觉得用户好理解吗？就整个这里到底要表达什么？搞的清晰易懂一点好不好？

[附图：顶部状态显示“CodexRadar 已记录 reset / 更新 时间”的反馈截图，原始图片路径已隐去]
```

### 28. 直接显示上次 reset 时间

```text
我感觉你就直接说，上次 reset 时间是 xxxx，这样不就是最清晰的吗
```

### 29. 底部工具栏增加 GitHub 跳转

```text
这个地方是不是可以加一个跳转到 github 的类似的按钮，方便 github 跳转

[附图：底部工具栏按钮区域反馈截图，原始图片路径已隐去]
```

### 30. 状态栏高级压缩选项

```text
我感觉现在 status bar 他占的空间是不是有点大，有没有什么办法可以去这样做一些调节，比如在配置或者什么里面去调左右的间距？然后把 seperator 调成极窄空格或者什么样，以及中间的 IQ 数值可以选择怎么除以 10 之后进行展示？还有什么能够缩减 status bar 的空间的做法？并且不损害好用程度的啥的，你都给我加到高级 option 里（点开才能看，要不然太复杂了？），然后整体默认还是现状不变，避免影响到用户，你懂我意思？本地好好测测效果啥的。

[附图：状态栏宽度反馈截图，原始图片路径已隐去]
```

### 31. 周额度用量节奏建议

```text
我认为可以再加一个建议今天使用到百分之多少的显示计数，以鼓励每天均匀使用，可以搞一个规则，比如七天均分，或者是按照已经 reset 之后过了多长时间和下一次 reset 时间之间的比例，来算当前最佳应该消耗到的百分比，这种感觉，然后策略可选等等，你懂我意思？好好搞。
```

### 32. 用量节奏应显示建议剩余

```text
这里一行放不完吗？此外我想着是显示的是现在应该用的剩余的量你懂我什么意思吗？就是经过计算，我现在应该还剩 80%，然后我实际剩 90%，这样我就知道我最好可以多用一点，你懂我在说什么吗？你看看这个东西能不能非常清晰易懂地表达到产品功能上，你懂我意思？

[附图：状态栏含义区块换行，以及“节奏 0%”含义不清的反馈截图，原始图片路径已隐去]
```

### 33. 默认折叠的策略说明切换

```text
搞一个默认折叠的下拉框来让用户可以切换展示的策略？并详细描述每个策略具体是个啥意思，一定要容易懂，清晰易懂，你懂我意思吗
```

### 34. 设计更多应剩策略

```text
好好想想设计设计都可能有哪些用户想要使用的策略等等，好好设计实现
```

### 35. README 靠前增加 News

```text
我感觉 readme 里面靠前的地方是不是得搞一个什么 news，宣传一下我们新加的功能，加一下小截图之类的（避免篇幅过长可以默认折叠到 details 里面之类的）
```

### 36. 应剩策略无法切换

```text
哥，你这个策略根本点击不动好不好？切换不了策略啊？

[附图：应剩计算策略面板里下拉策略无法点击切换的反馈截图，原始图片路径已隐去]
```

### 37. 折叠区标题整行可点击

```text
我想让所有的那种默认折叠的下拉菜单，点击文字也能做展开，而不是现在这样必须精确点击左边的那个箭头，你懂？
```

### 38. README News 补重点功能

```text
可以往前挑重点功能多写点 news 吧

[附图：README News 目前只有一条最新功能的反馈截图，原始图片路径已隐去]
```

### 39. Prompt Log 也算 News

```text
然后这个可以算做 news 中的一条？

[附图：README 中“Prompt 也开源了”章节的反馈截图，原始图片路径已隐去]
```

### 40. 删除重复 Prompt Log 章节

```text
那这一部分是不是可以删掉了

[附图：README 中“Prompt 也开源了”章节已被 News 覆盖的反馈截图，原始图片路径已隐去]
```

### 41. 显示 Star 数量

```text
可以，你搞吧

[附图：关于不要直接点 Star、改成显示 Star 数的讨论截图，原始图片路径已隐去]
```

### 42. GitHub 入口不显示 Star 数

```text
不显示 star 数了吧，把 star 数改成 Github ？
```

### 43. 调试预览默认折叠

```text
这里感觉可以默认折叠

[附图：菜单底部“调试预览”区域占用高度的反馈截图，原始图片路径已隐去]
```

### 44. 健康检查与 CodexRadar 首页 fallback

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。
```

### 45. 与 CodexRadar 模型质量方向对齐

```text
你重新看下 https://codexradar.com/ ，好像所谓的速登窗口没有了，那我们也与时俱进一下吧。
```

### 46. 自动健康检查与实际网页能力对齐

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。
```

### 47. 自动健康检查发现速蹬窗口与刷新问题

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。
```

### 48. 周额度低余额通知过快

```text
这个弹窗频率感觉太快了吧

[附图：macOS 通知“Codex 周额度偏低 / 当前周额度剩余 24%”的反馈截图，原始图片路径已隐去]
```

### 49. 工作日应剩策略疑似低估

```text
感觉这里工作日计算方式可能有 bug，下次重置是 25号 10 点，那么从今天（含）开始撑死 4 + 10/24 个工作日，怎么会建议只用 5%，即使算上端午好像也不太对。看看这个问题？

[附图：应剩计算策略中“工作日”被选中、以及菜单显示“建议剩余 95% / 窗口已过 4%”的反馈截图，原始图片路径已隐去]
```

### 50. 中国节假日/调休覆盖

```text
可以，我完全同意你的说法，搞吧，那个（使用中国节假日/调休）选项可以默认打开
```

### 51. 自动健康检查发现复合预测等级

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。
```

### 52. 自动健康检查发现多模型 IQ

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。
```

### 53. 自动健康检查发现 reset payload 缺少 IQ

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。
```

### 54. README News 历史版本总折叠

```text
这里我感觉应该有一个最大历史的折叠，要不然会越来越长？你看呢

[附图：README News 区域版本历史过长的反馈截图，原始图片路径已隐去]
```

### 55. 自动健康检查发现 CodexRadar 额度雷达

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。
```

### 56. 自动健康检查发现 CodexRadar 重置雷达

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。
```

### 57. 自动健康检查发现 CodexRadar 社区知识

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请务必完全超级充分地挖掘 https://codexradar.com/ 网站提供的能力并进行充分的使用，但要保证用户产品第一位的体验，超级好用易用美观清晰直观，你是这个世界上最伟大的产品经理。
```

### 58. 手动查询重置卡过期时间

```text
我想在上面做个功能能展示我的重置卡的每个的过期时间，就是在下拉界面合适的地方展示，这个可能就是需要用户点击一个什么按钮之类的，然后我们的这个小组件去执行一些什么逻辑进行获取，然后再展示上去？就是不要默认去执行，需要点击一下然后执行这种感觉，我估计是执行 codex，带上一些 prompt 然后让他返回非常结构化的输出（缓存到我们的某些 state 里？），然后我们去解析结构化输出然后展示到页面上，然后后面就可以显示缓存数据，除非用户手动再进行点击更新，点击的时候应该有状态显示在执行什么，因为一般可能需要的时间比较长（毕竟要执行 codex，codex 要执行各种操作），这种感觉？
```

### 59. 长消息点击查看全文

```text
像这种消息等是不是可以做一个点击一下就能查看全文之类的。。

[附图：CodexRadar 重置雷达路径卡片和原因摘要被省略号截断的反馈截图，原始图片路径已隐去]
```

### 60. 重置卡默认自动查询

```text
诶，我感觉好像查询重置卡这个默认开启好像也是 ok 的？没有我之前想象的那样敏感好像，你觉得呢？要不为了方便使用，默认开启啥的，然后假如因为一些原因啥的查询失败了或者怎么样，也要有非常友好的提示之类的，要全面注重用户体验。然后这个功能感觉可以好好宣传，我感觉还是解决了痛点的。你看呢？
```

### 61. 类似长文本统一点击查看全文

```text
这里你不搞点击展示全文吗，我感觉你要自查很多类似的地方吧，并且保证未来增量的这种类似的场景也都加上点击展开全文这种能力？记住这一点

[附图：Prediction 预测摘要被省略号截断的反馈截图，原始图片路径已隐去]
```

### 62. 全文入口只在实际截断时显示

```text
有些本身已经就是全文了吧，以及像第二个图这里感觉展开之后也没有多少，那需要搞那种折叠吗，你感觉呢？就是默认可以展开全的就不要有展开全文这种需要点击的，然后默认适合不展示全的才有，就是有个动态的，否则可能就是默认全文都是有展示的，然后还会有一个点击展开这种？

[附图：Quota Radar 总结已完整显示但仍出现“全文”入口，以及 Prediction 展开后变化不大的反馈截图，原始图片路径已隐去]
```

### 63. 自动健康检查发现 CodexRadar 首页公告

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请务必完全超级充分地挖掘 https://codexradar.com/ 网站提供的能力并进行充分的使用，但要保证用户产品第一位的体验，超级好用易用美观清晰直观。仓库的 README 等相关文档要始终保持最新，和实现与提供的功能能力对齐。
```

### 64. 自动健康检查发布周额度恢复提醒修复

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请务必完全超级充分地挖掘 https://codexradar.com/ 网站提供的能力并进行充分的使用，但要保证用户产品第一位的体验，超级好用易用美观清晰直观。仓库的 README 等相关文档要始终保持最新，和实现与提供的功能能力对齐。
```

### 65. 本机额度显示异常

```text
查一查？好像显示有问题

[附图：状态栏和 Codex 额度卡显示 -- / unknown 的反馈截图，原始图片路径已隐去]
```

### 66. 自动健康检查发现官方窗口 action 变更

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请务必充分挖掘 https://codexradar.com/ 网站提供的能力并进行充分使用，但要保证用户产品第一位的体验，好用易用美观清晰直观。仓库的 README 等相关文档要始终保持最新，和实现与提供的功能能力对齐。
```

### 67. 自动健康检查发现 CodexRadar 社区知识卡结构变更

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请充分挖掘 https://codexradar.com/ 网站提供的能力并进行充分使用，但要保证用户产品第一位的体验，好用易用美观清晰直观。仓库的 README 等相关文档要始终保持最新，和实现与提供的功能能力对齐。
```

### 68. 自动健康检查发现 CodexRadar Fast 雷达

```text
检查下目前各种功能是否正常，有异常的就进行修复然后自己测试 review 并发布新版本。如果功能都没有问题，那就什么都不做。在保证你做的各种效果的基础上，尽你可能地提高 token efficiency。查看 https://codexradar.com/ 实际网页功能，做一些改进和功能对齐，保持和网站能力的与时俱进。假如有修复的问题或者特性变更等，你要在会话里向我详细汇报。请充分挖掘 https://codexradar.com/ 网站提供的能力并进行充分使用，但要保证用户产品第一位的体验，好用易用美观清晰直观。仓库的 README 等相关文档要始终保持最新，和实现与提供的功能能力对齐。
```

### 69. 每日巡检发现 CodexRadar 智力效率矩阵

```text
对 codex-radar 做每日自主产品与工程巡检：先保护工作区并核对仓库和发布约束，再实际操作 https://codexradar.com/ 的主要用户路径，以线上证据对照实现。只有发现可复现问题或明确、高价值的功能/体验对齐机会时才做最小完整改进，补充测试、同步文档并严格 review；关键检查未通过不得发布。没有问题或值得发布的改进时不修改、不提交、不发布。
```

### 70. 重置卡到期保护

```text
设计并实现一个重置卡到期保护功能：严格默认关闭，只有用户显式开启并确认后，才会在目标卡临近过期时尝试使用。不要用真实卡做测试；授权必须同时绑定当次可见的具体卡集合，每次真实尝试使用新的 Codex 会话复核身份与完整明细。通过可注入假服务、幂等重试、崩溃恢复、账号/workspace 变化、系统时钟变化和禁用竞态等离线场景，验证只会精确处理已授权目标卡。
```

### 71. 用量节奏超用语义

```text
用量节奏在实际剩余低于建议剩余时，不要显示带负号的“已超用 -33%”；改为“超用 33%”，并同步优化标签、解释和中英文截图，让差值方向一眼可懂。
```

### 72. 到期保护时钟误报与整体修复

```text
到期保护突然提示“系统时间发生变化，或重启后无法证明时间连续”。请查清为什么会出现，全面检查整体逻辑，修复正常系统校时误报、状态可读性、多进程竞态和未决对账体验，充分测试后发布新版本。
```

### 73. 每日巡检发现 CodexRadar 智能洞察

```text
对 codex-radar 做每日自主产品与工程巡检：保护现有工作区，实际操作 CodexRadar 公开站点并对照仓库实现。只有发现可复现问题或明确、高价值的产品对齐机会时才做最小完整改进，补齐测试、文档和双语 UI 验证；关键检查通过后按现有流程发布，没有问题时不修改、不提交、不发布。
```

### 74. 每日巡检修复临时公告空状态

```text
对 codex-radar 做每日自主产品与工程巡检：先保护工作区并核对仓库和发布约束，再实际操作 CodexRadar 公开站点的主要用户路径并对照实现。只有发现可复现问题或明确、高价值的对齐机会时才做最小完整改进，补充测试、同步受影响文档并严格 review；关键检查通过后按现有流程发布，没有问题时不修改、不提交、不发布。
```

### 75. README 用户体验与维护边界

```text
把中英文 README 重构为面向用户的产品首页：安装入口保持醒目，News 只直接展示最新三条，其余历史统一折叠；README 不承载开发过程或需求记录。PROMPTS.md、对应映射维护和应用内 Prompts 入口作为独立的项目历史能力继续保留。将这些边界写入仓库规则，并在验证通过后自动精确暂存、提交和推送本仓库改动。
```

### 76. 重置卡到期前自动使用

```text
把“重置卡到期保护”改成更直观的“重置卡到期前自动使用”，让用户一眼知道它会在重置卡快过期时自动尝试使用。默认关闭、显式确认和安全核验机制保持不变，并统一菜单、状态、通知、中英文文档和截图。
```

### 77. 核心信息前置与社区维护

```text
把菜单重新组织为核心结果优先、补充信息渐进披露：本机额度、Codex IQ 和用量节奏先展示，公告、社区知识、雷达明细与低频设置默认折叠，同时保留关键告警和安全恢复入口。将克制、清晰的产品层级，以及 Issue 确认、修复、发布后关闭和 PR 集中评审的维护流程写入仓库规则与每日巡检。
```

### 78. 全部模型 IQ 表格单行可读

```text
修复“全部模型 IQ”表格在较大字号下把通过数（如 77/112）拆成两行的问题。IQ、通过和体感列应按 M/L/XL 的实际字体宽度稳定保持单行，并检查中英文展开态，避免同类窄列回归。
```

### 79. 发布多模型表格可读性修复

```text
将已经通过完整测试与中英文 M/L/XL 视觉验证的多模型 IQ 单行可读性修复作为 v0.1.58 发布，更新版本、双语说明、截图和可校验的 macOS 安装包；SHA256 清单应使用下载目录可直接解析的文件名。
```

### 80. 自定义菜单布局

```text
保留核心信息优先的默认菜单层级，将重置卡摘要放到常用信息附近，并提供显式的布局编辑入口。用户可以调整顶层模块顺序和默认展开状态，也可以恢复默认；选择应在重新打开菜单和重启应用后保留。全部模型 IQ 与洞察明细的展开选择同样需要持久化。紧急提示、连接错误、重置卡异常和更新失败不得被自定义布局隐藏；取消拖动不应保存临时顺序，并需提供上移、下移等无拖拽替代操作。
```

### 81. 发布自定义菜单布局

```text
将已完成并通过验证的菜单布局自定义功能发布为新版本，更新版本号、双语说明、截图和可校验的 macOS 安装包。
```

### 82. 模块内子项的默认展开

```text
让布局编辑器同时管理顶层模块和模块内的可折叠子项，为“全部模型 IQ”等子项提供清楚的默认展开设置。保留现有偏好，使用可复用的分层方式处理同类子项，并在完整验证后发布新版本。
```

### 83. 布局入口的一次性提示

```text
在面板底部为布局编辑器增加一次性、可关闭的轻提示。提示应直接进入布局编辑器；从提示或工具栏进入后不再重复显示，关闭选择需要持久化。保持关键内容优先，并在中英文和全部字号下验证后发布新版本。
```

### 84. 可交互的周额度余量历史

```text
为本机周额度增加余量历史：支持 24 小时、7 天和 30 天曲线，可在鼠标悬停或拖动时逐点查看数据，并如实保留重置跳变和采样断档。历史只记录真实观测，不补造此前数据；完成离线逻辑、交互和视觉验证，并提供可安全安装的本机构建。
```

### 85. 布局中的显示与隐藏

```text
让布局编辑器统一管理顶层模块和可折叠子项的显示状态。默认全部显示，额度历史默认折叠；隐藏后不占菜单空间，但数据记录、提醒和重置卡自动使用继续运行。需要处理的关键状态可以临时突破隐藏并展开，恢复默认布局时重新显示全部项目。
```

### 86. 紧凑的单行布局控制

```text
让布局编辑器更紧凑、安静：模块和子项的“显示”“默认展开”应尽量与各自标题保持在同一行，减少重复留白和滚动距离。完整保留文字标签、禁用状态、拖动与无拖拽排序入口，并验证中英文及全部字号下没有截断或误操作。
```

### 87. 发布额度历史与紧凑布局

```text
将已经通过完整测试和中英文 M/L/XL 视觉验证的额度历史、布局显示控制与紧凑单行编辑器发布为新版本。同步版本号、双语说明、截图和可校验的 macOS 安装包，并从公开 Release 重新下载验证。
```

### 88. 重置雷达结构兼容

```text
对 Codex Radar Sentinel 做例行兼容性维护：核对 CodexRadar 公共页面与数据源，修复经过验证的结构变化，保留旧格式兼容，并在通过完整测试后发布。
```

### 89. 升级重启后的本机额度登录态

```text
修复应用升级或重启后本机额度偶尔显示为未知的问题：优先复用 Codex 桌面版已经登录的当前用户受管会话，在它不可用时安全回退到独立本机 app-server。不得读取、复制或缓存登录凭证；离线覆盖握手、分帧、失败回退和写操作安全边界，并用真实登录态只读验证额度，不消耗重置卡。
```

### 90. 本机连接断开后的稳定性

```text
对 Codex Radar Sentinel 做例行稳定性维护：依据可验证的本机崩溃证据，修复 Codex app-server 输入通道提前关闭时的异常退出；将传输失败转为可恢复的连接错误，覆盖独立与受管会话，并在不触发真实重置卡消耗的前提下完成断连测试和发布。
```

### 91. 降智预警均值口径对齐

```text
对 Codex Radar Sentinel 做例行产品与兼容性维护：核对 CodexRadar 当前降智预警的数据字段、触发口径和公开展示，将菜单中的预警幅度对齐到 24 / 48 小时均值比较，同时保留旧格式回退。通过离线解析、实时契约和多字号双语界面检查后发布。
```

### 92. 本机额度网络故障恢复

```text
排查本机额度偶发连接错误：区分短暂网络波动、连接中断与真正的未登录状态。可恢复故障应进行一次有界的只读重试；持续失败时保留最近一次有效额度并给出简洁的自动恢复说明，不展示内部请求地址。旧刷新取消后不得覆盖新结果，并通过离线故障注入与真实只读请求验证，不能触发重置卡使用。
```

### 93. 重置卡发送前故障恢复

```text
加强重置卡到期前自动使用的发送边界：已经完整核对账号、卡片和时间后，如果本机会话在消费请求实际写出前中断，应确认本次没有发送，保留原有显式授权并从新的完整核对会话自动重试。账号变化、退出登录、卡片集合变化、时间连续性失效和不受支持的消费接口仍必须在写入前关闭。安全关闭的原因与时间应在本机持久化，重启后仍可解释，且不得保存原始账号、卡号或凭证。使用离线故障注入证明失败路径不会触发真实消费，再完成完整测试、双语界面验证和发布。
```

### 94. 社区知识卡与可选模块兼容

```text
对 Codex Radar Sentinel 做例行产品与兼容性维护：核对 CodexRadar 当前公开页面，完整同步社区知识卡中的文字指南、图片可访问说明和官方外部链接；公开页面已不再提供的重置雷达应作为可选模块自然隐藏，同时保留旧结构兼容。通过离线解析、实时契约、双语界面和发布包验证后发布。
```

### 95. 官方重置公告结构兼容

```text
对 Codex Radar Sentinel 做例行产品与兼容性维护：核对 CodexRadar 当前公开页面，兼容新版官方重置公告的分层结构，保留旧格式与正常空状态，并将标题、预计时间、说明和来源映射到现有渐进披露界面。外部来源只接受不含嵌入凭据的 HTTP / HTTPS 地址；通过离线解析、实时契约、双语界面和发布包验证后发布。
```

### 96. Fast 雷达当前结构兼容

```text
对 Codex Radar Sentinel 做例行产品与兼容性维护：核对当前公开 Fast 雷达结构，恢复速览摘要与测试方法解析，保留旧版结构兼容，并通过离线解析、实时契约、双语界面和发布包验证后发布。
```

### 97. 重要公告多段正文兼容

```text
对 Codex Radar Sentinel 做例行产品与兼容性维护：核对 CodexRadar 当前重要公告结构，完整保留标题和多段正文，并在安全解析同源图片来源的同时保持旧版公告兼容；通过离线解析、实时契约、双语界面和发布包验证后发布。
```

### 98. 云端 macOS 验证与发布准备

```text
为跨平台维护补齐云端 macOS 验证：测试 Apple 芯片与 Intel 架构，核对实时数据接口，修复可复现的兼容性问题，生成并验证通用安装包，保留双语界面检查产物，并提供不覆盖既有版本的发布草稿流程。
```

### 99. 简化正式版本发布

```text
提供便捷的正式发布入口：准备好版本与双语说明后，可通过版本标签或 Actions 按钮完成 macOS 验证、通用安装包上传与正式 Release 发布。安装包应在公开前完成下载校验，支持安全重试并保留草稿和只验证模式，不覆盖已发布版本。
```

### 100. 用量权限与恢复提醒兼容

```text
对齐 Codex app-server 的明确用量权限与支出限制信号：即使百分比仍有剩余，也应展示服务端报告的受限状态；权限未知或仍受限时不确认额度恢复。保留旧版接口兼容与已有二次确认，通过离线回归、实时接口和双架构 macOS 验证后整合修复。
```

### 101. Fast 加速雷达卡片结构兼容

```text
对 Codex Radar Sentinel 做例行兼容性维护：核对 CodexRadar 当前公开数据与页面结构，修复 Fast 加速雷达切换到卡片布局后摘要、模型指标和测试方法无法解析的问题，保留旧格式兼容，并通过离线回归、实时契约、双架构 macOS 构建、双语截图和安装包校验后整合修复；无需为例行维护发布新版本。
```

### 102. 发布已验证的兼容性修复

```text
将自上一稳定版以来已经完成并通过验证的 Codex 用量状态与 Fast 雷达兼容性修复发布为新的 patch 版本。同步版本号和双语变更说明，完整验证 macOS 双架构构建、实时契约、截图、通用安装包与 SHA256，并在正式发布后重新下载核验资产。
```

### 103. 受限分支正式发布入口

```text
为只能更新 GitHub 分支但无法直接触发工作流或创建标签的受信集成增加正式发布入口：发布分支必须精确指向当前 main，版本须与源码一致并强制使用正式发布模式；复用既有双架构、实时契约、安装包与下载校验，不得覆盖已发布版本。
```

### 104. 新版内嵌 Codex CLI 定位

```text
兼容 Codex 与 ChatGPT 桌面应用的新版内嵌 CLI 位置，保留旧版路径与显式配置的优先级，确保旧快捷链接失效及菜单栏环境缺少 CLI 路径时仍可读取本机额度。通过离线定位回归、真实只读额度请求、双语界面与双架构安装包验证后发布修复版本。
```

### 105. 自动发现 Codex 安装位置

```text
让本机 Codex 定位适应桌面应用更新：固定 CLI 路径不可用时，从 macOS 已运行和已登记的应用获取真实安装位置，在受限的应用包范围内依据 CLI 元数据或可执行文件发现程序，并在后续连接重新定位。保留显式配置优先级，同步 Codex 打开入口，并验证改名、移动、内部布局变化和搜索边界后发布。
```

### 106. 稳定异步额度保护回归

```text
修复额度保护编排测试在较慢的 Intel runner 上偶发失败的问题：等待产品状态完成真实异步转换，而不是把底层只读请求开始当作编排完成。保留剩余授权、到期时间、卡片数量和不触发消费等完整业务断言，并通过双架构 macOS CI 验证。
```

### 107. 模型评分正常空状态兼容

```text
对 Codex Radar Sentinel 做例行契约维护：模型评分端点已包含当前模型条目但暂时没有投票时，应保留“暂无评分”的正常空状态。实时验证仍须确认模型条目存在，并在有投票时要求有效平均分，避免正常空数据阻断完整 macOS 验证与打包。
```

### 108. 智能洞察接口迁移兼容

```text
对 Codex Radar Sentinel 做例行兼容性维护：CodexRadar 首页已将场景推荐与降智预警迁移到同源接口，而旧 API 路由返回明确的未找到错误。将应用、实时契约、双语数据来源和维护说明统一到当前公开接口，保留既有严格解码、缓存与隐私边界，并通过双架构 macOS、实时数据、截图和安装包验证后发布修复。
```

### 109. 登录失效与额度旧数据提示

```text
优化额度连接凭证过期的恢复：独立额度读取进程可能保留旧凭证，即使 Codex 桌面端仍可正常使用。先重建独立只读连接并重试一次；绑定账户的重置卡会话不自动重连。识别多行认证错误，提示检查连接与登录状态，避免误判桌面端已退出登录或暴露原始响应。保留上次额度以供参考，但明确标记未更新，菜单栏不再将旧额度显示为实时读数。完成验证后按发布门禁处理。
```

### 110. 连接恢复与发布收尾

```text
完善额度连接自动恢复并完成集成发布。洞察上游临时不可用时，应清楚显示服务状态与缓存标记，继续独立刷新本机额度；验证恢复、缓存保护和严格响应格式检查。通过双架构构建、界面、安装包及安装验证后发布，清理本次开发分支与临时产物。
```

### 111. 断网额度缓存与重启恢复

```text
在网络暂时不可用时继续显示上次额度与成功更新时间，明确标记缓存；将额度保存到本机，重启后恢复参考读数。连接恢复后自动刷新，成功后恢复实时状态。验证缓存读写、失败保护、重启及自动恢复，通过双语界面、双架构构建与安装包检查后发布。
```

### 112. 发布草稿可见性重试

```text
发布流程在 GitHub 新建草稿或上传资产后短暂未返回最新状态时，进行有限重试；仍严格拒绝重复 Release、冲突资产、错误标签与校验失败，避免短暂一致性延迟导致发布首次执行失败。
```

### 113. Fast 雷达方法定义列表兼容

```text
对 Codex Radar Sentinel 做例行兼容性维护：Fast 加速雷达把测试方法改为定义列表并为新模型增加标记后，完整解析方法与边界，避免把标记混入模型名；保留旧结构兼容，并通过离线回归、实时契约、双架构 macOS 构建、截图和安装包校验后整合修复。
```

### 114. v0.1.78 正式发布

```text
将已验证的 Fast 雷达方法定义列表兼容与发布草稿可见性重试作为 v0.1.78 patch 发布；同步应用、安装包、双语 README 与发布说明版本，通过当前 main 的完整 macOS 发布门禁后生成并核验正式 Release、Tag、ZIP、DMG 与 SHA256。
```

### 115. Fast 雷达三档表格兼容

```text
对 Codex Radar Sentinel 做例行兼容性维护：Fast 雷达改为 Standard、Fast、Ultrafast 三档表格后，恢复模型及 Standard 到 Fast 指标与摘要解析，保留旧卡片和方法说明兼容；通过离线回归、实时契约、双架构 macOS 构建、截图和安装包校验后发布修复。
```

### 116. 额度雷达套餐矩阵兼容

```text
对 Codex Radar Sentinel 做例行契约维护：额度雷达从旧版档位估算切换到 schema 3 套餐矩阵后，解析并展示套餐、月价、各模型周额度及 API 等价值，清楚保留近似参考与非本机剩余额度语义；继续兼容旧格式，并通过离线回归、实时契约、双架构 macOS 构建、截图和安装包校验后发布。
```

### 117. v0.1.79 正式发布

```text
将已验证的 Fast 雷达三档表格与额度雷达 schema 3 套餐矩阵兼容修复作为 v0.1.79 patch 发布；同步应用、安装包、双语 README 与发布说明版本，通过当前 main 的完整 macOS 发布门禁后生成并核验正式 Release、Tag、ZIP、DMG 与 SHA256。
```

### 118. 安静的额度连接恢复

```text
让已有额度在短暂连接失败和重启后继续正常展示，将数据保留与自动重新获取作为内部恢复机制，移除重复的缓存标记及临时连接提示。保留额度详情中的更新时间与需要操作的错误提示；临时网络故障后重建独立只读连接并重试一次。验证后台恢复、双语界面、双架构构建和安装包后发布。
```

### 119. 额度用尽时间预估

```text
在额度详情中简洁展示按近期用量估算的剩余可用时间，并可展开对比最近 30 分钟、1 小时、2 小时和 5 小时的消耗速率与预计用尽时间。每个参考时段在一行内并列显示未来用尽时刻与剩余时长，控制纵向占用。处理重置、额度补充、记录断档、无消耗和数据不足，验证双语及全部字号的展示。
```

### 120. v0.1.81 正式发布

```text
将已验证的额度用尽时间预估作为 v0.1.81 发布，同步版本、双语说明及截图，完成双架构 macOS 测试、实时契约和安装包校验后发布正式版本。
```

### 121. 容忍缺失记录的额度预估

```text
让额度用尽时间预估利用已有记录，对中间缺口合理插值，并在历史不足整个参考时段时按实际时长计算。保留重置、额度补充与长时间断档的边界，维持紧凑的单行展示，完成测试与安装包验证后发布更新。
```


### 122. 全站实时均速结构兼容

```text
对 Codex Radar Sentinel 做例行契约维护：CodexRadar 首页已将旧 Fast 雷达替换为全站实时均速表。解析当前模型、Harness 请求、实时 tok/s、请求合计和最近五分钟口径，同时保留旧 Fast 雷达结构兼容；空表仍视为正常空状态。通过离线回归、实时契约、双架构 macOS 构建和安装包校验后发布补丁。
```

### 123. v0.1.83 正式发布

```text
将已验证的全站实时均速兼容修复作为 v0.1.83 patch 发布；同步应用、安装包、双语 README 与发布说明版本，通过当前 main 的完整 macOS 双架构测试、实时契约、截图、通用 ZIP/DMG 与 SHA256 校验后生成并核验正式 Release。
```


### 124. 顶部数据状态说明

```text
让仪表盘顶部反映实际数据状态：额度或其他数据已获取时显示就绪，明确区分首次加载与获取失败，保留本机限额和事件提示，并将时间标识为数据更新。兼容社区知识迁移至目录页后的读取，验证中英文界面及已有数据保留行为后发布补丁。
```

### 125. 自动更新与发布检查

检查 macOS 应用的自动更新与 GitHub 发布流程，验证下载校验、安装失败后的恢复和自动重试行为。
