$ErrorActionPreference='Stop'
$file="C:\Users\ameso\AppData\Local\Doubao\User Data\Default\.doubao\agent_mode\workspace\.sessions\38457685709363458\agents\m_0cwGze4NWqn\eto\index-v2.html"
$t=[IO.File]::ReadAllText($file)
$script:n=0
function Fix($o,$nn,$tag){
  $c=([regex]::Matches($script:t,[regex]::Escape($o))).Count
  if($c -ne 1){ throw "[$tag] match=$c" }
  $script:t=$script:t.Replace($o,$nn); $script:n++
}

$calc=@'
 const won=state.ended==='won';
 const hits=state.sophonHits||0;
 const score=100-state.day*.28-Math.max(0,game.exposure()-50)*.35-Math.max(0,state.counter-50)*.3-hits*5;
 const grade=!won?'D':score>=55?'S':score>=40?'A':score>=25?'B':'C';
 const gradeNote=`评分 ${Math.round(Math.max(0,score))} · 暴露 ${game.exposure().toFixed(0)} · 调查 ${state.counter.toFixed(0)} · 智子干预 ${hits} 次`;
'@

Fix " const won=state.ended==='won';" $calc 'grade-calc'

Fix '</div></div><div class="end-actions">' '</div><div class="ending-grade"><span>行动评级</span><strong>${grade}</strong><small>${gradeNote}</small></div></div><div class="end-actions">' 'grade-html'

[IO.File]::WriteAllText($file,$t,[Text.UTF8Encoding]::new($false))
"patched $n, size $((Get-Item $file).Length)"
