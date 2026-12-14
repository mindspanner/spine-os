#!/bin/sh
# Practice governance guard (Mac and Linux). Claude Code runs this before each tool call.
# It reads the tool call (JSON) on standard input and:
#   1. blocks anything that names a folder listed in OFF-LIMITS.txt (client records);
#   2. blocks anything that names a secret file (keys, .env, SSH, keychains, browser passwords);
#   3. asks the person before any change to the guard, OFF-LIMITS.txt or the AI's settings file.
# A safety net plus written rules, not a guarantee: a search started from a parent folder,
# or a path built up in pieces, can get past a text check. Plain-English rules: CLINICAL-DATA-RULES.md.
# Exit 2 = blocked (the message goes back to the AI). Exit 0 = allowed, or an "ask" decision on stdout.

GOV="$(cd "$(dirname "$0")/.." && pwd)"
INPUT="$(cat)"

deny() {
  echo "Practice governance guard: blocked. $1" >&2
  exit 2
}

ask() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"%s"}}\n' "$1"
  exit 0
}

TOOL="$(printf '%s' "$INPUT" | sed -n 's/.*"tool_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"

# Files the AI must not change without the person saying yes in an "Allow?" prompt.
PROTECTED=0
# Short names too, so a relative path or a "cd" first still asks (over-asking is the safe side).
for p in "$GOV/guards" "guard.sh" "guard.ps1" "OFF-LIMITS" "settings.json" "settings.local.json" ".claude/hooks"; do
  if printf '%s' "$INPUT" | grep -F -i -q -- "$p"; then PROTECTED=1; fi
done
# For shell commands, any mention of the rules folder or a "guards" folder also asks.
SHELLPROT=$PROTECTED
for p in "$(basename "$GOV")" "guards"; do
  if printf '%s' "$INPUT" | grep -F -i -q -- "$p"; then SHELLPROT=1; fi
done

case "$TOOL" in
  Write|Edit|MultiEdit|NotebookEdit)
    if [ "$PROTECTED" -eq 1 ]; then
      ask "This changes the AI's own safety settings or the off-limits list. Only say yes if you asked for this change yourself."
    fi ;;
esac

# 1. Off-limits client folders.
if [ -f "$GOV/OFF-LIMITS.txt" ]; then
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(printf '%s' "$line" | sed 's/[[:space:]]*$//; s:/*$::')"
    case "$line" in ''|'#'*) continue ;; esac
    tl="$(printf '%s' "$line" | sed "s:^$HOME:~:")"
    hl="$(printf '%s' "$line" | sed "s:^$HOME:\$HOME:")"
    # Also the forms a shell uses for spaces: "Client\ Records" (shown as Client\\ Records in the request).
    for v in "$line" "$tl" "$hl" "$(printf '%s' "$line" | sed 's/ /\\\\ /g')" "$(printf '%s' "$tl" | sed 's/ /\\\\ /g')"; do
      # Match the folder itself or anything inside it, not a longer name that starts the same.
      if printf '%s' "$INPUT" | grep -F -i -q -e "$v/" -e "$v\"" -e "$v\\" -e "$v'" -e "$v)"; then
        deny "That folder holds client records and is off-limits (OFF-LIMITS.txt). Ask the person to copy a de-identified version to a working folder instead."
      fi
    done
  done < "$GOV/OFF-LIMITS.txt"
fi

# 2. Secret files.
if printf '%s' "$INPUT" | grep -E -i -q '(\.env([^a-z0-9.]|$)|\.env\.(local|production|prod|development|dev)|id_rsa|id_ed25519|id_ecdsa|\.pem([^a-z]|$)|\.p12([^a-z]|$)|\.pfx([^a-z]|$)|\.ssh/|\.aws/credentials|\.netrc|Keychains/|find-generic-password|find-internet-password|Login Data|logins\.json|key4\.db)'; then
  deny "That looks like a password, key or secret file. The AI never reads these. If you need it, open it yourself."
fi

# 3. Commands that touch the guard or settings: ask the person.
case "$TOOL" in
  Bash|PowerShell)
    if [ "$SHELLPROT" -eq 1 ]; then
      ask "This command touches the AI's own safety settings or the off-limits list. Only say yes if you asked for this change yourself."
    fi ;;
esac

exit 0
