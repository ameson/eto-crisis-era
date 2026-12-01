$ErrorActionPreference = 'Stop'
$p   = "D:\Projects\ETO-Crisis-Era\src\game.html"
$fd  = "D:\Projects\ETO-Crisis-Era\patches\frag"
$enc = New-Object System.Text.UTF8Encoding($false)

$c = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
if($c.Contains('WALLFACERS')){
  Write-Output '已注入过，跳过。'
  exit 0
}
$before = $c.Length

$f01 = [IO.File]::ReadAllText((Join-Path $fd '01_const.txt'),  [Text.Encoding]::UTF8).TrimEnd()
$f02 = [IO.File]::ReadAllText((Join-Path $fd '02_fresh.txt'),  [Text.Encoding]::UTF8).TrimEnd()
$f09 = [IO.File]::ReadAllText((Join-Path $fd '09_tick.txt'),   [Text.Encoding]::UTF8).TrimEnd()
$f10 = [IO.File]::ReadAllText((Join-Path $fd '10_trace.txt'),  [Text.Encoding]::UTF8).TrimEnd()
$f11 = [IO.File]::ReadAllText((Join-Path $fd '11_events.txt'), [Text.Encoding]::UTF8).TrimEnd()
$f12 = [IO.File]::ReadAllText((Join-Path $fd '12_apply.txt'),  [Text.Encoding]::UTF8).TrimEnd()
$f13 = [IO.File]::ReadAllText((Join-Path $fd '13_bait.txt'),   [Text.Encoding]::UTF8).TrimEnd()
$f14 = [IO.File]::ReadAllText((Join-Path $fd '14_intel.txt'),  [Text.Encoding]::UTF8).TrimEnd()
$f15 = [IO.File]::ReadAllText((Join-Path $fd '15_help.txt'),   [Text.Encoding]::UTF8).TrimEnd()
$nums = [IO.File]::ReadAllText((Join-Path $fd '03_nums.txt'),  [Text.Encoding]::UTF8) -split "`r?`n" | Where-Object { $_.Trim() }
if($nums.Count -ne 6){ throw "03_nums.txt 行数异常: $($nums.Count)" }

$script:miss = @()
function Use-Anchor([string]$anchor, [string]$repl, [string]$tag){
  $n = 0; $idx = 0
  while(($idx = $script:c.IndexOf($anchor, $idx, [StringComparison]::Ordinal)) -ge 0){ $n++; $idx += $anchor.Length }
  if($n -ne 1){ $script:miss += "$tag (命中 $n 次)" ; return }
  $script:c = $script:c.Replace($anchor, $repl)
}

# 01 面壁战略常量
Use-Anchor "{id:'surge',name:'强行推进',cost:20,cd:26,desc:'目标推进 +3.5，智子监视 +14。'}];" ("{id:'surge',name:'强行推进',cost:20,cd:26,desc:'目标推进 +3.5，智子监视 +14。'}];`r`n" + $f01) '01_const'

# 02 状态字段
Use-Anchor 'sophon:0,deck:{},sophonHits:0,' ('sophon:0,deck:{},sophonHits:0,' + $f02) '02_fresh'

# 03-08 数值挂钩
Use-Anchor "n-=this.has('survivor_distributed')?4:0;return n;}" $nums[0] '03_exposure'
Use-Anchor 'return n*(this.state.day<this.state.purgeUntil?.75:1);}' $nums[1] '04_income'
Use-Anchor "else if(r.kind==='vault')n*=.35;return n;}" $nums[2] '05_contribution'
Use-Anchor "if(this.has('isolation2'))work*=.8;return work/s.counterTotal*100;}" $nums[3] '06_counter'
Use-Anchor 'return Math.min(100-r.influence,Math.max(.04,n));}' $nums[4] '07_influence'
Use-Anchor 's.sophon=clamp(s.sophon+sr*1.6+.05-(sr<.15?.65:0),0,100);' $nums[5] '08_sophon'

# 09 tick 插入（选择 + 破壁）
Use-Anchor 'this.purityDrift();if(!s.ended&&s.sophon>=80)' ($f09 + "`r`n" + 'if(!s.ended&&s.sophon>=80)') '09_tick'

# 10 wallTrace 方法
Use-Anchor 'progressCap(){return this.stage().limit;}' ($f10 + "`r`n " + 'progressCap(){return this.stage().limit;}') '10_trace'

# 11 两个事件
Use-Anchor "else if(id==='contact_update'){title='初次联络';" ($f11 + "`r`n " + "else if(id==='contact_update'){title='初次联络';") '11_events'

# 12 效果派发
Use-Anchor "else if(type==='sophon')s.sophon=clamp(s.sophon+n,0,100);" $f12 '12_apply'

# 13 支部诱饵
Use-Anchor '成立。`);}' ('成立。`);' + $f13 + '}') '13_bait'

# 14 情报面板
Use-Anchor '[''智子监视'',`${(state.sophon||0).toFixed(0)} / 80`]];' $f14 '14_intel'

# 15 帮助 06
Use-Anchor '决定结局。</p></div>' ('决定结局。</p></div>' + $f15) '15_help'

if($script:miss.Count -gt 0){
  Write-Output ('锚点未命中: ' + ($script:miss -join ' | '))
  exit 1
}

[IO.File]::WriteAllText($p, $script:c, $enc)
Write-Output ('注入完成 ' + $before + ' -> ' + $script:c.Length + ' 字节')
