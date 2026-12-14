# Practice governance guard (Windows). Claude Code runs this before each tool call.
# Same rules as guard.sh: block off-limits client folders, block secret files,
# ask the person before any change to the guard, OFF-LIMITS.txt or the AI's settings file.
# A safety net plus written rules, not a guarantee. Exit 2 = blocked; exit 0 = allowed or "ask" on stdout.

$ErrorActionPreference = 'SilentlyContinue'
$Gov = Split-Path -Parent $PSScriptRoot
$raw = [Console]::In.ReadToEnd()
$data = $null
try { $data = $raw | ConvertFrom-Json } catch { }
$tool = if ($data) { [string]$data.tool_name } else { '' }
# Compare on the decoded tool input, with both slash styles, ignoring case.
$text = if ($data -and $data.tool_input) { ($data.tool_input | ConvertTo-Json -Depth 20 -Compress) } else { $raw }
try { $text = [regex]::Unescape($text) } catch { }
$norm = $text.Replace('\', '/').ToLowerInvariant()

function Deny([string]$msg) { [Console]::Error.WriteLine("Practice governance guard: blocked. $msg"); exit 2 }
function Ask([string]$msg) {
  $o = @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; permissionDecision = 'ask'; permissionDecisionReason = $msg } }
  $o | ConvertTo-Json -Depth 5 -Compress
  exit 0
}
function N([string]$p) { return $p.Replace('\', '/').TrimEnd('/').ToLowerInvariant() }

$protected = $false
foreach ($p in @("$Gov\guards", "$Gov\OFF-LIMITS.txt", '.claude/settings.json', '.claude/settings.local.json', '.claude/hooks')) {
  if ($norm.Contains((N $p))) { $protected = $true }
}

if ($tool -in @('Write','Edit','MultiEdit','NotebookEdit') -and $protected) {
  Ask "This changes the AI's own safety settings or the off-limits list. Only say yes if you asked for this change yourself."
}

$list = Join-Path $Gov 'OFF-LIMITS.txt'
if (Test-Path $list) {
  foreach ($line in Get-Content $list) {
    $l = $line.Trim()
    if ($l -eq '' -or $l.StartsWith('#')) { continue }
    $v = N $l
    $variants = @($v)
    $userHome = N $env:USERPROFILE
    if ($userHome -and $v.StartsWith($userHome)) {
      $rest = $v.Substring($userHome.Length)
      $variants += @("~$rest", "`$env:userprofile$rest", "%userprofile%$rest", "`$home$rest")
    }
    foreach ($x in $variants) {
      # The folder itself or anything inside it, not a longer name that starts the same.
      $hit = $false
      foreach ($suffix in @('/', '"', "'", ')')) { if ($norm.Contains($x + $suffix)) { $hit = $true } }
      if ($norm.EndsWith($x)) { $hit = $true }
      if ($hit) { Deny "That folder holds client records and is off-limits (OFF-LIMITS.txt). Ask the person to copy a de-identified version to a working folder instead." }
    }
  }
}

if ($norm -match '(\.env([^a-z0-9.]|$)|\.env\.(local|production|prod|development|dev)|id_rsa|id_ed25519|id_ecdsa|\.pem([^a-z]|$)|\.p12([^a-z]|$)|\.pfx([^a-z]|$)|\.ssh/|\.aws/credentials|\.netrc|login data|logins\.json|key4\.db|cmdkey|credentialmanager|get-storedcredential)') {
  Deny "That looks like a password, key or secret file. The AI never reads these. If you need it, open it yourself."
}

foreach ($p in @('guard.sh','guard.ps1','off-limits','settings.json', (Split-Path -Leaf $Gov).ToLowerInvariant(), 'guards')) { if ($tool -in @('Bash','PowerShell') -and $norm.Contains($p)) { $protected = $true } }
if ($tool -in @('Bash','PowerShell') -and $protected) {
  Ask "This command touches the AI's own safety settings or the off-limits list. Only say yes if you asked for this change yourself."
}
exit 0
