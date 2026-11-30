#!/usr/bin/env bash
# Creates the 3 indices (if missing) and loads the fake sample data.
# Run from Git Bash (Windows) or any terminal (Mac/Linux):  bash scripts/load-seed.sh
set -e
ES="${ES_URL:-http://localhost:9200}"
cd "$(dirname "$0")/.."

for idx in products flagged-ingredients-5m pipeline-metrics; do
  code=$(curl -s -o /dev/null -w "%{http_code}" "$ES/$idx")
  if [ "$code" = "404" ]; then
    echo "Creating index: $idx"
    curl -s -X PUT "$ES/$idx" -H "Content-Type: application/json" --data-binary @"seed/mappings/$idx.json"
    echo
  else
    echo "Index already exists, skipping: $idx"
  fi
done

echo "Loading seed data..."
curl -s -X POST "$ES/_bulk?refresh=true" -H "Content-Type: application/x-ndjson" --data-binary @seed/seed-data.ndjson | head -c 120
echo
echo "Done. Check: $ES/_cat/indices?v"
