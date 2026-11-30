#!/usr/bin/env bash
# Imports the exported dashboards (data views, visualizations, dashboards) into Kibana.
set -e
KIBANA="${KIBANA_URL:-http://localhost:5601}"
cd "$(dirname "$0")/.."

if [ ! -f kibana/halallens.ndjson ]; then
  echo "kibana/halallens.ndjson not found. Export it from Kibana first (see README)."
  exit 1
fi

curl -s -X POST "$KIBANA/api/saved_objects/_import?overwrite=true" \
  -H "kbn-xsrf: true" --form file=@kibana/halallens.ndjson
echo
echo "Done. Open $KIBANA/app/dashboards"
