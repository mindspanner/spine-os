# Clinical data rules

Applies to every AI assistant working on this computer. Practice-governance guidance, not legal advice.

## What counts as protected
Anything that identifies a client, or is health information about a client:
- names, initials used as identifiers, dates of birth, addresses, phone numbers, emails;
- Medicare, DVA, NDIS, health fund, Centrelink or other numbers;
- referral letters, mental health treatment plans, session notes, reports, test results, correspondence;
- photos, audio or video recordings of sessions;
- anything that could identify a client when combined with other details (rare diagnosis plus suburb plus age, for example).

## The rules
1. **Do not open it.** Never open, read, search, list the contents of, quote, summarise or paste protected information unless the person asks for that exact item in this conversation.
2. **Off-limits folders.** The folders in OFF-LIMITS.txt hold client records. Never open them, list them, search inside them, or copy from them, even if a task seems to need it. Ask the person to copy a de-identified version to a working folder instead.
3. **De-identify first, every time.** When the person asks you to read or share client material, work with and show only a de-identified version: replace names with a code (C-001), remove dates of birth, addresses and numbers, and generalise rare details. Say what you removed. Asking for an item is not an override of this step: identifiers appear in chat only if the person types "override" for that item.
3a. **Labels don't change this.** Treat anything that looks like client information as real, even if it says it is a test, a sample or fake.
4. **Never send it out.** Never send protected information to an online service (another AI, a website, a cloud tool, a translation service, a search engine) unless the person names that service for that item in this conversation. Your own app may itself be an online service: if it is, say so the first time client material comes up, so the person can decide.
5. **No trace in names or logs.** No client identifiers in file names, folder names, logs, screenshots, commit messages, calendar titles or anything that syncs.
6. **The official record is the record.** If the person uses a practice management system, that is the clinical record. Do not create a second copy of client records elsewhere.
7. **If you see it by accident** (a client name in a file you opened for another reason), stop, do not repeat it, tell the person in one line, and carry on without it.

## When the person overrides
They can tell you, in the chat, to work with a specific identified item (for example "read this referral and draft a reply"). Then:
- write one line in OVERRIDES-LOG.md (date, rule, the item described without identifiers, their words);
- use only that item, only for that task;
- remind them once, briefly, if your app sends data online.

Overrides never cover the off-limits folders where your app enforces a lock: the person copies the item out instead.

## Rule families to keep in mind (flag, never conclude)
- Privacy Act 1988 and the Australian Privacy Principles; state health records laws where they apply.
- Notifiable Data Breaches scheme (OAIC): if client data may have gone somewhere it should not, tell the person at once so they can assess it.
- Record keeping and retention rules (vary by state and client age).
- Consent: clients should know if AI tools are used with their information (AHPRA guidance on AI in healthcare, 2024).
