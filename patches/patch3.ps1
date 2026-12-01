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

# ---------- 新增小说剧情新闻 ----------
$oldNews = @'
   text:'刑警史强正在调查科研人员接连遭遇的异常事件。作战中心开始整合学术聚会、人员接触及通信方面的线索，原本分散的调查逐渐形成联系。'}
 ];
'@
$newNews = @'
   text:'刑警史强正在调查科研人员接连遭遇的异常事件。作战中心开始整合学术聚会、人员接触及通信方面的线索，原本分散的调查逐渐形成联系。'},
  {id:'news_redcoast',delay:10,topic:'旧案重启',featured:true,when:g=>g.state.day>=45&&g.state.discoveredDay!==null,
   title:'红岸基地旧址被重新调查，档案中出现叶文洁的名字',
   text:'西北山区的红岸基地旧址被重新调查。档案记录显示，多年前的一次发射活动与叶文洁有关。她已不再参与组织的日常决策，但这条线索正被重新串联。'},
  {id:'news_trisolaris',delay:9,topic:'游戏观察',featured:false,when:g=>g.has('game')&&g.state.day>=35,
   title:'《三体》游戏出现“三日凌空”，玩家开始讨论文明周期',
   text:'《三体》游戏中出现三日凌空的场景，服务器一度过载。新玩家在论坛讨论乱纪元、恒纪元与文明存续，讨论区人数明显增加。'},
  {id:'news_human_computer',delay:12,after:{news_trisolaris:8},topic:'游戏观察',featured:false,when:g=>g.has('game'),
   title:'《三体》游戏上线“人列计算机”，玩家自发组织大规模协作',
   text:'《三体》游戏新增人列计算机关卡，要求数以千万计的玩家协同运算。参与者对集体协作表现出强烈兴趣，部分玩家开始线下聚会。'},
  {id:'news_sophon_unfold',delay:11,topic:'科学界',featured:true,when:g=>g.has('arrival_sophon')||g.has('rescue_compute'),
   title:'智子在宏观尺度展开，多地观测设备记录到异常',
   text:'一颗被称作“智子”的微观粒子在宏观尺度展开，多地观测设备同时记录到异常。科学界对基础物理被封锁产生恐慌，各国开始收拢科研项目。'},
  {id:'news_pan_exec',delay:7,after:{news_pan:12},topic:'内部通报',featured:true,when:g=>!!g.state.news.seen.news_pan,
   title:'生物学家潘寒被组织内部处理，降临派与拯救派分歧公开化',
   text:'生物学家潘寒被组织内部处理。围绕是否继续向主递送情报，降临派与拯救派的矛盾公开化，多地支部出现人员流失。'},
  {id:'news_guzheng',delay:6,topic:'行动预警',featured:true,when:g=>g.state.counter>=55,
   title:'海军调运大批纳米材料，作战中心征用巴拿马运河航道',
   text:'海军调运大批高强度纳米材料，作战中心同时征用巴拿马运河航道。情报显示，一项针对海上目标的切割行动已经进入准备阶段。'}
 ];
'@
P $oldNews $newNews 'lore-news'

# ---------- 情报面板显示作战中心阶段 ----------
$oldIntel = @'
['联合调查',`${state.counter.toFixed(1)}%`]
'@
$newIntel = @'
['联合调查',`${state.counter.toFixed(1)}% · ${['线索分散','通讯监听','策反渗透','据点突袭','古筝行动'][state.pcoStage]||'线索分散'}`]
'@
P $oldIntel $newIntel 'intel-stage'

[IO.File]::WriteAllText($file, $script:t, [Text.UTF8Encoding]::new($false))
Write-Output "patched $($script:n), size $((Get-Item $file).Length)"
