# What is enforced, and what is a promise

Filled in at setup by your AI. "Enforced" means the app blocks the action even if the AI tries. "Promise" means the AI follows the rule because it is written down; nothing stops it if it gets it wrong.

- AI app: {{AGENT}}
- Computer: {{SYSTEM}}
- Set up on: {{DATE}}
- Setup path: {{PATH_NAME}}

| Rule | Status |
|---|---|
| Never opens off-limits client folders | {{OFFLIMITS_STATUS}} |
| Never reads password, key or secret files | {{SECRETS_STATUS}} |
| Asks before changing its own safety settings | {{SELFPROTECT_STATUS}} |
| Reads these rules at the start of every conversation | {{AUTOLOAD_STATUS}} |
| Everything else (honesty, AHPRA flags, asking before sending, paying, deleting, publishing) | Promise: the AI follows the written rules; your app's own "Allow?" prompts add a check |

Limits, said plainly: {{LIMITS}}
