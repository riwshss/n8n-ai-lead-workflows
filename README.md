<p align="center"><img src="./assets/hero-banner.png" alt="n8n AI Lead &amp; Ops Workflows — 3-in-1 Starter Pack" width="100%" /></p>

<p align="center">
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-10B981?style=flat-square" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/n8n-Import--Ready%20JSON-F97316?style=flat-square" alt="n8n: Import-Ready JSON" />
  <img src="https://img.shields.io/badge/Secrets-Zero%20Hardcoded-0EA5E9?style=flat-square" alt="Secrets: Zero Hardcoded" />
  <img src="https://img.shields.io/badge/Model-gpt--4o--mini%20(Swappable)-64748B?style=flat-square" alt="Model: gpt-4o-mini (Swappable)" />
</p>

# n8n AI Lead & Ops Workflows (3-in-1 Starter Pack)

Three clean, ready-to-import **n8n** workflow JSON templates for B2B lead routing, support ticket triage, and daily RSS AI digests. Built with strict JSON parsing, safe fallbacks, and zero hardcoded credentials.

> All templates use `gpt-4o-mini` by default (easy to swap to another chat model node) and clear `REPLACE_WITH_*` placeholders so you never risk importing hidden third-party IDs or secrets.

## Workflows Included

| File | Trigger | Core Logic | Outputs |
| --- | --- | --- | --- |
| [`workflows/01-ai-inbound-lead-enrichment.json`](./workflows/01-ai-inbound-lead-enrichment.json) | `POST` Webhook (`inbound-lead-enrichment`) | Normalizes fields + flags role inboxes → OpenAI grades `HIGH` / `MEDIUM` / `LOW` → safe JSON parse | Slack alert (`HIGH` only) + Google Sheets (`Leads` tab, all rows) |
| [`workflows/02-support-ticket-ai-triage.json`](./workflows/02-support-ticket-ai-triage.json) | `POST` Webhook (`support-ticket-triage`) | Normalizes ticket metadata → OpenAI classifies `billing`/`bug`/`feature`/`account` + `urgency` + draft reply | Slack escalation (`urgent` only) + Google Sheets (`Tickets` tab, all rows) |
| [`workflows/03-rss-newsletter-ai-digest.json`](./workflows/03-rss-newsletter-ai-digest.json) | Schedule Trigger (daily 08:00) | Reads RSS feed → deduplicates seen URLs via workflow static data → OpenAI writes a 5-bullet digest | HTTP `POST` to Slack / Discord incoming webhook |

## Architecture Overview

```mermaid
flowchart LR
  subgraph W1["01 · Inbound Lead Enrichment"]
    A1["Webhook Trigger"] --> A2["Normalize Lead Data"]
    A2 --> A3["OpenAI Lead Classifier"]
    A3 --> A4["Parse AI Classification"]
    A4 --> A5{"Is High Priority?"}
    A5 -- "HIGH" --> A6["Slack Priority Alert"]
    A4 --> A7["Log to Google Sheets"]
  end

  subgraph W2["02 · Support Ticket Triage"]
    B1["Webhook Trigger"] --> B2["Normalize Ticket Data"]
    B2 --> B3["OpenAI Ticket Triage"]
    B3 --> B4["Parse Triage Output"]
    B4 --> B5{"Is Urgent Ticket?"}
    B5 -- "urgent" --> B6["Slack Urgent Escalation"]
    B4 --> B7["Log Ticket to Google Sheets"]
  end

  subgraph W3["03 · Daily RSS Digest"]
    C1["Daily Schedule Trigger"] --> C2["RSS Feed Read"]
    C2 --> C3["Deduplicate & Limit Items"]
    C3 --> C4["OpenAI 5-Bullet Digest"]
    C4 --> C5["Format Webhook Payload"]
    C5 --> C6["Post Digest Webhook"]
  end
```

## Quick Start (3 Steps)

