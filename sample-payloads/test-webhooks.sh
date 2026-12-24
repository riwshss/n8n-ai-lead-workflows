#!/usr/bin/env bash
set -euo pipefail

# Replace with your own n8n instance URL.
# Use /webhook-test/... while clicking "Test workflow" in the editor,
# or /webhook/... after activating the workflow.
N8N_BASE_URL="${N8N_BASE_URL:-http://localhost:5678}"
MODE="${MODE:-webhook-test}"

echo "Sending sample lead payload to ${N8N_BASE_URL}/${MODE}/inbound-lead-enrichment"
curl -sS -X POST "${N8N_BASE_URL}/${MODE}/inbound-lead-enrichment" \
  -H "Content-Type: application/json" \
  --data-binary "@$(dirname "$0")/lead-webhook.json"
echo -e "\n"

echo "Sending sample support ticket to ${N8N_BASE_URL}/${MODE}/support-ticket-triage"
curl -sS -X POST "${N8N_BASE_URL}/${MODE}/support-ticket-triage" \
  -H "Content-Type: application/json" \
  --data-binary "@$(dirname "$0")/support-ticket.json"
echo -e "\n"
