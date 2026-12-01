$ErrorActionPreference = 'Stop'
$html = "D:\Projects\ETO-Crisis-Era\src\game.html"
$outDir = "D:\Projects\ETO-Crisis-Era\src\js"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
Get-ChildItem $outDir -Filter 'm*.js' -ErrorAction SilentlyContinue | Remove-Item -Force

$c = [IO.File]::ReadAllText($html, [Text.Encoding]::UTF8)
$rx = [regex]'(?is)<script([^>]*)>(.*?)</script>'
$enc = New-Object System.Text.UTF8Encoding($false)
$i = 0; $list = @()
foreach($m in $rx.Matches($c)){
  $attr = $m.Groups[1].Value
  if($attr -match 'src\s*='){ continue }
  if($attr -match 'type\s*=\s*"(application/json|text/template|text/plain)"'){ continue }
  $i++
  $f = Join-Path $outDir ('m{0:D2}.js' -f $i)
  [IO.File]::WriteAllText($f, $m.Groups[2].Value, $enc)
  $list += $f
}
Write-Output ("抽出脚本块: " + $i)

$fail = 0
foreach($f in $list){
  $o = & node --check $f 2>&1
  if($LASTEXITCODE -ne 0){
    $fail++
    Write-Output ("FAIL " + (Split-Path $f -Leaf))
    Write-Output ($o | Select-Object -First 6)
  }
}
Write-Output ("语法检查: " + ($list.Count - $fail) + " 通过 / " + $fail + " 失败")
if($fail -gt 0){ exit 1 }
