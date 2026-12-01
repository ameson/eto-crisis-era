$ErrorActionPreference = 'Stop'
$file = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t = [IO.File]::ReadAllText($file)
$old = 'window.ETO={snapshot:()=>JSON.parse(JSON.stringify(state)),earth:earthMap,openSetup,regionRisk:id=>game.regionRisk(id)};'
$new = 'window.ETO={snapshot:()=>JSON.parse(JSON.stringify(game.state)),earth:earthMap,openSetup,regionRisk:id=>game.regionRisk(id),game:()=>game,sync:()=>window.ETOInterface.sync()};'
$c = ([regex]::Matches($t,[regex]::Escape($old))).Count
if($c -ne 1){ throw "匹配 $c 次" }
[IO.File]::WriteAllText($file, $t.Replace($old,$new), [Text.UTF8Encoding]::new($false))
"ok, size $((Get-Item $file).Length)"
