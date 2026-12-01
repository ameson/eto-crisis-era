$ErrorActionPreference = 'Stop'
$file = "C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t = [IO.File]::ReadAllText($file)
$pairs = @(
  @('let work=(.11+this.exposure()*.010+s.protocol*.0025)*(1+Math.max(0,s.day-s.discoveredDay)*.008)*(s.investigationBoost?1.25:1);',
    'let work=(.098+this.exposure()*.010+s.protocol*.0025)*(1+Math.max(0,s.day-s.discoveredDay)*.0075)*(s.investigationBoost?1.25:1);'),
  @("add('rescue_delivery','向主传送成果',34,", "add('rescue_delivery','向主传送成果',28,")
)
foreach($p in $pairs){
  $c = ([regex]::Matches($t,[regex]::Escape($p[0]))).Count
  if($c -ne 1){ throw "匹配 $c 次: $($p[0])" }
  $t = $t.Replace($p[0],$p[1])
}
[IO.File]::WriteAllText($file, $t, [Text.UTF8Encoding]::new($false))
"ok"
