#!/usr/bin/env bash
set -euo pipefail

DEMO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UPLOAD_ROOT="$DEMO_ROOT/manual_upload"
SERVICE_URL="https://thalassa-demo.onrender.com"

pause() { read -p "  Press ENTER when ready to continue... " _; }

banner() {
  echo ""
  echo "============================================================"
  echo "  $1"
  echo "============================================================"
}

open_folder() {
  local folder="$1"
  if command -v open >/dev/null 2>&1; then
    open "$folder"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$folder"
  else
    echo "  (Open this folder manually: $folder)"
  fi
}

banner "THALASSA SEAFOODS - STAGE-BY-STAGE COPILOT UPLOAD"
cat <<EOF
This runbook walks through the 4-stage Omilia Copilot demo.
At each stage you'll upload specific files, then run test calls
to show what the agent can / cannot do.

Mock API server: $SERVICE_URL
Live API docs:   $SERVICE_URL/docs
Cheatsheet:      $SERVICE_URL/cheatsheet

Before you start:
  1. The Render server is up (run deploy.sh first)
  2. Your Copilot tenant is ready
  3. You've reviewed DEMO_CHEATSHEET.md

EOF
pause

# STAGE 1
banner "STAGE 1 - Upload FAQ content"
echo "Folder: $UPLOAD_ROOT/1_faq/"
echo "Files:  index.html, faq_document.docx"
echo ""
echo "TALKING POINT:"
echo "  \"The agent now has product knowledge. Ask it about species,"
echo "   cold chain, delivery windows, payment terms. It can inform"
echo "   - but it can't ACT yet. Watch what happens when I ask it"
echo "   to check an order status...\""
open_folder "$UPLOAD_ROOT/1_faq"
pause

# STAGE 2
banner "STAGE 2 - Upload OpenAPI spec"
echo "Folder: $UPLOAD_ROOT/2_api_specs/"
echo "File:   thalassa-demo_api.yaml"
echo ""
echo "TALKING POINT:"
echo "  \"Now the agent has system access. It pulls orders, processes"
echo "   claims, calls real endpoints. But watch - it's NOT verifying"
echo "   caller identity before sharing sensitive info. That's a"
echo "   compliance violation. It works, but it's doing it wrong.\""
open_folder "$UPLOAD_ROOT/2_api_specs"
pause

# STAGE 3
banner "STAGE 3 - Upload policies and SOPs"
echo "Folder: $UPLOAD_ROOT/3_policies_and_sops/"
echo "Files:  12 policies + SOPs (one pair per use case)"
echo ""
echo "TALKING POINT:"
echo "  \"Now it follows procedure - verifies identity before sharing"
echo "   anything, reads disclaimers, escalates properly. But watch"
echo "   what happens when the caller DOESN'T have their Account ID..."
echo "   the agent gets stuck.\""
open_folder "$UPLOAD_ROOT/3_policies_and_sops"
pause

# STAGE 4
banner "STAGE 4 - Upload human call transcripts (SELF-LEARNING)"
echo "Folder: $UPLOAD_ROOT/4_call_transcripts/"
echo "Files:  20 Stage-4 transcripts across all 6 use cases"
echo ""
echo "TALKING POINT:"
echo "  \"Same scenario - caller has no Account ID. Instead of getting"
echo "   stuck, the agent asks alternative questions: DOB of account,"
echo "   restaurant name, shipping address. Just like your best human"
echo "   agents do. It LEARNED that from analyzing their calls."
echo "   That's the self-learning engine. No engineer wrote that code."
echo "   The agent picked it up from patterns in your real transcripts.\""
open_folder "$UPLOAD_ROOT/4_call_transcripts"
pause

banner "DEMO COMPLETE - wrap-up"
cat <<EOF
You have now shown:
  [x] Stage 1: FAQ knowledge
  [x] Stage 2: API access (with compliance gap)
  [x] Stage 3: Policy-compliant (but rigid)
  [x] Stage 4: Self-learning (handles edge cases gracefully)

Suggested close:
  "The point is - you don't have to write rules for every edge case.
   Your agents already handle them. Copilot learns from them."

To tear down the Render service after the demo:
  ./deploy/teardown.sh

EOF
