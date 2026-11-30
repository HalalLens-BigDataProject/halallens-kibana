#!/usr/bin/env bash
# Creates the 3 Kibana data views with fixed IDs (needed so exported dashboards work on every machine).
set -e
KIBANA="${KIBANA_URL:-http://localhost:5601}"

create() {
  curl -s -X POST "$KIBANA/api/data_views/data_view" \
    -H "kbn-xsrf: true" -H "Content-Type: application/json" \
    -d "{\"override\":true,\"data_view\":{\"id\":\"$1\",\"title\":\"$2\",\"name\":\"$2\",\"timeFieldName\":\"$3\"}}" \
    | head -c 100
  echo
}

create dv-products products event_time
create dv-flagged flagged-ingredients-5m window_start
create dv-metrics pipeline-metrics timestamp
echo "Done. Open $KIBANA/app/management/kibana/dataViews"
