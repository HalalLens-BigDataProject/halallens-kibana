#!/usr/bin/env bash

# HalalLens V5 - Kibana Dashboard Import
# Imports 3 dashboards and 4 data views.
# Requirements: Bash, curl, Python 3.

set -euo pipefail

KIBANA_URL="${KIBANA_URL:-http://localhost:5602}"
KIBANA_URL="${KIBANA_URL%/}"

cd "$(dirname "$0")/.."

EXPORT_FILE="kibana/halallens-dashboards-v5.ndjson"

if [[ ! -f "$EXPORT_FILE" ]]; then
    echo "Error: Dashboard export file not found."
    exit 1
fi

if command -v python3 >/dev/null 2>&1; then
    PYTHON=python3
elif command -v python >/dev/null 2>&1; then
    PYTHON=python
else
    echo "Error: Python 3 is required."
    exit 1
fi

echo "Importing HalalLens V5 dashboards..."
echo "Kibana URL: $KIBANA_URL"

RESPONSE=$(curl --fail-with-body --silent --show-error \
    -X POST "$KIBANA_URL/api/saved_objects/_import" \
    -H "kbn-xsrf: true" \
    --form "file=@${EXPORT_FILE}") || {
        echo "Error: Import request failed."
        echo "$RESPONSE"
        exit 1
    }

printf '%s' "$RESPONSE" | "$PYTHON" -c '
import json
import sys

result = json.load(sys.stdin)

if not result.get("success"):
    print("Import failed or partially completed.")
    print(json.dumps(result.get("errors", []), indent=2))
    sys.exit(1)

print("Import completed successfully.")
print("Imported objects:", result.get("successCount", 0))
'

echo "Open dashboards at:"
echo "$KIBANA_URL/app/dashboards"