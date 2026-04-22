#!/usr/bin/env bash
set -euo pipefail

RENDER_API_KEY="rnd_dpmybFPmJfiyWvU99GpBlXadVIzU"
SERVICE_NAME="thalassa-demo"
REGION="oregon"
BRANCH="main"

usage() {
  cat <<'EOF'
Usage: ./deploy.sh --repo <https://github.com/owner/repo>

Deploys the Thalassa Seafoods demo to Render.

Required arguments:
  --repo <url>     Public Git repo URL containing this demo
                   (Render free tier requires a Git repo)

Optional:
  --branch <name>  Git branch to deploy (default: main)
  --help           Show this help

If you have not pushed the demo to a Git repo yet:
  1. Create a new public GitHub repo
  2. From output/thalassa-demo/:
       git init -b main
       git add .
       git commit -m "Initial thalassa demo"
       git remote add origin <your-repo-url>
       git push -u origin main
  3. Re-run this script with --repo <your-repo-url>
EOF
}

REPO_URL=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo) REPO_URL="$2"; shift 2;;
    --branch) BRANCH="$2"; shift 2;;
    --help|-h) usage; exit 0;;
    *) echo "Unknown argument: $1"; usage; exit 1;;
  esac
done

if [[ -z "$REPO_URL" ]]; then
  usage
  exit 1
fi

for tool in curl jq; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "[deploy] ERROR — required tool '$tool' not found on PATH."
    exit 1
  fi
done

echo "[deploy] Fetching Render owner ID..."
OWNER_ID=$(curl -s -H "Authorization: Bearer $RENDER_API_KEY" \
  "https://api.render.com/v1/owners" | jq -r '.[0].owner.id')
echo "[deploy] Owner: $OWNER_ID"

echo "[deploy] Checking if service '$SERVICE_NAME' already exists..."
EXISTING_ID=$(curl -s -H "Authorization: Bearer $RENDER_API_KEY" \
  "https://api.render.com/v1/services?name=$SERVICE_NAME" \
  | jq -r ".[] | select(.service.name==\"$SERVICE_NAME\") | .service.id" | head -n1)

if [[ -n "$EXISTING_ID" && "$EXISTING_ID" != "null" ]]; then
  echo "[deploy] Service exists: $EXISTING_ID — triggering new deploy..."
  DEPLOY_ID=$(curl -s -X POST \
    -H "Authorization: Bearer $RENDER_API_KEY" \
    -H "Content-Type: application/json" \
    "https://api.render.com/v1/services/$EXISTING_ID/deploys" \
    -d '{"clearCache":"do_not_clear"}' \
    | jq -r '.id')
  echo "[deploy] Triggered deploy: $DEPLOY_ID"
else
  echo "[deploy] Creating new service '$SERVICE_NAME'..."
  CREATE_BODY=$(jq -n \
    --arg name "$SERVICE_NAME" \
    --arg repo "$REPO_URL" \
    --arg branch "$BRANCH" \
    --arg owner "$OWNER_ID" \
    --arg region "$REGION" \
    '{
      type: "web_service",
      name: $name,
      ownerId: $owner,
      repo: $repo,
      branch: $branch,
      autoDeploy: "yes",
      rootDir: ".",
      serviceDetails: {
        env: "docker",
        region: $region,
        plan: "free",
        dockerfilePath: "./deploy/Dockerfile",
        dockerContext: "."
      }
    }')
  RESPONSE=$(curl -s -X POST \
    -H "Authorization: Bearer $RENDER_API_KEY" \
    -H "Content-Type: application/json" \
    "https://api.render.com/v1/services" \
    -d "$CREATE_BODY")
  EXISTING_ID=$(echo "$RESPONSE" | jq -r '.service.id')
  if [[ -z "$EXISTING_ID" || "$EXISTING_ID" == "null" ]]; then
    echo "[deploy] ERROR — failed to create service. Response:"
    echo "$RESPONSE"
    exit 1
  fi
  echo "[deploy] Created service: $EXISTING_ID"
fi

SERVICE_URL="https://${SERVICE_NAME}.onrender.com"
echo ""
echo "============================================================"
echo "[deploy] Deploy triggered."
echo "[deploy] Service ID:  $EXISTING_ID"
echo "[deploy] Service URL: $SERVICE_URL"
echo "[deploy] Monitor build at: https://dashboard.render.com/web/$EXISTING_ID"
echo "[deploy] First build typically takes 3-5 minutes."
echo "============================================================"
