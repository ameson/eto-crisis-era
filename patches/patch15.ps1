$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$script:n=0
function Fix($o,$nn,$tag){
  $c=([regex]::Matches($script:t,[regex]::Escape($o))).Count
  if($c -ne 1){ throw "[$tag] match=$c" }
  $script:t=$script:t.Replace($o,$nn); $script:n++
}

$css=@'

/* ---- 主动行动牌 ---- */
.action-deck{position:absolute;left:50%;bottom:56px;transform:translateX(-50%);display:flex;gap:8px;z-index:26;pointer-events:none;max-width:96%}
.action-card{pointer-events:auto;min-width:112px;padding:7px 10px 6px;background:rgba(6,9,11,.88);border:1px solid rgba(176,200,212,.26);border-radius:2px;text-align:left;color:#cfd8dc;font:inherit;cursor:pointer;transition:border-color .18s,background .18s,transform .18s,box-shadow .18s;backdrop-filter:blur(6px)}
.action-card b{display:block;font-size:11.5px;letter-spacing:.08em;font-weight:600}
.action-card span{display:block;margin-top:2px;font-size:10px;color:#8d9aa0;letter-spacing:.04em}
.action-card:hover:not([disabled]){border-color:rgba(120,224,238,.8);background:rgba(10,26,30,.94);transform:translateY(-3px);box-shadow:0 6px 18px rgba(60,190,210,.16)}
.action-card[disabled]{opacity:.34;cursor:not-allowed}
.action-card[disabled] span{color:#6b757a}
.ending-grade{display:flex;align-items:baseline;gap:10px;margin-top:14px;padding-top:12px;border-top:1px solid rgba(180,200,210,.16)}
.ending-grade span{font-size:11px;letter-spacing:.16em;color:#8d9aa0}
.ending-grade strong{font-size:30px;line-height:1;letter-spacing:.06em;color:#e8f4f7}
.ending-grade small{font-size:11px;color:#8d9aa0}
'@

$cards=@'
const ACTION_CARDS=[{id:'miracle',name:'宇宙闪烁',cost:18,cd:40,desc:'全网影响 +6，暴露 +7，智子监视 +8。'},
{id:'flip',name:'策反调查员',cost:22,cd:34,desc:'联合调查 −9，暴露 −5。'},
{id:'relocate',name:'紧急转移',cost:12,cd:28,desc:'恢复一个被摧毁的支部；若无则新建一处联络站，纯度 +4。'},
{id:'surge',name:'强行推进',cost:20,cd:26,desc:'目标推进 +3.5，智子监视 +14。'}];
window.__ETO_CARDS=ACTION_CARDS;
'@

$useCard=@'
 useCard(id){const s=this.state,DEF=ACTION_CARDS.find(c=>c.id===id);if(!DEF)return this.result(false,'没有这项行动。');
  if(!this.ready())return this.result(false,'当前无法执行行动。');
  s.deck=s.deck||{};const ready=s.deck[id]||0;
  if(s.day<ready)return this.result(false,`还需${ready-s.day}日准备。`);
  if(!this.spend(DEF.cost))return this.result(false,`需要${DEF.cost}点资源。`);
  if(id==='miracle'){for(const rid of Object.keys(s.regions))if(s.regions[rid].influence>0)this.changeInfluence(rid,6,false);s.exposureMod+=7;s.sophon=clamp((s.sophon||0)+8,0,100);}
  else if(id==='flip'){this.investigate(-9);s.exposureMod-=5;}
  else if(id==='relocate'){const dead=Object.keys(s.regions).find(rid=>s.regions[rid].node&&!s.regions[rid].active);
   if(dead){s.regions[dead].active=true;s.purity=clamp((s.purity||100)+4,0,100);}
   else{const th=this.threshold();const target=Object.keys(s.regions).filter(rid=>!s.regions[rid].node&&s.regions[rid].influence>=th).sort((a,b)=>this.regionRisk(a)-this.regionRisk(b))[0];
    if(target){s.regions[target].node=true;s.regions[target].active=true;s.regions[target].kind='hub';}else return this.result(false,'没有可转移的据点。');}}
  else if(id==='surge'){this.advance(3.5);s.sophon=clamp((s.sophon||0)+14,0,100);}
  s.deck[id]=s.day+DEF.cd;this.log(`执行主动行动：${DEF.name}。`,'event');this.refresh();this.checkEnd();return this.result(true,`「${DEF.name}」已执行。`);
 }
'@

$renderDeck=@'
function renderDeck(){
 const deck=$('#actionDeck');if(!deck)return;
 const cards=window.__ETO_CARDS||[];const live=state.started&&!state.ended;
 deck.innerHTML=cards.map(c=>{const ready=(state.deck&&state.deck[c.id])||0;const left=Math.max(0,ready-state.day);const poor=state.insight<c.cost;const dis=!live||left>0||poor;
  const hint=left>0?`准备中 ${left} 日`:poor?`资源不足 · 需 ${c.cost}`:`${c.cost} 资源 · 可用`;
  return `<button type="button" class="action-card" data-card="${c.id}" title="${c.desc}" ${dis?'disabled':''}><b>${c.name}</b><span>${hint}</span></button>`;}).join('');
 deck.querySelectorAll('[data-card]').forEach(b=>{b.onclick=e=>{e.stopPropagation();finishAction(game.useCard(b.dataset.card));};});
}
'@

Fix '</head>' ($css + "`n</head>") 'css'
Fix '<div id="earthLoading" role="status">正在接收地球影像</div></div>' '<div id="earthLoading" role="status">正在接收地球影像</div><div id="actionDeck" class="action-deck" aria-label="主动行动"></div></div>' 'deck-dom'
Fix 'const FACTIONS={' ($cards + "`nconst FACTIONS={") 'cards-def'
Fix ' boost(id){const r=this.state' ($useCard + "`n boost(id){const r=this.state") 'use-card'
Fix 'purity:100,sophon:0,' 'purity:100,sophon:0,deck:{},sophonHits:0,' 'state-deck'
Fix 'if(!s.ended&&s.sophon>=80){s.sophon=45;' 'if(!s.ended&&s.sophon>=80){s.sophon=45;s.sophonHits=(s.sophonHits||0)+1;' 'strike-count'
Fix 'function renderEvolutionStatus(){' ($renderDeck + "`nfunction renderEvolutionStatus(){") 'render-deck'
Fix "function render(){`n game.recordTimeline();" "function render(){`n renderDeck();`n game.recordTimeline();" 'render-call'

[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"patched $n, size $((Get-Item $file).Length)"
