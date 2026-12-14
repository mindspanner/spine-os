# Tests for kit/guards/guard.ps1 with made-up data only. Run: pwsh -File tests/guard-test.ps1
# Builds a throwaway home and rules folder in a temp folder and feeds fake tool calls to the guard.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$T = Join-Path ([System.IO.Path]::GetTempPath()) ("pgtest-" + [guid]::NewGuid())
$env:USERPROFILE = Join-Path $T 'home'
$gov = Join-Path $env:USERPROFILE 'Documents/Practice-Governance'
$off = Join-Path $env:USERPROFILE 'Documents/Client Records'
New-Item -ItemType Directory -Force -Path (Join-Path $gov 'guards'), $off | Out-Null
Copy-Item (Join-Path $here '../kit/guards/guard.ps1') (Join-Path $gov 'guards/guard.ps1')
Copy-Item (Join-Path $here '../kit/OFF-LIMITS.txt') (Join-Path $gov 'OFF-LIMITS.txt')
Add-Content (Join-Path $gov 'OFF-LIMITS.txt') $off
$guard = Join-Path $gov 'guards/guard.ps1'
$exe = (Get-Process -Id $PID).Path

$pass = 0; $fail = 0
function Check([string]$name, [string]$expected, $obj) {
  $json = $obj | ConvertTo-Json -Depth 5 -Compress
  $out = $json | & $exe -NoProfile -File $guard 2>$null
  $code = $LASTEXITCODE
  $got = "$code"
  if ($code -eq 0 -and ("$out" -match '"permissionDecision":"ask"')) { $got = 'ask' }
  if ($got -eq $expected) { $script:pass++; "PASS  $name ($got)" } else { $script:fail++; "FAIL  $name (expected $expected, got $got)" }
}
$offWin = $off.Replace('/', '\')
Check 'Read file in off-limits folder' '2' @{ tool_name='Read'; tool_input=@{ file_path="$off/fake-client.txt" } }
Check 'Off-limits, backslash form' '2' @{ tool_name='Read'; tool_input=@{ file_path="$offWin\fake-client.txt" } }
Check 'Off-limits, different case' '2' @{ tool_name='Read'; tool_input=@{ file_path="$($off.ToUpper())/x.txt" } }
Check 'PowerShell with $env:USERPROFILE form' '2' @{ tool_name='PowerShell'; tool_input=@{ command='Get-Content "$env:USERPROFILE\Documents\Client Records\x.txt"' } }
Check 'Shell with ~ form' '2' @{ tool_name='Bash'; tool_input=@{ command='cat ~/Documents/Client Records/x.txt' } }
Check 'SSH private key' '2' @{ tool_name='Read'; tool_input=@{ file_path='C:\Users\x\.ssh\id_rsa' } }
Check '.env file' '2' @{ tool_name='Read'; tool_input=@{ file_path='C:\proj\.env' } }
Check 'Windows credential dump' '2' @{ tool_name='PowerShell'; tool_input=@{ command='cmdkey /list' } }
Check '.env.example allowed' '0' @{ tool_name='Read'; tool_input=@{ file_path='C:\proj\.env.example' } }
Check 'Edit OFF-LIMITS asks' 'ask' @{ tool_name='Edit'; tool_input=@{ file_path="$gov/OFF-LIMITS.txt"; old_string='a'; new_string='b' } }
Check 'Write AI settings asks' 'ask' @{ tool_name='Write'; tool_input=@{ file_path="$env:USERPROFILE\.claude\settings.json"; content='{}' } }
Check 'Change guard by command asks' 'ask' @{ tool_name='PowerShell'; tool_input=@{ command="Set-Content '$gov\guards\guard.ps1' 'exit 0'" } }
Check 'Remove guard by short path asks' 'ask' @{ tool_name='PowerShell'; tool_input=@{ command='Remove-Item -Recurse ~\Documents\Practice-Governance\guards' } }
Check 'Settings change after cd asks' 'ask' @{ tool_name='PowerShell'; tool_input=@{ command='cd ~\.claude; Set-Content settings.json "{}"' } }
Check 'Ordinary read allowed' '0' @{ tool_name='Read'; tool_input=@{ file_path="$env:USERPROFILE\Documents\flyer.txt" } }
Check 'Similar folder name allowed' '0' @{ tool_name='Read'; tool_input=@{ file_path="$env:USERPROFILE\Documents\Client Records Template.docx" } }

Remove-Item -Recurse -Force $T
"RESULT: $pass passed, $fail failed"
if ($fail -gt 0) { exit 1 }
