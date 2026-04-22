#!/usr/bin/env bash
set -euo pipefail

RENDER_API_KEY="rnd_dpmybFPmJfiyWvU99GpBlXadVIzU"
SERVICE_NAME="thalassa-demo"

for tool in curl jq; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "[teardown] ERROR — required tool '$tool' not found on PATH."
    exit 1
  fi
done

echo "[teardown] Looking up service '$SERVICE_NAME'..."
SERVICE_ID=$(curl -s -H "Authorization: Bearer $RENDER_API_KEY" \
  "https://api.render.com/v1/services?name=$SERVICE_NAME" \
  | jq -r ".[] | select(.service.name==\"$SERVICE_NAME\") | .service.id" | head -n1)

if [[ -z "$SERVICE_ID" || "$SERVICE_ID" == "null" ]]; then
  echo "[teardown] No service named '$SERVICE_NAME' found. Nothing to do."
  exit 0
fi

echo "[teardown] Deleting service $SERVICE_ID ..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" -X DELETE \
  -H "Authorization: Bearer $RENDER_API_KEY" \
  "https://api.render.com/v1/services/$SERVICE_ID")

if [[ "$HTTP_CODE" == "204" || "$HTTP_CODE" == "200" ]]; then
  echo "[teardown] Service '$SERVICE_NAME' deleted."
else
  echo "[teardown] Unexpected HTTP $HTTP_CODE — check dashboard."
  exit 1
fi
