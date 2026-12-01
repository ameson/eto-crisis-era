$ErrorActionPreference = 'Stop'
$file = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$script:t = [IO.File]::ReadAllText($file)
$script:n = 0
function P($old,$new,$tag){
  $c = ([regex]::Matches($script:t,[regex]::Escape($old))).Count
  if($c -ne 1){ throw "[$tag] 匹配 $c 次" }
  $script:t = $script:t.Replace($old,$new); $script:n++; "  ok $tag"
}

# ---- 1. build 改为选择支部类型 ----
$oldBuild = @'
build(id){const r=this.state.regions[id];if(!this.ready()||!r)return this.result(false,'当前无法建立支部。');if(r.node)return this.result(false,'该地区已有支部。');if(r.influence<this.threshold())return this.result(false,`建立支部需要${this.threshold()}%联络网进度。`);if(!this.spend(12))return this.result(false,'需要12点资源。');r.node=true;r.active=true;this.refresh();this.flushGoal();this.checkEnd();this.log(`${REGION_BY_ID[id].name}支部成立。`);return this.result(true,this.operationStarted()?'支部上线，开始贡献组织资源与派系目标。':'支部上线，开始提供资源。派系目标需要对应行动才能启动。');}
'@
$newBuild = @'
build(id){const r=this.state.regions[id];if(!this.ready()||!r)return this.result(false,'当前无法建立支部。');if(r.node)return this.result(false,'该地区已有支部。');if(r.influence<this.threshold())return this.result(false,`建立支部需要${this.threshold()}%联络网进度。`);if(this.state.insight<12)return this.result(false,'需要12点资源。');this.state.pendingEvent={id:'branch_type',region:id};return this.result(true,'选择支部类型。');}
 completeBranch(id,kind){const r=this.state.regions[id];if(!r||r.node)return;if(!this.spend(12))return;r.node=true;r.active=true;r.kind=kind;this.refresh();this.flushGoal();this.checkEnd();this.log(`${REGION_BY_ID[id].name}${kind==='lab'?'研究所':kind==='vault'?'金库':'联络站'}成立。`);}
'@
P $oldBuild $newBuild 'build'

# ---- 2. 结算分支 ----
$oldOps = @'
else if(type==='counter'){s.counterWork=Math.max(0,s.counterWork+n*s.counterTotal/100);}}this.refresh();}
'@
$newOps = @'
else if(type==='counter'){s.counterWork=Math.max(0,s.counterWork+n*s.counterTotal/100);}else if(type==='branch'){this.completeBranch(ev.region,n);}}this.refresh();}
'@
P $oldOps $newOps 'ops-branch'

# ---- 3. 预览收益判定 ----
$oldPrev = @'
const otherBenefit=after.state.insight>s.insight||after.state.regions[ev.region].influence>s.regions[ev.region].influence||after.exposureRaw()<this.exposureRaw()-1e-7||after.state.researchBonusUntil>s.researchBonusUntil;
'@
$newPrev = @'
const otherBenefit=after.state.insight>s.insight||after.state.regions[ev.region].influence>s.regions[ev.region].influence||after.exposureRaw()<this.exposureRaw()-1e-7||after.state.researchBonusUntil>s.researchBonusUntil||after.activeIds().length>this.activeIds().length;
'@
P $oldPrev $newPrev 'preview'

# ---- 4. 事件卡 ----
$oldEv = @'
else if(id.startsWith('pco_')){const stage=+id.slice(4);
'@
$newEv = @'
else if(id==='branch_type'){title='支部类型';text=`${name}的联络网已达到建部门槛。支部只能选一种形态，建成后不再更改。`;op('研究所','目标推进 +50%，整体暴露 +1.2。',12,[['branch','lab']]);op('联络站','该地区联络与招募 +35%，支部收入 −20%。',12,[['branch','hub']]);op('金库','支部收入 +0.45/日，目标贡献 −65%。',12,[['branch','vault']]);}
 else if(id.startsWith('pco_')){const stage=+id.slice(4);
'@
P $oldEv $newEv 'event-branch'

# ---- 5. 三类支部的产出差异 ----
$oldContrib = @'
if(this.state.day<this.state.researchBonusUntil)n*=1.2;n*=(.55+.45*this.state.purity/100);return n;}
'@
$newContrib = @'
if(this.state.day<this.state.researchBonusUntil)n*=1.2;n*=(.55+.45*this.state.purity/100);if(r.kind==='lab')n*=1.5;else if(r.kind==='vault')n*=.35;return n;}
'@
P $oldContrib $newContrib 'kind-contrib'

$oldInc = @'
let v=.32*(.5+r.wealth*.5)*(.7+Math.min(.9,this.state.regions[id].members.patrons*.02))
'@
$newInc = @'
let v=.32*(.5+r.wealth*.5)*(.7+Math.min(.9,this.state.regions[id].members.patrons*.02))*(this.state.regions[id].kind==='hub'?.8:1)
'@
P $oldInc $newInc 'kind-income'

$oldInc2 = @'
if(this.has('survivor_mutual'))v*=1.15;n+=v;}
'@
$newInc2 = @'
if(this.has('survivor_mutual'))v*=1.15;if(this.state.regions[id].kind==='vault')v+=.45;n+=v;}
'@
P $oldInc2 $newInc2 'kind-vault'

$oldContact = @'
if(this.has('culture')&&m.wealth>1)n*=1+Math.max(0,m.wealth-1)*.35;if(this.state.day<this.state.slowUntil)n*=.35;
'@
$newContact = @'
if(this.has('culture')&&m.wealth>1)n*=1+Math.max(0,m.wealth-1)*.35;if(this.state.day<this.state.slowUntil)n*=.35;if(s.regions[id]&&s.regions[id].kind==='hub')n*=1.35;
'@
P $oldContact $newContact 'kind-hub'

$oldExp = @'
n-=this.has('quiet1')?6:0;
'@
$newExp = @'
n+=this.activeIds().filter(id=>s.regions[id].kind==='lab').length*1.2;n-=this.has('quiet1')?6:0;
'@
P $oldExp $newExp 'kind-exposure'

[IO.File]::WriteAllText($file,$script:t,[Text.UTF8Encoding]::new($false))
"patched $($script:n), size $((Get-Item $file).Length)"
