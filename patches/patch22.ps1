# patch22: 移动端适配（纵向滚动 + 顺序重排 + 行动牌 2x2 + 地图高度 + 面板单列）
$ErrorActionPreference = 'Stop'
$p = "D:\Projects\ETO-Crisis-Era\src\game.html"
Copy-Item $p "$p.before-mobile" -Force
$s = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
$orig = $s.Length

$css = @'
<style id="mobile-fit">
@media (max-width:900px){
html{-webkit-text-size-adjust:100%;text-size-adjust:100%}
.app-shell{height:auto!important;min-height:100dvh!important;overflow:visible!important;padding-bottom:22px!important}
.topbar{order:1}.news-strip{order:2}.status-bar{order:3}main{order:4}.command-deck{order:3}
.status-bar{height:auto!important;margin:2px 0 12px!important;padding:8px 0!important;gap:10px 8px!important}
main{flex:none!important;height:auto!important;min-height:0!important;display:block!important}
.world-view{height:auto!important;display:flex!important;flex-direction:column!important;gap:12px!important}
.map-column{height:auto!important;min-height:0!important;display:flex!important;flex-direction:column!important;gap:0!important}
.map-panel{height:auto!important;min-height:0!important;flex:none!important}
.map-stage{position:relative!important;inset:auto!important;height:min(62vw,310px)!important;min-height:198px!important;overflow:hidden!important}
.map-heading{top:9px!important;left:6px!important;right:6px!important}
.map-heading h1{font-size:16px!important;letter-spacing:2px!important;margin-top:5px!important}
.map-tools{bottom:8px!important;right:6px!important}
.map-bottom{display:none!important}
.action-deck{position:static!important;left:auto!important;bottom:auto!important;right:auto!important;transform:none!important;display:grid!important;grid-template-columns:1fr 1fr!important;gap:8px!important;max-width:none!important;width:100%!important;pointer-events:auto!important;margin:8px 0 0!important;padding:0!important;z-index:auto!important}
.action-card{min-width:0!important;padding:9px 11px!important}
.action-card b{font-size:12px!important;letter-spacing:.04em!important}
.action-card span{font-size:10px!important;margin-top:3px!important}
.sidebar{display:flex!important;flex-direction:column!important;gap:10px!important;width:100%!important;height:auto!important;position:relative!important;right:auto!important;bottom:auto!important;top:auto!important;pointer-events:auto!important}
.sidebar>.rail-tabs{width:100%!important;display:grid!important;grid-template-columns:repeat(3,1fr)!important;gap:0!important}
.sidebar>.rail-tabs button{min-height:40px!important;font-size:12px!important}
.sidebar>.rail-pane{width:100%!important}
.region-panel{padding:14px!important}
.threat-panel,.signal-panel{width:100%!important}
.region-panel .bevel{min-height:44px!important}
.region-panel select{min-height:40px!important}
.command-deck{margin-top:12px!important;height:auto!important;grid-template-columns:1fr 1fr!important;gap:8px!important}
.deck-card{height:44px!important;min-height:44px!important;padding:6px 10px!important}
.deck-card strong{font-size:13px!important}
#setupDialog .faction-option{padding:15px 16px 16px!important;display:block!important}
#setupDialog .faction-emblem{position:static!important;display:block!important;margin:0 0 8px!important}
#setupDialog .faction-emblem svg{width:30px!important;height:30px!important}
#setupDialog .faction-option h3{font-size:19px!important;margin:0 0 5px!important}
#setupDialog .faction-option>p{font-size:11.5px!important;line-height:1.55!important;margin:0 0 8px!important}
#setupDialog .faction-bonus,#setupDialog .faction-cost{font-size:11px!important;line-height:1.6!important}
#setupDialog .setup-title{margin:30px 0 18px!important}
#setupDialog .setup-title h2{font-size:23px!important;letter-spacing:3px!important}
#setupDialog .faction-options{gap:9px!important}
#setupDialog #beginBtn{min-height:52px!important;font-size:15px!important}
.dialog-topline{padding:11px 16px!important}
.event-choice{min-height:52px!important;padding:14px 16px!important}
.event-choice b{font-size:15px!important}
.event-choice span{font-size:11.5px!important;line-height:1.5!important}
.upgrade{grid-template-columns:38px minmax(0,1fr)!important;gap:12px!important;padding:14px!important}
.upgrade-cost{grid-column:2!important;justify-self:start!important;margin-top:6px!important}
.intel-grid>.panel{padding:16px!important}
.toast{bottom:18px!important;max-width:92vw!important;font-size:12.5px!important}
}
@media (max-width:420px){
.map-stage{height:56vw!important}
.action-card b{font-size:11.5px!important}
.stat>strong{font-size:17px!important}
}
</style>
'@

$js = @'
<script id="mobile-fit-js">
(function(){
  var mq=window.matchMedia('(max-width:900px)');
  function fit(){
    var d=document.getElementById('actionDeck');
    var mc=document.querySelector('.map-column');
    var st=document.getElementById('mapStage');
    if(!d||!mc||!st)return;
    if(mq.matches){ if(d.parentNode!==mc) mc.appendChild(d); }
    else if(d.parentNode!==st){ st.appendChild(d); }
  }
  if(document.readyState==='loading'){document.addEventListener('DOMContentLoaded',fit);}else{fit();}
  window.addEventListener('resize',fit,{passive:true});
  if(mq.addEventListener){mq.addEventListener('change',fit);}else if(mq.addListener){mq.addListener(fit);}
})();
</script>
'@

if($s.Contains('id="mobile-fit"')){ Write-Output "已存在，退出"; exit 0 }
$i = $s.IndexOf('</head>')
if($i -lt 0){ throw "no </head>" }
$s = $s.Substring(0,$i) + $css + "`n" + $s.Substring($i)
$j = $s.LastIndexOf('</body>')
if($j -lt 0){ throw "no </body>" }
$s = $s.Substring(0,$j) + $js + "`n" + $s.Substring($j)

[IO.File]::WriteAllText($p, $s, (New-Object Text.UTF8Encoding($false)))
Write-Output ("原=" + $orig + " 新=" + $s.Length + " 增量=" + ($s.Length - $orig))
