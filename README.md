# HalalLens: Kibana

Kibana dashboards for the HalalLens pipeline (Big Data Engineering, Fall 2026).
Spark computes the pipeline aggregations and time windows. Elasticsearch stores the results, and Kibana visualizes them.

## Architecture

```mermaid
flowchart TD
    Seed["Local seed data"] --> ES["Elasticsearch"]
    Spark["Spark Structured Streaming"] -.-> ES
    ES --> Views["Kibana data views"]
    Views -.-> Dashboards["Kibana dashboards"]
```

The three Kibana data views have been created in the local setup. Dashed arrows show the planned Spark integration and dashboards.

## Elasticsearch indices used

| Index | Planned Spark output | Time field | Data view ID |
|---|---|---|---|
| `products` | Classification query | `event_time` | `dv-products` |
| `flagged-ingredients-5m` | 5-minute windowed query | `window_start` | `dv-flagged` |
| `pipeline-metrics` | Streaming progress | `timestamp` | `dv-metrics` |

The main repository README defines the shared data contract. Coordinate field name changes with the team.

## Planned dashboards

| Dashboard | Index | Shows |
|---|---|---|
| Classification overview | `products` | Halal, Haram, Mushbooh, and Unknown distribution and number of processed products |
| Suspicious ingredients | `flagged-ingredients-5m` | Top 10 flagged ingredients per 5-minute window |
| Pipeline monitoring | `pipeline-metrics` | Input and processing rates and batch progress |

## Repository structure

| Path | Purpose |
|---|---|
| `README.md` | Architecture and setup |
| `.gitignore` | Git ignore rules |
| `kibana/halallens.ndjson` | Dashboard export, added after the dashboards are built |
| `seed/mappings/` | Index mappings for local testing |
| `seed/seed-data.ndjson` | Synthetic sample data marked with `source: fake` |
| `scripts/load-seed.sh` | Creates indices and loads sample data |
| `scripts/create-data-views.sh` | Creates the three data views with fixed IDs |
| `scripts/import-dashboards.sh` | Imports the dashboard export |
| `screenshots/` | Dashboard screenshots for the report |

## How to use

Start the Docker services from the main repository. Elasticsearch runs on `http://localhost:9200` and Kibana on `http://localhost:5601`. On Windows, run the scripts from **Git Bash** in the repository root.

1. To load sample data into a fresh local setup, run:

   ```bash
   bash scripts/load-seed.sh
   ```

   If you already loaded the sample data manually, skip this step to avoid duplicates.

2. To create the data views on a fresh Kibana instance, run:

   ```bash
   bash scripts/create-data-views.sh
   ```

3. Once `kibana/halallens.ndjson` is available in the repository, import the dashboards:

   ```bash
   bash scripts/import-dashboards.sh
   ```

4. Open Kibana at `http://localhost:5601`. For the sample data, set an absolute time range that includes 30 November 2026, 09:00–09:20 UTC.

When switching to live data, remove the sample product documents in Kibana Dev Tools:

```http
POST products/_delete_by_query
{
  "query": {
    "term": {
      "source": "fake"
    }
  }
}
```

Use a fresh local setup for the live demo if sample window results or metrics are still present.

## How to export the dashboards

1. In Kibana, open **Stack Management → Saved Objects**.
2. Select the HalalLens dashboards and click **Export**.
3. Keep **Include related objects** checked to include the referenced visualizations and data views.
4. Save the file as `kibana/halallens.ndjson` and commit it.