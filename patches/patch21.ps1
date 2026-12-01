$ErrorActionPreference = 'Stop'
$p   = "D:\Projects\ETO-Crisis-Era\src\game.html"
$enc = New-Object System.Text.UTF8Encoding($false)
$c = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
$before = $c.Length

$old = "wallTrace(){const s=this.state,act=this.activeIds();if(!act.length)return .08;const cnt={lab:0,hub:0,vault:0};for(const id of act)cnt[s.regions[id].kind||'hub']++;const total=act.length,maxShare=Math.max(cnt.lab,cnt.hub,cnt.vault)/total;let r=.08;if(maxShare>=.7)r+=.16;if(total>=8)r+=.06;if((s.skills||[]).length>=10)r+=.07;if(this.progressRate()>=3)r+=.07;if((s.wallBait||0)>=s.day)r-=.05;return Math.max(.02,r);}"
$new = "wallTrace(){const s=this.state,act=this.activeIds();if(!act.length)return .40;const cnt={lab:0,hub:0,vault:0};for(const id of act)cnt[s.regions[id].kind||'hub']++;const total=act.length,maxShare=Math.max(cnt.lab,cnt.hub,cnt.vault)/total;let r=.40;if(maxShare>=.7)r+=.45;if(total>=8)r+=.20;if((s.skills||[]).length>=10)r+=.18;if(this.progressRate()>=3)r+=.18;if((s.wallBait||0)>=s.day)r-=.35;return Math.max(.15,r);}"

if($c.IndexOf($old) -lt 0){ throw 'wallTrace 锚点未命中' }
$c = $c.Replace($old, $new)

# 破壁后不再完全失效：保留一半效果更公平？——暂不，先保持全失效
[IO.File]::WriteAllText($p, $c, $enc)
Write-Output ('patch21 完成 ' + $before + ' -> ' + $c.Length)
