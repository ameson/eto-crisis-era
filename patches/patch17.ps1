$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$script:n=0
function Fix($o,$nn,$tag){
  $c=([regex]::Matches($script:t,[regex]::Escape($o))).Count
  if($c -ne 1){ throw "[$tag] match=$c" }
  $script:t=$script:t.Replace($o,$nn); $script:n++
}
Fix '/* ---- 主动行动牌 ---- */' '<style>/* ---- 主动行动牌 ---- */' 'style-open'
Fix '.ending-grade small{font-size:11px;color:#8d9aa0}' '.ending-grade small{font-size:11px;color:#8d9aa0}</style>' 'style-close'
[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"patched $n, size $((Get-Item $file).Length)"
