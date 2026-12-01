$ErrorActionPreference = 'Stop'
$p   = "D:\Projects\ETO-Crisis-Era\src\game.html"
$enc = New-Object System.Text.UTF8Encoding($false)
$c = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
if($c.Contains('window.__ETO_WALL')){ Write-Output '已注入，跳过。'; exit 0 }
$before = $c.Length

# 1) 在 WALLFACERS 数组结尾 ]; 之后挂到 window
$i = $c.IndexOf("{id:'infiltrate'")
if($i -lt 0){ throw '未找到 WALLFACERS 末项' }
$j = $c.IndexOf('];', $i)
if($j -lt 0){ throw '未找到 WALLFACERS 数组结尾' }
$c = $c.Insert($j + 2, "`r`nwindow.__ETO_WALL=WALLFACERS;")

# 2) renderIntel 改用 window 引用
$o2 = "((WALLFACERS.find(w=>w.id===state.wallfacer)||{}).name||'—')"
if($c.IndexOf($o2) -lt 0){ throw 'renderIntel 锚点未命中' }
$c = $c.Replace($o2, "(((window.__ETO_WALL||[]).find(w=>w.id===state.wallfacer)||{}).name||'—')")

[IO.File]::WriteAllText($p, $c, $enc)
Write-Output ('patch20 完成 ' + $before + ' -> ' + $c.Length)
