$root = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto"
$cdp = Join-Path $root "cdp2.ps1"

$runner = @'
(function(){
window.E_god=function(faction){
 const g=window.ETO.game();const G=g.constructor;
 g.state=new G(faction,1).state;
 g.start('cn');
 const S=g.state;S.insight=400;S.speed=1;S.paused=false;
 const ALL=['eco','species','gentle','agriculture','pastoral','frontiers','campus','academic','local','culture','game','empathy','referral','cross','quiet1','quiet2','isolation1','isolation2','purge','reshuffle1','reshuffle2','reshuffle3','funding1','funding2','arrival_sin','arrival_doubt','arrival_sophon','arrival_discipline','arrival_projection','arrival_total','rescue_archive','rescue_group','rescue_compute','rescue_faith','rescue_plan','rescue_delivery','survivor_mutual','survivor_distributed','survivor_autonomy','survivor_transfer','survivor_service','survivor_legacy'];
 const main=ALL.filter(id=>id.startsWith(faction+'_'));
 const rest=['funding1','funding2','quiet1','quiet2','referral','cross','academic','game','local','culture','empathy','purge','isolation1','isolation2','eco','species','gentle','campus','agriculture','pastoral','frontiers','reshuffle1','reshuffle2'];
 const order=[...main,...rest];
 const stat={strikes:0,orders:0,pco:0,builds:{lab:0,hub:0,vault:0},buys:0,seeds:0,cards:[],fails:[]};
 let guard=0;
 function handle(){
  const pe=S.pendingEvent;if(!pe)return false;
  if(pe.kind==='news'){g.chooseEvent(0);return true;}
  if(pe.id==='sophon_strike')stat.strikes++;
  if(pe.id.startsWith('order_'))stat.orders++;
  if(pe.id.startsWith('pco_'))stat.pco++;
  let k;
  if(pe.id==='branch_type')k=g.activeIds().length<3?1:0;
  else{for(let i=0;i<6;i++){const p=g.eventOptionPreview(i);if(p&&p.allowed){k=i;break;}}if(k===undefined)k=0;}
  const r=g.chooseEvent(k);
  if(!r.ok){stat.fails.push(pe.id+':'+r.message);S.pendingEvent=null;}
  else if(pe.id==='branch_type')stat.builds[['lab','hub','vault'][k]]++;
  return true;
 }
 function buy(){for(const id of order){const k=g.skill(id);if(!k)continue;if(k.faction&&k.faction!==S.faction)continue;if(g.skillStatus(id)!=='available')continue;if(S.insight<(k.cost||0)+20)continue;if(g.buy(id).ok){stat.buys++;return true;}}return false;}
 function card(){
  if(S.counter>62&&S.insight>50&&g.useCard('flip').ok){stat.cards.push('flip@'+S.day);return true;}
  if(S.sophon>58&&S.insight>50&&g.useCard('flip').ok){stat.cards.push('flip@'+S.day);return true;}
  if(S.protocol>5&&S.insight>60&&g.useCard('surge').ok){stat.cards.push('surge@'+S.day);return true;}
  if(S.insight>90&&g.activeIds().length>4&&g.useCard('miracle').ok){stat.cards.push('miracle@'+S.day);return true;}
  return false;
 }
 function act(){
  if(card())return;
  if(buy())return;
  const th=g.threshold();
  const nodes=Object.keys(S.regions).filter(id=>!S.regions[id].node&&S.regions[id].influence>=th).sort((a,b)=>g.regionRisk(a)-g.regionRisk(b));
  if(S.insight>=22&&nodes.length&&g.build(nodes[0]).ok)return;
  const free=Object.keys(S.regions).filter(id=>!S.regions[id].influence).sort((a,b)=>g.regionRisk(a)-g.regionRisk(b));
  if(S.insight>=18&&free.length&&g.seed(free[0]).ok){stat.seeds++;return;}
  if(S.insight>=30){const b=Object.keys(S.regions).filter(id=>S.regions[id].influence>0&&S.regions[id].influence<100&&S.regions[id].cooldown<=S.day).sort((a,b)=>S.regions[a].influence-S.regions[b].influence);
   if(b.length&&g.boost(b[0]).ok)return;}
 }
 while(!S.ended&&S.day<=240&&guard++<4000){if(handle())continue;act();if(S.pendingEvent)continue;if(!g.tick().ok)break;}
 const kinds={};for(const id of g.activeIds()){const k=S.regions[id].kind;kinds[k]=(kinds[k]||0)+1;}
 return JSON.stringify({faction:S.faction,day:S.day,ended:S.ended,protocol:+S.protocol.toFixed(1),exposure:+(S.highExposure||0).toFixed(1),counter:+S.counter.toFixed(1),sophon:+(S.sophon||0).toFixed(1),nodes:g.activeIds().length,kinds,purity:+S.purity.toFixed(0),strikes:stat.strikes,orders:stat.orders,pco:stat.pco,builds:stat.builds,buys:stat.buys,seeds:stat.seeds,nCards:stat.cards.length,cards:stat.cards.slice(0,6).join(' '),failN:stat.fails.length});
};return 'ok';})()
'@

foreach($f in @('rescue','arrival','survivor')){
  & $cdp -Js "localStorage.clear();1" | Out-Null
  & $cdp -Js $runner | Out-Null
  "$f => "
  & $cdp -Js "window.E_god('$f')"
}
