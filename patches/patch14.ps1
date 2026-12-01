$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$o='调查若先完成，审判日号将在古筝行动中被摧毁。</p></div></div>'
$nn='调查若先完成，审判日号将在古筝行动中被摧毁。</p></div><div><b>04</b><h3>两种代价</h3><p>建立支部时要选类型，之后不能更改：研究所推目标最狠但更显眼，联络站扩网最快，金库只产资源。推进越快，智子监视涨得越快；涨到 80 它就亲自下场，要么交出进度，要么被拿走一个已推行的节点。</p></div></div>'
$c=([regex]::Matches($t,[regex]::Escape($o))).Count
"match=$c"
if($c -ne 1){ throw "bad count" }
$t=$t.Replace($o,$nn)
[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"ok, size $((Get-Item $file).Length)"
