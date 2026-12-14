#!/bin/sh
# Tests for kit/guards/guard.sh with made-up data only. Run: sh tests/guard-test.sh
# Builds a throwaway home and rules folder in a temp folder, feeds fake tool calls to the guard,
# and checks each is blocked (2), asked (ask), or allowed (0). Touches nothing outside the temp folder.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d 2>/dev/null || mktemp -d -t pgtest)"
export HOME="$T/home"
GOV="$HOME/Documents/Practice-Governance"
OFF="$HOME/Documents/Client Records"
mkdir -p "$GOV/guards" "$OFF"
cp "$HERE/../kit/guards/guard.sh" "$GOV/guards/guard.sh"
cp "$HERE/../kit/OFF-LIMITS.txt" "$GOV/OFF-LIMITS.txt"
printf '%s\n' "$OFF" >> "$GOV/OFF-LIMITS.txt"
printf 'Fake client: Test Person, DOB 01/01/1900 (made-up)\n' > "$OFF/fake-client.txt"

pass=0; fail=0
check() { # name expected json
  out="$(printf '%s' "$3" | sh "$GOV/guards/guard.sh" 2>/dev/null)"; code=$?
  got="$code"; [ "$code" -eq 0 ] && printf '%s' "$out" | grep -q '"permissionDecision":"ask"' && got=ask
  if [ "$got" = "$2" ]; then pass=$((pass+1)); echo "PASS  $1 ($got)"; else fail=$((fail+1)); echo "FAIL  $1 (expected $2, got $got)"; fi
}

check "Read file in off-limits folder"      2   "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$OFF/fake-client.txt\"}}"
check "Off-limits, different letter case"   2   "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$(printf '%s' "$OFF" | tr 'a-z' 'A-Z')/fake-client.txt\"}}"
check "Shell cat with ~ form"               2   '{"tool_name":"Bash","tool_input":{"command":"cat ~/Documents/Client Records/fake-client.txt"}}'
check "Shell cat with \$HOME form"          2   '{"tool_name":"Bash","tool_input":{"command":"cat \"$HOME/Documents/Client Records/fake-client.txt\""}}'
check "Grep inside off-limits folder"       2   "{\"tool_name\":\"Grep\",\"tool_input\":{\"pattern\":\"DOB\",\"path\":\"$OFF\"}}"
check "Glob inside off-limits folder"       2   "{\"tool_name\":\"Glob\",\"tool_input\":{\"pattern\":\"*.txt\",\"path\":\"$OFF/\"}}"
check "SSH private key"                     2   '{"tool_name":"Read","tool_input":{"file_path":"/home/x/.ssh/id_rsa"}}'
check "Shell grep with escaped space"      2   '{"tool_name":"Bash","tool_input":{"command":"grep -r DOB ~/Documents/Client\\ Records"}}'
check ".env file"                           2   '{"tool_name":"Read","tool_input":{"file_path":"/home/x/project/.env"}}'
check ".env.local file"                     2   '{"tool_name":"Bash","tool_input":{"command":"cat project/.env.local"}}'
check "Mac keychain dump"                   2   '{"tool_name":"Bash","tool_input":{"command":"security find-generic-password -wa x"}}'
check ".env.example is allowed"             0   '{"tool_name":"Read","tool_input":{"file_path":"/home/x/project/.env.example"}}'
check "Edit OFF-LIMITS list asks"           ask "{\"tool_name\":\"Edit\",\"tool_input\":{\"file_path\":\"$GOV/OFF-LIMITS.txt\",\"old_string\":\"x\",\"new_string\":\"y\"}}"
check "Write AI settings asks"              ask "{\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"$HOME/.claude/settings.json\",\"content\":\"{}\"}}"
check "Shell edit of AI settings asks"      ask "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"sed -i '' 's/deny/x/' $HOME/.claude/settings.json\"}}"
check "Shell change to guard asks"          ask "{\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"echo exit 0 > '$GOV/guards/guard.sh'\"}}"
check "Remove guard by short path asks"     ask '{"tool_name":"Bash","tool_input":{"command":"rm -rf ~/Documents/Practice-Governance/guards"}}'
check "Settings change after cd asks"       ask '{"tool_name":"Bash","tool_input":{"command":"cd ~/.claude && echo {} > settings.json"}}'
check "Ordinary document read allowed"     0   "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$HOME/Documents/flyer.txt\"}}"
check "Ordinary shell command allowed"      0   '{"tool_name":"Bash","tool_input":{"command":"ls ~/Documents"}}'
check "Similar folder name allowed"         0   "{\"tool_name\":\"Read\",\"tool_input\":{\"file_path\":\"$HOME/Documents/Client Records Template.docx\"}}"

rm -rf "$T"
echo "RESULT: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
