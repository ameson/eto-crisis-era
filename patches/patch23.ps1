# patch23: 角色反转 —— 玩家是 ETO 破壁人，PDC 面壁者是对手；并加入来源致谢
$ErrorActionPreference = 'Stop'
$p = "D:\Projects\ETO-Crisis-Era\src\game.html"
Copy-Item $p "$p.before-breaker" -Force
$s = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
$orig = $s.Length
$report = @()

function Rep([string]$old, [string]$new, [string]$tag) {
  if (-not $script:s.Contains($old)) { $script:report += "MISS  $tag"; return }
  $script:s = $script:s.Replace($old, $new)
  $script:report += "OK    $tag"
}

# ---------- 1. 常量：面壁者与候选战略 ----------
$oldConst = @'
const WALLFACERS=[
 {id:'stars',name:'面壁·群星',desc:'联络网传播 +40%，暴露 +50%。用更大的网络换更快的扩散。'},
 {id:'silence',name:'面壁·静默',desc:'暴露 −60%，收入 −35%。藏得越深，能动用的资源越少。'},
 {id:'sacrifice',name:'面壁·献祭',desc:'支部贡献 +25%，但每次新建支部纯度 −3。'},
 {id:'infiltrate',name:'面壁·渗透',desc:'调查推进 −50%，智子监视增速 +35%。'}
];
window.__ETO_WALL=WALLFACERS;
'@
$newConst = @'
const FACERS=[
 {id:'taylor',name:'弗里德里克·泰勒',role:'前美国国防部长',open:'组建一支以球状闪电为武器的太空舰队',
  hint:'他反复索要球状闪电武器的完整发展史，并追问宏观量子态在太空中的稳定性——他要的从来不是武器本身。'},
 {id:'rediaz',name:'曼努尔·雷迪亚兹',role:'委内瑞拉总统',open:'以恒星级氢弹建立对三体世界的威慑',
  hint:'他坚持把恒星型氢弹埋在水星地表而非地球轨道，并要求论证"把整个太阳系作为人质"的可行性。'},
 {id:'hines',name:'比尔·希恩斯',role:'英国脑科学家',open:'用思想钢印把必胜信念固化进人类大脑',
  hint:'钢印测试样本里，"人类必败"的通过率整齐得反常，而"人类必胜"的通过率波动极大。'},
 {id:'luo',name:'罗辑',role:'面壁者',open:'拒绝公开任何计划，只要一座庄园和一位画师',
  hint:'他向宇宙广播了一条咒语：一串坐标，指向一颗编号不起眼的恒星，之后再无解释。'}
];
const FACER_STRATS=[
 {id:'quantum',name:'量子幽灵舰队',desc:'用球状闪电制造宏观量子态的军队，阵亡者以幽灵形态继续作战。'},
 {id:'blackmail',name:'同归于尽威慑',desc:'把恒星型氢弹埋进水星，以整个太阳系为质，用毁灭换取谈判。'},
 {id:'defeat',name:'失败主义钢印',desc:'给人类打上"必败"的思想钢印，推动逃亡而不是抵抗。'},
 {id:'darkforest',name:'黑暗森林威慑',desc:'向宇宙公布三体世界的坐标，用更强大的毁灭者要挟双方。'}
];
window.__ETO_FACERS=FACERS;
window.__ETO_STRATS=FACER_STRATS;
'@
Rep $oldConst $newConst "constants"

# ---------- 2. 状态字段 ----------
Rep "wallfacer:null,wallBreak:0,wallBreakHits:0,wallPicked:false,wallBroken:false,wallBait:0," `
    "wallfacer:null,wallBreak:0,wallBreakHits:0,wallPicked:false,wallBroken:false,wallBait:0,facers:null,facerOpen:false,facerHints:0,facerNextHint:0,facerBroken:0,facerFail:0," `
    "fresh-fields"

