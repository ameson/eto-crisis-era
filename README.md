# ETO · 危机纪元

三体主题的单文件网页策略游戏。

## 来源与致谢

本项目是 [shzqd1195-sys / Earth-three-body-movement](https://github.com/shzqd1195-sys/Earth-three-body-movement)（在线版：https://shzqd1195-sys.github.io/Earth-three-body-movement/）的二创与玩法重构。

- **原始项目作者：shzqd1195-sys**。原项目提供了完整可运行的单文件骨架、D3 v7 全球地图、Natural Earth 地理数据与内联美术素材，是这个版本的起点。
- 原仓库未附带开源许可证（no license）。此处按「保留署名、非商业演绎」的惯例使用；若原作者希望调整署名方式或下架，请提 issue 联系。
- 《三体》系列小说、人物与专有名词版权归 **刘慈欣** 及出版方所有。本项目为非商业同人作品，剧情文本为原创改写，不使用原作正文。
- 本仓库在此基础上的机制、数值、文案改动，由 ameson 迭代维护。

## 在线试玩

| 站点 | 地址 | 发布方式 |
| --- | --- | --- |
| Cloudflare Pages | https://eto-crisis-era.pages.dev/ | 手动 `wrangler pages deploy .deploy`（见下） |
| 自定义域 | https://eto.qioo.ccwu.cc/ | 同上，绑定在同一 Pages 项目 |
| GitHub 仓库（公开） | https://github.com/ameson/eto-crisis-era | 源分支 `main` / `(root)`，Pages 需在仓库设置里手动启用一次 |
| GitHub Pages | https://ameson.github.io/eto-crisis-era/ | 启用后随 main 自动发布 |

仓库曾短暂转为私有，GitHub 随即关闭了 Pages 站点（API `has_pages=false`）。改回公开不会自动恢复，需要在 Settings → Pages 里重新选 `main` / `(root)` 发布一次，之后才能访问上述地址。

三站内容一致：根目录 `index.html`（由 `tools/build.ps1` 从 `src/game.html` 复制）。14.7 MB 经 gzip / brotli 压到约 9.7 MB。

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
patches/             改造脚本，记录每次机制变更的注入点和代码
tools/build.ps1      src/game.html → index.html
tools/check-syntax.ps1  抽出所有 script 块逐个 node --check
tools/cdp2.ps1       无头 Chrome 调试器（9223 端口，-Start/-Stop/-Js/-Shot/-Reload/-Mobile）
tools/run3-5.ps1     自动对局脚本，用于数值平衡回归
docs/shots/          各版本界面截图
```

## 改造历程

**V1 原版**：三派进化树、地区经营、调查条/解药条、按日推进。骨架脱胎于 Plague Inc.，UI 与美术沿用原作者素材。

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

**V5 移动端适配**
- 390×844 下主界面、行动纲领、情报档案、事件弹窗逐页重排
- 修复状态栏被顶出屏幕、行动牌溢出遮挡地图、地图被压扁三个问题

**V6 破壁人（本版）**

方向修正：玩家是地球三体组织的人，不是面壁者。旧版让玩家「自选面壁战略」逻辑反了，本版整体翻转为**破壁人视角**。

- 第 10 天，行星防御理事会公布四位面壁者，玩家转入破壁推演
- 四位面壁者各有公开战略与真实战略：
  - 弗里德里克·泰勒 → 量子幽灵舰队
  - 曼努尔·雷迪亚兹 → 同归于尽威慑
  - 比尔·希恩斯 → 失败主义钢印
  - 罗辑 → 黑暗森林威慑
- 线索（hint）：每 18 天自然泄露一条，建立支部时另有 34% 概率触发；线索是一句指向真实战略的实证描述，不是直接给答案
- 宣布破壁：从四项战略里指认
  - 猜对：该面壁者计划作废，联合调查 −12、协议 −6、资源 +20、纯度 +4
  - 猜错：调查 +（6 + 失手次数 × 3）、暴露 +4，但对方「自证清白」时会交出一条新线索作为补偿
  - 四位全部破壁：额外调查 −8
- 压力机制：每存活一位面壁者，玩家的推进效率 ×1.10；全部破壁后回落到 ×0.72
- 情报档案新增「破壁档案」面板：四人卡片、公开战略、当前线索、破壁状态与失手次数
- 网页内与本文档均补充来源与致谢

同期修复两个阻断性 bug：

- **建支部资源被扣两次**：事件选项扣 12，落库时 `completeBranch` 又扣 12。资源紧张的局里，玩家好不容易攒够门槛，选型时三个选项全部因资源不足被禁用，弹窗还关不掉，表现就是「建支部后游戏卡死」。现在只在建支部时扣一次 12，选项免费，弹窗禁止 ESC 取消以免吃钱。
- **建支部弹窗不出现**：`build()` 只把 `pendingEvent` 写成 `{id:'branch_type',region}` 的空壳，事件渲染需要 `title / text / options`，取 `options.map` 时直接抛错，弹窗根本没创建。改为建支部时就用 `makeEvent()` 生成完整事件对象。

## 开发约定

游戏是单文件，改动通过脚本注入而非手工编辑，补丁脚本按序号保存在 `patches/`，每个脚本可重复执行（幂等锚点替换）。

改完必须做语法校验——单文件里 21 个 `<script>` 块任一语法错误都会让整页白屏：

```powershell
.\tools\check-syntax.ps1
```

交互与对局用 CDP 脚本验证，注意四点：

1. 无头 Chrome 页面处于 hidden 状态，`requestAnimationFrame` 不推进，主循环不会自己跑，所有对局测试必须手动调 `game.tick()`
2. 直接 `showModal()` 打开入场弹窗时 `setupOpen` 仍为 false，点「开始」会被 `begin()` 首行挡掉，必须先调 `window.ETO.openSetup({entry:true})`
3. `state.pendingEvent` 存在时所有动作和 tick 都被阻塞，测试循环里设了事件必须立刻 `chooseEvent` 处理
4. 不要用 `g.state = new Game(...)` 替换引用，页面闭包里的顶层 `state` 不会跟着变，只能原地改字段

## 路线图

- [x] 面壁者 / 破壁人对抗：玩家推断四位面壁者的真实战略
- [ ] 阶梯计划：中局一次性投入大量资源送出「大脑」，60–80 天后结算情报/技术，期间可能丢失
- [ ] 结局分岔：掩体计划 / 黑域 / 光速飞船三条胜利路线，资源配置要求互斥
- [ ] 威慑纪元：协议过 70% 后切换为双方博弈阶段
- [ ] 支部中期升级：联络站 → 研究所需要资源与时间，给中局一次战略转向
- [ ] 拆分资源包，把 14 MB 首屏压到 2 MB 以内

## 已知问题

- 首屏 14.6 MB 无 gzip，弱网加载慢
- 自动对局脚本在高难度分支下会因资源崩溃导致节点只剩 1 个，属测试策略问题而非游戏 bug，但说明早期资源容错偏低
- 结局评级页尚未在真实浏览器里完整跑通一次验证
