# Prospect screening

The Desk's Reach role needs a fitting list, not a scraped one. This folder turns
a short list of real businesses into a screened batch with one factual
observation per lead and a draft opener.

## Files

```text
candidates.example.json   shape of the input
candidates.json           your working list (git-ignored)
screen.mjs                fetch and score each candidate
import.mjs                push the batch into the Desk
outreach-<date>.md        ranked brief with drafts (git-ignored)
desk-import-<date>.json   payload for the Desk (git-ignored)
screen-<date>.json        raw measurements (git-ignored)
```

Real business names, phone numbers and addresses never belong in git. Only the
scripts and the example file are tracked.

## Workflow

```bash
# 1. copy the example and fill it with businesses you actually found
cp candidates.example.json candidates.json

# 2. check what each one's web presence does today
node tools/prospect/screen.mjs

# 3. read the brief, fix anything that is not true, then load the Desk
DESK_API=https://api.medyspace.co.ke \
DESK_EMAIL=you@medyspace.co.ke \
DESK_PASSWORD='...' \
node tools/prospect/import.mjs
```

`import.mjs` signs in with email and password, or uses `DESK_TOKEN` and
`DESK_WORKSPACE` when you already have a session. Local development can use the
dev session with `DEV_AUTH=true` and only `DESK_EMAIL`.

`import.mjs` is idempotent: a lead is skipped when the business already exists,
and a draft is skipped when the same lead and subject are already queued.
Nothing is ever sent; drafts land in Approvals as `pending`.

## What the score means

| Weight | Signal |
| ------ | ------ |
| 5 | a finding verified by hand (for example, the domain serving spam) |
| 4 | no site listed, site does not load, or no mobile viewport |
| 3 | no HTTPS |
| 2 | no booking or WhatsApp route on the page |
| 1 | missing page title |

Only leads scoring 3 or more reach the pipeline. The brief keeps every
candidate, including the ones that turned out to be a poor fit, so the same
business is not screened twice.

## Rules the drafts follow

- One specific observation, taken from a measurement or a directory listing.
- One ask.
- No invented claims, clients, metrics or urgency.
- An opt-out line, and no follow-up to anyone who declines.
- A human approves every message in the Desk before it can send.

## Before sending

Open the site on a phone yourself. If the observation is no longer true, edit
the draft or drop the lead. For phone-only leads the draft is a call script, not
an email.
