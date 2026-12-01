$ErrorActionPreference = 'Stop'
$src = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index.html"
$out = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t = [IO.File]::ReadAllText($src)
$script:count = 0

function P([string]$old, [string]$new, [string]$tag) {
  $n = ([regex]::Matches($t, [regex]::Escape($old))).Count
  if ($n -ne 1) { throw "[$tag] 匹配 $n 次，应为 1 次" }
  $script:t = $script:t.Replace($old, $new)
  $script:count++
  Write-Output "  ok $tag"
}

# ---------- 1. 数值重平衡 ----------
P 'let n=.015*Math.sqrt(Members.effective(this,id))' 'let n=.0098*Math.sqrt(Members.effective(this,id))' 'contrib'

P 'if(this.state.day<this.state.researchBonusUntil)n*=1.2;return n;}' 'if(this.state.day<this.state.researchBonusUntil)n*=1.2;n*=(.55+.45*this.state.purity/100);return n;}' 'purity-mul'

P 'let work=(.10+this.exposure()*.010+s.protocol*.002)*(1+Math.max(0,s.day-s.discoveredDay)*.008);' 'let work=(.16+this.exposure()*.013+s.protocol*.003)*(1+Math.max(0,s.day-s.discoveredDay)*.011)*(s.investigationBoost?1.25:1);' 'counter-rate'

P 'return Math.max(0,this.exposure()-6)+s.protocol*.06;' 'return Math.max(0,this.exposure()-4)+s.protocol*.08;' 'discovery-rate'

P 'const DISCOVERY_THRESHOLD=220;' 'const DISCOVERY_THRESHOLD=120;' 'threshold'

P "let n=.72+(this.has('funding1')?.15:0);" "let n=.58+(this.has('funding1')?.15:0);" 'income-base'
P 'let v=.34*(.5+r.wealth*.5)' 'let v=.27*(.5+r.wealth*.5)' 'income-branch'

# ---------- 2. slowUntil 生效 ----------
P 'if(this.has(''culture'')&&m.wealth>1)n*=1+Math.max(0,m.wealth-1)*.35;' 'if(this.has(''culture'')&&m.wealth>1)n*=1+Math.max(0,m.wealth-1)*.35;if(this.state.day<this.state.slowUntil)n*=.35;' 'slow'

# ---------- 3. 状态字段 ----------
P 'insight:36+FACTIONS[faction].extra,protocol:0,' 'insight:36+FACTIONS[faction].extra,purity:100,pcoStage:0,nextOrderDay:16,orderIndex:0,newsApplied:{},protocol:0,' 'state-fields'

# ---------- 4. 每日结算挂载 ----------
$oldTick = 'if(!s.ended&&s.day>=s.nextEventDay){const report=News.next(this);if(report){this.log(report.title,''news'');if(report.featured){s.pendingEvent=report;return this.result(true,''收到重要新闻。'',{event:report});}}}return this.result(true,''行动推进一日。'');}'
$newTick = 'this.newsShock();this.purityDrift();if(!s.ended&&s.day>=s.nextEventDay){const report=News.next(this);if(report){this.log(report.title,''news'');if(report.featured){s.pendingEvent=report;return this.result(true,''收到重要新闻。'',{event:report});}}}const pco=this.pendingCounterAction();if(pco)return this.result(true,''作战中心有新动作。'',{event:pco});if(!s.ended&&s.day>=s.nextOrderDay)return this.result(true,''收到来自三体的指令。'',{event:this.mainOrder()});return this.result(true,''行动推进一日。'');}'
P $oldTick $newTick 'tick'

[IO.File]::WriteAllText($out, $t, [Text.UTF8Encoding]::new($false))
Write-Output "patched $count, size $([IO.File]::GetLength($out))"
