# 构建：把源码复制为部署入口
$root = Split-Path -Parent $PSScriptRoot
Copy-Item (Join-Path $root 'src\game.html') (Join-Path $root 'index.html') -Force
Get-Item (Join-Path $root 'index.html') | Select-Object Name, Length