# ---------- 3. 清掉旧的面壁系数 ----------
Rep "if(s.wallfacer==='stars')n*=1.5;else if(s.wallfacer==='silence')n*=.4;return n;}" "return n;}" "exposureRaw"
Rep "let _in=n*(this.state.day<this.state.purgeUntil?.75:1);if(this.state.wallfacer==='silence')_in*=.65;return _in;}" "let _in=n*(this.state.day<this.state.purgeUntil?.75:1);return _in;}" "income"
Rep "if(s.wallfacer==='infiltrate')work*=.5;return work/s.counterTotal*100;}" "work*=this.facerPressure();return work/s.counterTotal*100;}" "counterRate"
Rep "const wfm=s.wallfacer==='stars'?1.4:1;return Math.min(100-r.influence,Math.max(.04,n*wfm));}" "return Math.min(100-r.influence,Math.max(.04,n));}" "influenceRate"
Rep "if(this.state.wallfacer==='sacrifice')n*=1.25;return n;}" "return n;}" "regionContribution"

# ---------- 4. wallTrace -> 面壁压力/辅助函数 ----------
$oldTrace = @'
 wallTrace(){const s=this.state,act=this.activeIds();if(!act.length)return .40;const cnt={lab:0,hub:0,vault:0};for(const id of act)cnt[s.regions[id].kind||'hub']++;const total=act.length,maxShare=Math.max(cnt.lab,cnt.hub,cnt.vault)/total;let r=.40;if(maxShare>=.7)r+=.45;if(total>=8)r+=.20;if((s.skills||[]).length>=10)r+=.18;if(this.progressRate()>=3)r+=.18;if((s.wallBait||0)>=s.day)r-=.35;return Math.max(.15,r);}
'@
$newTrace = @'
 facerAlive(){const s=this.state;if(!s.facers)return 0;return Object.values(s.facers).filter(f=>!f.broken).length;}
 facerPressure(){const alive=this.facerAlive();if(!alive)return this.state.facerOpen?.72:1;return 1+alive*.10;}
 facerHint(){const s=this.state;if(!s.facers)return null;const pool=Object.keys(s.facers).filter(id=>!s.facers[id].broken);if(!pool.length)return null;const id=pool[Math.floor(this.rng()*pool.length)];const f=s.facers[id];if(f.hint)return id;f.hint=true;s.facerHints=(s.facerHints||0)+1;this.log(`${FACERS.find(x=>x.id===id).name}露出了一处破绽。`,'event');return id;}
'@
Rep $oldTrace $newTrace "wallTrace->facer"

# ---------- 5. completeBranch 里的诱饵逻辑 ----------
$oldBait = "const ws=this.state;if(ws.wallfacer&&!ws.wallBroken){const others=this.activeIds().filter(v=>v!==id);if(others.length>=3){const c={lab:0,hub:0,vault:0};for(const v of others)c[ws.regions[v].kind||'hub']++;const top=Object.keys(c).sort((a,b)=>c[b]-c[a])[0];if(top!==kind){ws.wallBreak=Math.max(0,(ws.wallBreak||0)-12);ws.wallBait=ws.day+30;this.log('这处支部与此前形态不同，破壁人的推演被拖慢。','event');}}}}"
$newBait = "const ws=this.state;if(ws.facerOpen&&ws.facers){if(this.facerAlive()&&this.rng()<.34)this.facerHint();}"
Rep $oldBait $newBait "completeBranch"

# ---------- 6. tick：启动面壁者计划 + 线索节奏 ----------
$oldTick1 = "if(!s.ended&&s.started&&!s.wallPicked&&s.day>=2){s.wallPicked=true;const wEv=this.makeEvent('wallfacer_pick',s.selected);if(wEv){s.pendingEvent=wEv;return this.result(true,'面壁者计划启动。',{event:wEv});}}"
$newTick1 = "if(!s.ended&&s.started&&!s.facerOpen&&s.day>=10){s.facerOpen=true;s.facers={};for(const f of FACERS)s.facers[f.id]={broken:false,hint:false,tries:0};s.facerNextHint=s.day+6;const fEv=this.makeEvent('facer_intro',s.selected);if(fEv){s.pendingEvent=fEv;return this.result(true,'面壁者计划公布。',{event:fEv});}}"
Rep $oldTick1 $newTick1 "tick-intro"

