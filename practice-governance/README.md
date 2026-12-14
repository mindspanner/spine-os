# Practice governance kit (for psychologists and other health practitioners in Australia)

A small folder of plain-English rules that your AI assistant follows on your computer: it keeps client information out of chat and away from your client-record folders, flags possible AHPRA advertising, privacy and liability issues before anything goes out, asks before it sends, pays, publishes or deletes, and tells you what it is sure of and what it is guessing.

**To set it up:** open `PASTE.md`, copy the text between the lines into your AI assistant, and press Enter. Works with any assistant: those that can work with files get the full folder (Claude Code also gets a real safety lock); chat-only assistants get a short block for their settings.

**What is in it:** `SETUP-FOR-AI.md` (the instructions your AI follows) and `kit/` (the rules it installs). Read anything first; nothing here runs on its own.

| | Locked (blocks the usual ways in; a safety net, not a guarantee) | Promise (written rules) |
|---|---|---|
| Claude Code with the safety lock | off-limits client folders · password and key files · asks before changing the lock | everything else |
| Other apps that can write files | none | all rules, plus the app's own "Allow?" prompts |
| Chat-only apps | none | the short custom-instructions block |

Practice-governance guidance, not legal advice. Undo at any time: tell your AI "uninstall my practice rules". Licence: `LICENSE-NOTE.md`.
