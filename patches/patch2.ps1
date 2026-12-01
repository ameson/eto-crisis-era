$ErrorActionPreference = 'Stop'
$file = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$script:t = [IO.File]::ReadAllText($file)
$script:n = 0
function P($old, $new, $tag) {
  $c = ([regex]::Matches($script:t, [regex]::Escape($old))).Count
  if ($c -ne 1) { throw "[$tag] 匹配 $c 次" }
  $script:t = $script:t.Replace($old, $new)
  $script:n++
  Write-Output "  ok $tag"
}

# ---------- 新增方法 ----------
$oldMethods = @'
checkEnd(){const s=this.state;if(s.ended)return;
'@
$newMethods = @'
 newsShock(){const s=this.state;s.newsApplied=s.newsApplied||{};for(const id of Object.keys(s.news.seen||{})){if(s.newsApplied[id])continue;s.newsApplied[id]=1;this.applyNewsShock(id);}}
 applyNewsShock(id){const s=this.state;
  if(id==='news_shen'){s.exposureMod+=3;this.log('申玉菲遇害，案件调查波及组织联络。','event');}
  else if(id==='news_pan'){s.exposureMod+=5;this.log('潘寒被警方追查，多处联络点进入警戒。','event');}
  else if(id==='news_investigation'){s.investigationBoost=true;this.log('史强介入，作战中心完成线索整合，联合调查提速。','event');}
  else if(id==='news_nano'){this.grantGoal(2);}
  else if(id==='news_universe'){s.exposureMod+=4;}
  else if(id==='news_redcoast'){s.exposureMod+=4;this.log('红岸旧址档案被翻阅，叶文洁的名字重新出现。','event');}
  else if(id==='news_pan_exec'){s.purity=clamp(s.purity-8,35,100);this.log('潘寒被内部处理，派系分歧公开化。','event');}
  else if(id==='news_guzheng'){s.investigationBoost=true;s.counterWork=Math.min(s.counterTotal*.92,s.counterWork+s.counterTotal*.05);this.log('作战中心征用航道，切割行动进入准备阶段。','event');}
 }
 purityDrift(){const s=this.state,nodes=this.activeIds().length;const target=clamp(100-nodes*2.1-(this.exposure()>45?6:0)+(this.has('purge')?10:0),35,100);s.purity=clamp(s.purity+(target>s.purity?Math.min(.5,target-s.purity):Math.max(-.6,target-s.purity)),35,100);}
 pendingCounterAction(){const s=this.state,stages=[25,50,75,92];if(s.pcoStage>=stages.length||s.counter<stages[s.pcoStage])return null;const p=stages[s.pcoStage];s.pcoStage++;const nodes=this.activeIds(),region=nodes[Math.floor(this.rng()*nodes.length)]||s.selected;this.log('作战中心推进到下一阶段。','event');return this.makeEvent('pco_'+p,region);}
 mainOrder(){const s=this.state,ids=['order_silence','order_purge','order_push','order_report'];const id=ids[s.orderIndex%ids.length];s.orderIndex++;s.nextOrderDay=s.day+16;const nodes=this.activeIds(),region=nodes[Math.floor(this.rng()*nodes.length)]||s.selected;return this.makeEvent(id,region);}
 checkEnd(){const s=this.state;if(s.ended)return;
'@
P $oldMethods $newMethods 'methods'

# ---------- 事件分支 ----------
$oldEv = @'
else if(id==='contact_update'){title='初次联络';
'@
$newEv = @'
else if(id.startsWith('pco_')){const stage=+id.slice(4);
  if(stage===25){title='作战中心：通讯监听';text=`${name}的联络渠道被列入监听名单。史强的小组开始比对通话记录与聚会名单。`;op('更换通讯渠道','花费12点资源；暴露 −6。',12,[['exposure',-6]]);op('维持现有渠道','暴露 +3；当地联络网进度 −8%。',0,[['exposure',3],['influence',-8]]);}
  else if(stage===50){title='作战中心：策反';text=`一名联络骨干被警方约谈。${name}的成员名单可能已经部分暴露。`;op('内部审查','花费18点资源；成员 −6%，暴露 −4。',18,[['members',-0.06],['exposure',-4]]);op('不予处理','当地成员 −35%，调查推进 6。',0,[['members',-0.35],['counter',6]]);}
  else if(stage===75){title='作战中心：据点突袭';text=`作战中心锁定了${name}的一处支部，行动窗口只剩几个小时。`;op('转移据点','花费26点资源；暴露 −10。',26,[['exposure',-10]]);op('固守据点','随机一处支部被摧毁，调查推进 4。',0,[['destroy',1],['counter',4]]);}
  else {title='作战中心：古筝行动';text='巴拿马运河的航道已经清空。「飞刃」正在布设，审判日号上的人还不知道。';op('全面静默','花费30点资源；调查 −8，暴露 −12。',30,[['counter',-8],['exposure',-12]]);op('强攻审判日号','全体成员 −25%，调查推进 8，目标 +6%。',0,[['members',-0.25],['counter',8],['goal',6]]);}}
 else if(id==='order_silence'){title='主的指令：保持静默';text='智子传来指令：地面网络过于活跃，暂停一切公开活动。';op('遵命静默','暴露 −8，联络网增长暂停10日。',0,[['exposure',-8],['slow',10]]);op('抗命','暴露 +6，纯度 −8。',0,[['exposure',6],['purity',-8]]);}
 else if(id==='order_purge'){title='主的指令：清除异见';text='三体世界注意到组织内部的分歧。主不接受解释，只接受结果。';op('执行肃清','成员 −10%，纯度 +12。',0,[['members',-0.10],['purity',12]]);op('拒绝执行','纯度 −10，暴露 +3。',0,[['purity',-10],['exposure',3]]);}
 else if(id==='order_push'){title='主的指令：加快行动';text='智子要求地面网络在下一次联络前拿出可见的进展。';op('全力推进','目标 +3%，暴露 +5。',0,[['goal',3],['exposure',5]]);op('按兵不动','纯度 −6，暴露 −2。',0,[['purity',-6],['exposure',-2]]);}
 else if(id==='order_report'){title='主的指令：呈报情报';text='一份关于人类科研机构的清单需要递送。递送渠道本身也是一条线索。';op('按时呈报','花费14点资源；目标 +2%，暴露 +4。',14,[['goal',2],['exposure',4]]);op('拖延呈报','纯度 −8。',0,[['purity',-8]]);}
 else if(id==='contact_update'){title='初次联络';
'@
P $oldEv $newEv 'events'

# ---------- 效果结算 ----------
$oldOps = @'
else if(type==='researchBonus')s.researchBonusUntil=s.day+n+1;}this.refresh();}
'@
$newOps = @'
else if(type==='researchBonus')s.researchBonusUntil=s.day+n+1;else if(type==='purity')s.purity=clamp(s.purity+n,35,100);else if(type==='slow')s.slowUntil=s.day+n+1;else if(type==='members'){for(const r of Object.values(s.regions))Members.lose(r,Math.min(.9,Math.max(0,-n)));}else if(type==='destroy'){const ids=this.activeIds();if(ids.length){const id=ids[Math.floor(this.rng()*ids.length)];const r=s.regions[id];r.active=false;r.node=false;r.influence*=.5;}}else if(type==='counter'){s.counterWork=Math.max(0,s.counterWork+n*s.counterTotal/100);}}this.refresh();}
'@
P $oldOps $newOps 'ops'

# ---------- 旧存档兼容 ----------
$oldSave = @'
g.state=s;if(!Members.migrate(g,s))return null;
'@
$newSave = @'
if(!finite(s.purity))s.purity=100;if(!finite(s.pcoStage))s.pcoStage=s.counter>=92?4:s.counter>=75?3:s.counter>=50?2:s.counter>=25?1:0;if(!finite(s.nextOrderDay))s.nextOrderDay=s.day+16;if(!finite(s.orderIndex))s.orderIndex=0;if(!s.newsApplied||typeof s.newsApplied!=='object')s.newsApplied={};if(typeof s.investigationBoost!=='boolean')s.investigationBoost=!!(s.news&&s.news.seen&&s.news.seen.news_investigation);g.state=s;if(!Members.migrate(g,s))return null;
'@
P $oldSave $newSave 'save'

[IO.File]::WriteAllText($file, $script:t, [Text.UTF8Encoding]::new($false))
Write-Output "patched $($script:n), size $((Get-Item $file).Length)"
