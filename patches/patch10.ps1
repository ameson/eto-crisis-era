$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$o="if(!s.ended&&s.sophon>=100){s.sophon=55;"
$n="if(!s.ended&&s.sophon>=92){s.sophon=50;"
$c=([regex]::Matches($t,[regex]::Escape($o))).Count
if($c -ne 1){ throw "match $c" }
$t=$t.Replace($o,$n)
$o2="并要求一个解释。'"
$n2="并要求一个解释。推进越快，这条红线来得越早。'"
if($t.Contains($o2)){ $t=$t.Replace($o2,$n2) }
[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"ok, size $((Get-Item $file).Length)"