1. **Import from file**  
   In n8n, create a new workflow, open the top-right menu (`...`) → **Import from File**, and pick any `.json` file inside [`workflows/`](./workflows/).
2. **Replace placeholders**  
   Select your own saved credentials and replace the placeholder IDs listed in the table below. For Workflows 01 & 02, create Google Sheets tabs named `Leads` and `Tickets` (or rename the tab in the Sheets node).
3. **Send a test payload**  
   Click **Test workflow** (or **Listen for test event** on the Webhook node), then run:

   ```bash
   N8N_BASE_URL=http://localhost:5678 bash sample-payloads/test-webhooks.sh
   ```

   Switch `MODE=webhook` after activating the workflows:

   ```bash
   curl -X POST http://localhost:5678/webhook/inbound-lead-enrichment \
     -H "Content-Type: application/json" \
     --data-binary @sample-payloads/lead-webhook.json
   ```

## Placeholders Reference

| Placeholder | Where Used | What to Put |
| --- | --- | --- |
| `REPLACE_WITH_YOUR_OPENAI_CREDENTIAL_ID` | Workflows 01, 02, 03 | Select your OpenAI API credential inside the OpenAI node |
| `REPLACE_WITH_YOUR_SLACK_CREDENTIAL_ID` | Workflows 01, 02 | Select your Slack Bot Token credential (`chat:write` scope) |
| `REPLACE_WITH_SLACK_CHANNEL_ID` | Workflows 01, 02 | Target channel ID (e.g., `C0123456789`) |
| `REPLACE_WITH_YOUR_GOOGLE_SHEETS_CREDENTIAL_ID` | Workflows 01, 02 | Select your Google Sheets OAuth2 credential |
| `REPLACE_WITH_GOOGLE_SPREADSHEET_ID` | Workflows 01, 02 | Spreadsheet ID from the sheet URL (`/d/<SPREADSHEET_ID>/edit`) |
| `REPLACE_WITH_SLACK_OR_DISCORD_WEBHOOK_URL` | Workflow 03 | Incoming webhook URL (for Discord, swap payload key `text` → `content`) |

### Expected Sheet Columns

- **`Leads` tab (Workflow 01):** `Received At`, `Full Name`, `Email`, `Phone`, `Company`, `Source`, `Priority Tier`, `Category`, `AI Summary`, `Next Step`, `Role Email`
- **`Tickets` tab (Workflow 02):** `Received At`, `Ticket ID`, `Customer Name`, `Customer Email`, `Plan Tier`, `Category`, `Urgency`, `Subject`, `AI Summary`, `Draft Reply`

## Common Gotchas

- **Webhook returns 404 during testing:** n8n serves `/webhook-test/<path>` only while actively listening in the editor; production `/webhook/<path>` URLs work only after toggling the workflow **Active**.
- **Model wraps JSON in Markdown fences:** Both Code parser nodes automatically strip leading ```` ```json ```` / trailing ```` ``` ```` fences and fall back safely to `MEDIUM` / `normal` if parsing fails (`ai_parse_fallback: true`).
- **Workflow 03 static deduplication during manual tests:** `$getWorkflowStaticData('global')` persists seen URLs across *active scheduled* runs, not always across manual test clicks. If a scheduled run finds zero unseen articles, the Code node intentionally returns `[]` to skip the OpenAI call and save tokens.

## License

MIT — see [LICENSE](./LICENSE).

---

### Need a Custom n8n Workflow?

These templates are maintained by **QuietShip Dev** (`QuietShip Studio`). If you need a bespoke multi-step workflow, custom API mapping, error-handling branch, or clean handoff documentation (delivered async text-only, fixed scope — no calls):

- Demos & capabilities: [https://riwshss.github.io/quietship-studio/](https://riwshss.github.io/quietship-studio/)
- Fixed-scope packages: [https://www.fiverr.com/riwshss](https://www.fiverr.com/riwshss)
