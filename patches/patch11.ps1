$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$script:n=0
function Fix($o,$nn,$tag){ $c=([regex]::Matches($script:t,[regex]::Escape($o))).Count; if($c -ne 1){ throw "[$tag] $c" }; $script:t=$script:t.Replace($o,$nn); $script:n++ }

Fix "if(!s.ended&&s.sophon>=92){s.sophon=50;" "if(!s.ended&&s.sophon>=80){s.sophon=45;" 'threshold'
Fix "['智子监视',``" '${(state.sophon||0).toFixed(0)} / 100`' "]]['智子监视',``" '${(state.sophon||0).toFixed(0)} / 80`' "]]" 'ui80'

[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"patched $n, size $((Get-Item $file).Length)"
