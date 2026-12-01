$ErrorActionPreference = 'Stop'
$file = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$script:t = [IO.File]::ReadAllText($file)
$script:n = 0
function P($old,$new,$tag){
  $c = ([regex]::Matches($script:t,[regex]::Escape($old))).Count
  if($c -ne 1){ throw "[$tag] 匹配 $c 次" }
  $script:t = $script:t.Replace($old,$new); $script:n++; "  ok $tag"
}

$o1 = @'
insight:36+FACTIONS[faction].extra,purity:100,
'@
$n1 = @'
insight:36+FACTIONS[faction].extra,purity:100,sophon:0,
'@
P $o1 $n1 'state-sophon'

$o2 = @'
this.advance(this.progressRate());if(s.discoveredDay===null){
'@
$n2 = @'
const sr=this.progressRate();this.advance(sr);s.sophon=clamp(s.sophon+sr*.9+.04-(sr<.15?.5:0),0,100);if(s.discoveredDay===null){
'@
P $o2 $n2 'tick-sophon'

$o3 = @'
if(!s.ended&&s.day>=s.nextEventDay){const report=News.next(this);
'@
$n3 = @'
if(!s.ended&&s.sophon>=100){s.sophon=55;const nIds=this.activeIds(),nRegion=nIds[Math.floor(this.rng()*nIds.length)]||s.selected;this.log('智子开始直接干预地面网络。','event');const sEv=this.makeEvent('sophon_strike',nRegion);if(sEv){s.pendingEvent=sEv;return this.result(true,'智子开始直接干预。',{event:sEv});}}if(!s.ended&&s.day>=s.nextEventDay){const report=News.next(this);
'@
P $o3 $n3 'tick-strike'

$o4 = @'
else if(id==='branch_type'){
'@
$n4 = @'
else if(id==='sophon_strike'){title='智子：直接干预';text='智子停止旁观。它开始逐条核对地面网络的行动记录，并要求一个解释。';op('交出阶段性成果','目标 −4%，智子监视回落 45。',0,[['goal',-4],['sophon',-45]]);op('隐瞒真实进度','随机失去一个已推行节点，纯度 −10，监视回落 60。',0,[['loseSkill',1],['purity',-10],['sophon',-60]]);}
 else if(id==='branch_type'){
'@
P $o4 $n4 'event-sophon'

$o5 = @'
else if(type==='branch'){this.completeBranch(ev.region,n);}}this.refresh();}
'@
$n5 = @'
else if(type==='branch'){this.completeBranch(ev.region,n);}else if(type==='sophon')s.sophon=clamp(s.sophon+n,0,100);else if(type==='loseSkill'){const pool=s.skills.filter(id=>id!==this.faction().terminalSkill);if(pool.length){const drop=pool[Math.floor(this.rng()*pool.length)];s.skills=s.skills.filter(id=>id!==drop);s.upgrades[SKILL_BY_ID[drop].category]=Math.max(0,s.upgrades[SKILL_BY_ID[drop].category]-1);this.log('智子剥夺了「'+SKILL_BY_ID[drop].name+'」。','event');}}}this.refresh();}
'@
P $o5 $n5 'ops-sophon'

$o6 = @'
['组织暴露',`${game.exposure().toFixed(1)} / 100`]];
'@
$n6 = @'
['组织暴露',`${game.exposure().toFixed(1)} / 100`],['智子监视',`${(state.sophon||0).toFixed(0)} / 100`]];
'@
P $o6 $n6 'intel-sophon'

$o7 = @'
if(!finite(s.purity))s.purity=100;
'@
$n7 = @'
if(!finite(s.purity))s.purity=100;if(!finite(s.sophon))s.sophon=0;
'@
P $o7 $n7 'save-sophon'

[IO.File]::WriteAllText($file,$script:t,[Text.UTF8Encoding]::new($false))
"patched $($script:n), size $((Get-Item $file).Length)"
