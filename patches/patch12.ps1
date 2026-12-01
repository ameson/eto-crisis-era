$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$o='[''组织暴露'',`${game.exposure().toFixed(1)} / 100`],${(state.sophon||0).toFixed(0)} / 100`${(state.sophon||0).toFixed(0)} / 100`];'
$nn='[''组织暴露'',`${game.exposure().toFixed(1)} / 100`],[''智子监视'',`${(state.sophon||0).toFixed(0)} / 80`]];'
$c=([regex]::Matches($t,[regex]::Escape($o))).Count
"match=$c"
if($c -ne 1){ throw "bad count" }
$t=$t.Replace($o,$nn)
[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"fixed, size $((Get-Item $file).Length)"
