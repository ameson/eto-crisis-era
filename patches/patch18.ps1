$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$script:n=0
function Fix($o,$nn,$tag){
  $c=([regex]::Matches($script:t,[regex]::Escape($o))).Count
  if($c -ne 1){ throw "[$tag] match=$c" }
  $script:t=$script:t.Replace($o,$nn); $script:n++
}

Fix 'Math.max(0,game.exposure()-50)*.35' 'Math.max(0,(state.highExposure||0)-50)*.35' 'grade-exposure'
Fix '暴露 ${game.exposure().toFixed(0)}' '暴露 ${(state.highExposure||0).toFixed(0)}' 'grade-note'

$helpOld='<p>建立支部时要选类型，之后不能更改：研究所推目标最狠但更显眼，联络站扩网最快，金库只产资源。推进越快，智子监视涨得越快；涨到 80 它就亲自下场，要么交出进度，要么被拿走一个已推行的节点。</p></div></div>'
$helpNew='<p>建立支部时要选类型，之后不能更改：研究所推目标最狠但更显眼，联络站扩网最快，金库只产资源。推进越快，智子监视涨得越快；涨到 80 它就亲自下场，要么交出进度，要么被拿走一个已推行的节点。</p></div><div><b>05</b><h3>四张牌</h3><p>地图下方是你能主动打出的行动：宇宙闪烁（全网影响 +6，但暴露和智子都涨）、策反调查员（调查 −9）、紧急转移（救回一个被摧毁的支部）、强行推进（目标 +3.5，智子 +14）。每张有独立冷却，什么时候用它们，比按不按按钮更决定结局。</p></div></div>'
Fix $helpOld $helpNew 'help-05'

[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"patched $n, size $((Get-Item $file).Length)"
