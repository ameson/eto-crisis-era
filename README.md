# ETO · 危机纪元

三体主题的单文件网页策略游戏。基于 [Earth-three-body-movement](https://shzqd1195-sys.github.io/Earth-three-body-movement/) 重做难度曲线与玩法结构。

## 在线试玩

| 站点 | 地址 | 发布方式 |
| --- | --- | --- |
| Cloudflare Pages | https://eto-crisis-era.pages.dev/ | 手动 `wrangler pages deploy .deploy`（见下） |
| GitHub Pages | https://ameson.github.io/eto-crisis-era/ | push 到 main 自动发布 |

两站内容一致：根目录 `index.html`（由 `tools/build.ps1` 从 `src/game.html` 复制）。14.7 MB 经 gzip / brotli 压到约 9.7 MB。

Cloudflare 发布命令（需要 `CLOUDFLARE_API_TOKEN` 与 `CLOUDFLARE_ACCOUNT_ID` 环境变量）：

```powershell
.\tools\build.ps1
Copy-Item index.html .deploy\index.html -Force
npx wrangler pages deploy .deploy --project-name=eto-crisis-era --branch=main --commit-dirty=true
```

## 运行

直接双击 `src/game.html`，或起一个静态服务器：

```powershell
cd src
python -m http.server 8000
```

浏览器打开 http://localhost:8000/game.html

整个游戏是一个 HTML 文件，无框架、无构建、无外部依赖（D3 与地理数据已内联，离线可玩）。文件约 14 MB，首屏加载偏慢，属于已知问题。

## 目录

```
src/game.html        游戏本体（唯一产物，改这里）
patches/             patch01-18 改造脚本，记录每次机制变更的注入点和代码
tools/cdp2.ps1       无头 Chrome 调试器（9223 端口，-Start/-Stop/-Js/-Shot/-Reload）
tools/run3-5.ps1     自动对局脚本，用于数值平衡回归
docs/shots/          各版本界面截图
```

## 改造历程

**V1 原版**：三派进化树、地区经营、调查条/解药条、按日推进。骨架脱胎于 Plague Inc.，UI 与美术原创。

**V2 数值与叙事**
- 重平衡支部贡献、暴露阈值、收入系数
- 作战中心四阶段（35 / 70 / 100 上限）
- 主的指令（每 16 天一次抉择）
- 派系纯度
- 6 条小说剧情新闻

**V3 压力与专精**
- 支部专精：建立支部时三选一，研究所（目标 ×1.5，暴露 +1.2）/ 联络站（传播 ×1.35，收入 ×0.8）/ 金库（收入 +0.45，目标 ×0.35）
- 智子监视：随进度累积，满 80 触发直接干预，交出成果或隐瞒真实进度
- 修复 V2 的致命 bug：四阶段与主的指令此前只写日志、从不弹窗

**V4 能动性与重玩**
- 四张主动行动牌：宇宙闪烁 / 策反调查员 / 紧急转移 / 强行推进，独立冷却，与建设共用资源池
- 结局评级 S/A/B/C/D，按天数、暴露峰值、调查进度、智子干预次数计算
- 行动指南补充卡牌说明
- **面壁者计划**：第 2 天从四项面壁战略中选一项，选定不可更改
  - 群星：传播 +40%，暴露 +50%
  - 静默：暴露 −60%，收入 −35%
  - 献祭：支部贡献 +25%，每建一处支部纯度 −3
  - 渗透：调查推进 −50%，智子监视增速 +35%
- **破壁人**：按行为分布累积推演度，满 100 则战略失效、纯度 −20、目标 −6%
  - 增速取决于支部形态集中度（同形态占比 ≥70% 时 +0.45/日）、网络规模、技能数量、推进速度
  - 反制手段是诱饵：建一处与主流形态不同的支部，推演 −12 且增速压制 30 日，代价是这处支部不划算
- 情报面板新增「面壁战略」「破壁推演」两行

## 开发约定

游戏是单文件，改动通过脚本注入而非手工编辑，补丁脚本按序号保存在 `patches/`，每个脚本可重复执行（幂等锚点替换）。

改完必须做语法校验——单文件里 20 个 `<script>` 块任一语法错误都会让整页白屏：

```powershell
# 抽出 script 块后逐个 node --check
node --check js/m01.js
```

交互与对局用 CDP 脚本验证，注意三点：

1. 无头 Chrome 页面处于 hidden 状态，`requestAnimationFrame` 不推进，主循环不会自己跑，所有对局测试必须手动调 `game.tick()`
2. `state.pendingEvent` 存在时所有动作和 tick 都被阻塞，测试循环里设了事件必须立刻 `chooseEvent` 处理
3. 不要用 `g.state = new Game(...)` 替换引用，页面闭包里的顶层 `state` 不会跟着变，只能原地改字段

## 路线图

- [x] 面壁者计划：开局选定不可更改的隐藏战略，破壁人按行为分布累积推理度，满值则战略失效
- [ ] 阶梯计划：中局一次性投入大量资源送出「大脑」，60-80 天后结算情报/技术，期间可能丢失
- [ ] 结局分岔：掩体计划 / 黑域 / 光速飞船三条胜利路线，资源配置要求互斥
- [ ] 威慑纪元：协议过 70% 后切换为双方博弈阶段
- [ ] 支部中期升级：联络站 → 研究所需要资源与时间，给中局一次战略转向
- [ ] 拆分资源包，把 14 MB 首屏压到 2 MB 以内

## 已知问题

- 首屏 14.6 MB 无 gzip，弱网加载慢
- 自动对局脚本在高难度分支下会因资源崩溃导致节点只剩 1 个，属测试策略问题而非游戏 bug，但说明早期资源容错偏低
- 结局评级页尚未在真实浏览器里完整跑通一次验证
