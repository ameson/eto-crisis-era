# patch24: 破壁人面板 UI + 破壁交互 + 来源致谢
$ErrorActionPreference = 'Stop'
$p = "D:\Projects\ETO-Crisis-Era\src\game.html"
$s = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
$orig = $s.Length
$rep = @()
function Rep([string]$old,[string]$new,[string]$tag){
  if(-not $script:s.Contains($old)){ $script:rep += "MISS  $tag"; return }
  $script:s = $script:s.Replace($old,$new); $script:rep += "OK    $tag"
}

# ---------- 1. CSS ----------
$css = @'
<style id="facer-style">
.facer-panel{margin-bottom:16px;padding:18px}
.facer-head{display:flex;justify-content:space-between;align-items:baseline;gap:10px;margin-bottom:13px;flex-wrap:wrap}
.facer-head h2{font-size:16px;font-weight:500;letter-spacing:1.5px;color:#dbe7f0}
.facer-head span{font-size:11px;color:#76899b;letter-spacing:.5px}
.facer-list{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px}
.facer-card{position:relative;border:1px solid #2b3f52;background:#0b1420aa;padding:12px 13px}
.facer-card.broken{border-color:#3f6b52;background:#0b1912aa}
.facer-card h3{font-size:14px;font-weight:500;letter-spacing:.6px;color:#e2ecf4;margin-bottom:3px}
.facer-card .fr-role{display:block;font-size:10px;color:#6c8094;letter-spacing:1px}
.facer-card .fr-open{font-size:11.5px;color:#9baec2;line-height:1.55;margin:9px 0 0}
.facer-card .fr-open b{color:#7f93a8;font-weight:400;letter-spacing:.5px}
.facer-card .fr-hint{font-size:11px;color:#c9ba8b;line-height:1.6;border-left:2px solid #6b5c33;padding-left:9px;margin:9px 0 0}
.facer-card .fr-hint.none{color:#5a6a7a;border-color:#2a3947}
.facer-card .fr-act{margin-top:10px;width:100%;min-height:36px;font-size:12px;letter-spacing:1px;border:1px solid #3d5a70;background:#122334;color:#bcd6e4}
.facer-card .fr-act:hover:not([disabled]){border-color:#78e0ee;color:#e8fbff}
.facer-card .fr-done{display:inline-block;margin-top:10px;font-size:11px;color:#8ddba8;letter-spacing:1.5px}
.facer-empty{font-size:12px;color:#7a8b9c;line-height:1.7}
@media (max-width:820px){.facer-list{grid-template-columns:1fr}.facer-panel{padding:14px}}
</style>
'@
Rep "<style id=`"mobile-fit`">" ($css + "<style id=`"mobile-fit`">") "css"

# ---------- 2. HTML 面板 ----------
$panelHtml = @'
<section class="facer-panel panel" id="facerPanel" hidden><div class="facer-head"><h2>破壁档案</h2><span id="facerMeta">尚未公布</span></div><div class="facer-list" id="facerList"></div></section>
'@
Rep '<div class="intel-body"><section class="membership-panel panel">' ('<div class="intel-body">' + $panelHtml + '<section class="membership-panel panel">') "html"

# ---------- 3. 致谢 ----------
$creditOld = '<details class="archive-credits"><summary>素材来源</summary>'
$creditNew = '<details class="archive-credits"><summary>来源与致谢</summary><p class="map-credit"><b>本作基于</b> <a href="https://github.com/shzqd1195-sys/Earth-three-body-movement" target="_blank" rel="noopener">Earth-three-body-movement</a>（作者：shzqd1195-sys）改编。原作提供了三派世界观、地区经营骨架与地图美术，本版在其上重做了难度曲线、面壁者/破壁人对局、移动端布局与结局评级。<b>感谢原作者的开源分享。</b>原始仓库未附许可证声明，若涉及授权问题请通过仓库 Issue 联系，我们会立即调整。</p><p class="map-credit">与小说《三体》相关的设定、人物与情节版权归刘慈欣及版权方所有，本作仅为同人性质的策略推演，非商业用途。</p>'
Rep $creditOld $creditNew "credit"

# ---------- 4. JS ----------
$js = @'
function renderFacerPanel(){
 const wrap=document.getElementById('facerPanel');if(!wrap)return;
 const list=document.getElementById('facerList');const meta=document.getElementById('facerMeta');
 if(!state.facerOpen){wrap.hidden=true;return;}
 wrap.hidden=false;
 const F=window.__ETO_FACERS||[];const S=window.__ETO_STRATS||[];const st=state.facers||{};
 const alive=F.filter(f=>!(st[f.id]||{}).broken).length;
 meta.textContent=`存活 ${alive} 位 · 已破壁 ${state.facerBroken||0} 位 · 失手 ${state.facerFail||0} 次`;
 list.innerHTML=F.map(f=>{
  const s=st[f.id]||{};const hint=s.hint?f.hint:'尚未发现可用的迹象。派人盯住他，或者等他自己露出破绽。';
  return `<article class="facer-card ${s.broken?'broken':''}"><h3>${f.name}</h3><span class="fr-role">${f.role}</span><p class="fr-open"><b>公开战略</b> · ${f.open}</p><p class="fr-hint ${s.hint?'':'none'}">${hint}</p>${s.broken?'<span class="fr-done">✓ 已破壁</span>':`<button class="fr-act" data-break="${f.id}">宣布破壁${s.tries?'（已失手 '+s.tries+' 次）':''}</button>`}</article>`;
 }).join('');
 list.querySelectorAll('[data-break]').forEach(b=>{b.onclick=()=>openBreakDialog(b.dataset.break);});
}
function openBreakDialog(fid){
 const F=window.__ETO_FACERS||[];const S=window.__ETO_STRATS||[];const f=F.find(x=>x.id===fid);if(!f)return;
 const d=document.getElementById('eventDialog');
 const src=document.getElementById('eventSource'),day=document.getElementById('eventDay'),reg=document.getElementById('eventRegion');
 if(src)src.textContent='ETO 破壁行动';if(day)day.textContent=`第 ${state.day} 日`;if(reg)reg.textContent='BRAKER';
 document.getElementById('eventTitle').textContent='宣布破壁：'+f.name;
 document.getElementById('eventDescription').textContent='你要当众指出他的真实战略。猜对，他的计划从此作废，人类防线出现缺口；猜错，他会被证明清白，联合调查将加速逼近我们。';
 const sym=document.getElementById('eventSymbol');if(sym)sym.innerHTML='';
 const box=document.getElementById('eventOptions');
 box.innerHTML=S.map(s=>`<button class="event-choice" data-strat="${s.id}"><b>${s.name}</b><span>${s.desc}</span></button>`).join('')+'<button class="event-choice" data-strat="__cancel"><b>暂不破壁</b><span>继续观察，等他露出更多破绽。</span></button>';
 box.querySelectorAll('[data-strat]').forEach(b=>{b.onclick=()=>{d.close();if(b.dataset.strat!=='__cancel')resolveBreak(fid,b.dataset.strat);};});
 const fn=document.getElementById('eventFootnote');if(fn)fn.textContent='时间已暂停 · 作出选择后恢复行动';
 if(!d.open)d.showModal();
}
function resolveBreak(fid,strat){
 const F=window.__ETO_FACERS||[];const S=window.__ETO_STRATS||[];const f=F.find(x=>x.id===fid);const st=(state.facers||{})[fid];
 if(!f||!st||st.broken)return;
 if(!st.hint&&state.insight>=15){state.insight-=15;}
 st.tries=(st.tries||0)+1;
 const name=(S.find(s=>s.id===strat)||{}).name||strat;
 if(f.real===strat){
  st.broken=true;state.facerBroken=(state.facerBroken||0)+1;
  state.counter=Math.max(0,state.counter-12);
  state.protocol=Math.max(0,state.protocol-6);
  state.insight+=20;state.purity=Math.min(100,state.purity+4);
  game.log(`破壁成功：${f.name}的真实战略是「${name}」，其计划自此作废。`,'event');
  if(game.facerAlive()===0){game.log('四位面壁者全部被破壁，行星防御理事会的计划彻底瓦解。','event');state.counter=Math.max(0,state.counter-8);}
 }else{
  state.facerFail=(state.facerFail||0)+1;
  const pen=6+st.tries*3;
  state.counter=Math.min(100,state.counter+pen);
  state.exposureMod+=4;
  st.hint=true;
  game.log(`破壁失手：${f.name}的真实战略并非「${name}」，他借此证明了自己的清白，并交出了新的线索。`,'event');
 }
 render();renderFacerPanel();
}
'@
Rep "function renderIntel(){" ($js + "`nfunction renderIntel(){") "js-func"

Rep " const rows=[[faction().goal" " if(typeof renderFacerPanel==='function')renderFacerPanel();`n const rows=[[faction().goal" "js-call"

[IO.File]::WriteAllText($p, $s, (New-Object Text.UTF8Encoding($false)))
Write-Output ("原=" + $orig + " 新=" + $s.Length)
$rep | ForEach-Object { Write-Output $_ }