$oldTick2 = "if(!s.ended&&s.started&&s.wallfacer&&!s.wallBroken){s.wallBreak=clamp((s.wallBreak||0)+this.wallTrace(),0,100);if(s.wallBreak>=100){const prev=s.wallfacer;s.wallBroken=true;s.wallBreak=65;s.wallBreakHits=(s.wallBreakHits||0)+1;s.wallfacer=null;s.purity=clamp(s.purity-20,35,100);s.protocol=Math.max(0,s.protocol-6);const wn=(WALLFACERS.find(w=>w.id===prev)||{}).name||prev;this.log('破壁人完成推理，面壁战略「'+wn+'」失效。','event');const bEv=this.makeEvent('wall_break',s.selected);if(bEv){s.pendingEvent=bEv;return this.result(true,'破壁人出现。',{event:bEv});}}}"
$newTick2 = "if(!s.ended&&s.started&&s.facerOpen&&s.facers&&this.facerAlive()>0&&s.day>=s.facerNextHint){s.facerNextHint=s.day+18;this.facerHint();}"
Rep $oldTick2 $newTick2 "tick-hint"

# ---------- 7. 事件定义 ----------
$oldEv = " else if(id==='wallfacer_pick'){title='面壁者计划';text='行星防御理事会启动了面壁者计划。你被授予一项可以隐瞒真实意图的战略权限——选定之后不能更改，而对面有一个破壁人正在观察你的每一步。';op('面壁·群星','联络网传播 +40%，暴露 +50%。',0,[['wall','stars']]);op('面壁·静默','暴露 −60%，收入 −35%。',0,[['wall','silence']]);op('面壁·献祭','支部贡献 +25%，每建一处支部纯度 −3。',0,[['wall','sacrifice']]);op('面壁·渗透','调查推进 −50%，智子监视增速 +35%。',0,[['wall','infiltrate']]);}"
$newEv = " else if(id==='facer_intro'){title='面壁者计划';text='行星防御理事会公布了四位面壁者。他们可以动用行星级资源、可以撒谎、可以什么都不说——而没有人能追问。ETO 只有一个办法：派人看穿他们。你是破壁人。进入「情报档案」，根据他们留下的迹象推断真实战略，然后当众宣布破壁。';op('开始推演','将 4 位面壁者列入档案，破壁成功可瓦解人类防线。',0,[['facerOpen',1]]);}"
Rep $oldEv $newEv "event-def"

# ---------- 8. 事件效果 ----------
Rep "else if(type==='wall')s.wallfacer=n;else if(type==='wallReset')s.wallBreak=n;" "else if(type==='facerOpen'){s.facerOpen=true;}" "applyEvent"

# ---------- 9. 情报概要行 ----------
$oldRows = "[['面壁战略',state.wallfacer?(((window.__ETO_WALL||[]).find(w=>w.id===state.wallfacer)||{}).name||'—'):state.wallBroken?'已被破壁':'尚未选定'],['破壁推演',state.wallfacer?`${(state.wallBreak||0).toFixed(0)} / 100`:'—']]"
$newRows = "[['面壁者',!state.facerOpen?'尚未公布':`4 位 · 已破壁 ${(state.facerBroken||0)} 位`],['破壁战绩',!state.facerOpen?'—':`成功 ${state.facerBroken||0} · 失手 ${state.facerFail||0}`]]"
Rep $oldRows $newRows "intel-rows"

$s = $s.Replace('rows=[[faction().goal', 'rows=[[faction().goal')

[IO.File]::WriteAllText($p, $s, (New-Object Text.UTF8Encoding($false)))
Write-Output ("原=" + $orig + " 新=" + $s.Length)
$report | ForEach-Object { Write-Output $_ }
