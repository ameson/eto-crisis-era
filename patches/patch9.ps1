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
this.log('作战中心推进到下一阶段。','event');return this.makeEvent('pco_'+p,region);
'@
$n1 = @'
this.log('作战中心推进到下一阶段。','event');const _pe=this.makeEvent('pco_'+p,region);if(_pe)s.pendingEvent=_pe;return _pe;
'@
P $o1 $n1 'pco-dialog'

$o2 = @'
const nodes=this.activeIds(),region=nodes[Math.floor(this.rng()*nodes.length)]||s.selected;return this.makeEvent(id,region);}
'@
$n2 = @'
const nodes=this.activeIds(),region=nodes[Math.floor(this.rng()*nodes.length)]||s.selected;const _oe=this.makeEvent(id,region);if(_oe)s.pendingEvent=_oe;return _oe;}
'@
P $o2 $n2 'order-dialog'

$o3 = @'
s.sophon=clamp(s.sophon+sr*.9+.04-(sr<.15?.5:0),0,100)
'@
$n3 = @'
s.sophon=clamp(s.sophon+sr*1.6+.05-(sr<.15?.65:0),0,100)
'@
P $o3 $n3 'sophon-rate'

[IO.File]::WriteAllText($file,$script:t,[Text.UTF8Encoding]::new($false))
"patched $($script:n), size $((Get-Item $file).Length)"
