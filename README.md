# HalalLens: Kibana

Kibana dashboard for the HalalLens pipeline (Big Data Engineering, Fall 2026).
Spark computes the pipeline aggregations and time windows. Elasticsearch stores the results, and Kibana visualizes them.

## Architecture

```mermaid
flowchart TD
    Seed["Local seed data"] --> ES["Elasticsearch"]
    Spark["Spark Structured Streaming"] -.-> ES
    ES --> Views["Kibana data views"]
    Views --> Dashboards["HalalLens Overview dashboard"]
```

The three Kibana data views and the dashboard have been built and tested on the sample data. The dashed arrow shows the planned Spark integration.

## Elasticsearch indices used

| Index | Planned Spark output | Time field | Data view ID |
|---|---|---|---|
| `products` | Classification query | `event_time` | `dv-products` |
| `flagged-ingredients-5m` | 5-minute windowed query | `window_start` | `dv-flagged` |
| `pipeline-metrics` | Streaming progress | `timestamp` | `dv-metrics` |

The main repository README defines the shared data contract. Coordinate field name changes with the team.

## Dashboard

One dashboard, **HalalLens Overview**, built on the sample data. It has six panels:

| Panel | Index | Shows |
|---|---|---|
| Total Processed Products | `products` | Number of processed products |
| Classification Distribution | `products` | Halal, Haram, Mushbooh and Unknown counts |
| Top 10 Flagged Ingredients | `flagged-ingredients-5m` | Most flagged ingredients in the selected time range |
| Pipeline Performance Over Time | `pipeline-metrics` | Input and processed rows per second |
| Average Processed Rows per Second by Batch | `pipeline-metrics` | Processing speed per batch |
| Total Input Rows per Batch | `pipeline-metrics` | Input volume per batch |

## Repository structure

| Path | Purpose |
|---|---|
| `README.md` | Architecture and setup |
| `.gitignore` | Git ignore rules |
| `kibana/halallens.ndjson` | Dashboard export (HalalLens Overview, 6 panels, 3 data views) |
| `seed/mappings/` | Index mappings for local testing |
| `seed/seed-data.ndjson` | Synthetic sample data (the product documents are marked with `source: fake`) |
| `scripts/load-seed.sh` | Creates indices and loads sample data |
| `scripts/create-data-views.sh` | Creates the three data views with fixed IDs |
| `scripts/import-dashboards.sh` | Imports the dashboard export |
| `screenshots/` | Dashboard screenshots for the report |

## How to use

Start the Docker services from the main repository. Elasticsearch runs on `http://localhost:9200` and Kibana on `http://localhost:5601`.

### 1. Sample data (optional)

The indices `products`, `flagged-ingredients-5m` and `pipeline-metrics` must exist and contain data for the dashboard to show anything. To load the sample data into a fresh local setup, run from the repository root (on Windows use **Git Bash**):

```bash
bash scripts/load-seed.sh
```

If you already loaded the sample data manually, skip this step to avoid duplicates.

### 2. Import the dashboard (recommended: Kibana UI)

This method was tested on an empty Kibana space. The file contains definitions only, no data.

1. Open Kibana at `http://localhost:5601`.
2. Go to Stack Management, then Saved Objects, then Import.
3. Select `kibana/halallens.ndjson` and click Import. 10 objects should be imported (1 dashboard, 6 visualizations, 3 data views).
4. Open Dashboards, then **HalalLens Overview**.
5. Set the time range. The sample data is dated 2026-11-30 between 09:00 and 09:20 UTC, so choose an absolute range that includes it (for example 2026-11-30 08:30 to 12:30 in browser time). With live pipeline data, use a recent range such as Last 15 minutes.

Importing the dashboard also creates the three data views, so `scripts/create-data-views.sh` is not needed for this method.

### Scripts (not tested yet)

The scripts `load-seed.sh`, `create-data-views.sh` and `import-dashboards.sh` are an alternative to the manual steps. They have not been tested yet. Use the Kibana UI steps above if a script fails.

## Switching to live data

Before the live demo, remove the sample documents. Run in Kibana Dev Tools:

```http
POST products/_delete_by_query
{ "query": { "term": { "source": "fake" } } }

POST flagged-ingredients-5m/_delete_by_query
{ "query": { "match_all": {} } }

POST pipeline-metrics/_delete_by_query
{ "query": { "match_all": {} } }
```

The last two commands delete every document in those indices, because their sample documents have no `source` field. Run them only before the real pipeline writes to them.

## How to export the dashboard

1. In Kibana, open **Stack Management → Saved Objects**.
2. Select the **HalalLens Overview** dashboard and click **Export**.
3. Keep **Include related objects** checked to include the visualizations and data views.
4. Save the file as `kibana/halallens.ndjson` and commit it.
