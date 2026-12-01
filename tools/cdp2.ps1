param([string]$Js,[string]$Shot,[switch]$Start,[switch]$Stop,[switch]$Reload,[switch]$Mobile,[int]$W=390,[int]$H=844)
$ErrorActionPreference = 'Stop'
$chrome = "C:\Users\ameso\AppData\Local\Google\Chrome\Application\chrome.exe"
$dir = "D:\Projects\ETO-Crisis-Era"
$profile = Join-Path $dir ".chrome-profile"
$url = "file:///D:/Projects/ETO-Crisis-Era/src/game.html"
function Get-Target {
  $targets = Invoke-RestMethod "http://127.0.0.1:9223/json"
  $targets | Where-Object { $_.type -eq 'page' -and $_.url -like 'file:*' } | Select-Object -First 1
}
if ($Stop) {
  Get-Process chrome -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $chrome -and $_.CommandLine -like '*remote-debugging-port=9223*' } | Stop-Process -Force -ErrorAction SilentlyContinue
  "stopped"; exit 0
}
if ($Start) {
  New-Item -ItemType Directory -Force -Path $profile | Out-Null
  $argsList = @("--headless=new","--disable-gpu","--hide-scrollbars","--no-first-run","--disable-background-timer-throttling","--disable-backgrounding-occluded-windows","--disable-renderer-backgrounding","--disable-features=CalculateNativeWinOcclusion","--remote-debugging-port=9223","--user-data-dir=`"$profile`"","--window-size=1600,1000",$url)
  Start-Process -FilePath $chrome -ArgumentList $argsList | Out-Null
  Start-Sleep -Seconds 9
  "started"
}
$page = Get-Target
if (-not $page) { throw "no page target" }
$ws = New-Object System.Net.WebSockets.ClientWebSocket
$ws.ConnectAsync([Uri]$page.webSocketDebuggerUrl, [Threading.CancellationToken]::None).Wait()
$buf = New-Object byte[] 8000000
$script:mid = 0
function Send-Cdp([string]$method, $params) {
  $script:mid++
  $id = $script:mid
  $obj = @{ id = $id; method = $method }
  if ($params) { $obj.params = $params }
  $bytes = [Text.Encoding]::UTF8.GetBytes(($obj | ConvertTo-Json -Depth 12 -Compress))
  $ws.SendAsync([ArraySegment[byte]]::new($bytes), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, [Threading.CancellationToken]::None).Wait()
  while ($true) {
    $sb = New-Object System.Text.StringBuilder
    do {
      $r = $ws.ReceiveAsync([ArraySegment[byte]]::new($buf), [Threading.CancellationToken]::None).Result
      [void]$sb.Append([Text.Encoding]::UTF8.GetString($buf, 0, $r.Count))
    } while (-not $r.EndOfMessage)
    $msg = $sb.ToString() | ConvertFrom-Json
    if ($msg.id -eq $id) { return $msg }
  }
}
if ($Mobile) {
  Send-Cdp "Emulation.setDeviceMetricsOverride" @{ width = $W; height = $H; deviceScaleFactor = 3; mobile = $true } | Out-Null
  Send-Cdp "Emulation.setTouchEmulationEnabled" @{ enabled = $true; maxTouchPoints = 5 } | Out-Null
  Send-Cdp "Page.reload" @{ ignoreCache = $true } | Out-Null
  Start-Sleep -Seconds 10
}
if ($Reload) {
  $hook = "window.__errs=[];window.addEventListener('error',function(e){window.__errs.push(String(e.message)+' @'+String(e.lineno)+':'+String(e.colno))});window.addEventListener('unhandledrejection',function(e){window.__errs.push('rej:'+String((e.reason&&e.reason.stack)||e.reason))});"
  Send-Cdp "Page.addScriptToEvaluateOnNewDocument" @{ source = $hook } | Out-Null
  Send-Cdp "Page.reload" @{ ignoreCache = $true } | Out-Null
  Start-Sleep -Seconds 10
  $res = Send-Cdp "Runtime.evaluate" @{ expression = "JSON.stringify({errs:(window.__errs||[]).slice(0,6),boot:document.body.className})"; returnByValue = $true }
  $res.result | ConvertTo-Json -Depth 8
}

if ($Js) {
  $res = Send-Cdp "Runtime.evaluate" @{ expression = $Js; awaitPromise = $true; returnByValue = $true }
  $res.result | ConvertTo-Json -Depth 8
}
if ($Shot) {
  $cap = Send-Cdp "Page.captureScreenshot" @{ format = 'png'; captureBeyondViewport = $false }
  [IO.File]::WriteAllBytes($Shot, [Convert]::FromBase64String($cap.result.data))
  "shot: $Shot"
}
$ws.Dispose()
