# HalalLens Kibana dashboards

HalalLens V5 uses four dashboards to explore product classifications, compare ingredient lookup strategies and track flagged ingredients in five-minute windows. The [Kibana export](kibana/halallens-dashboards-v5.ndjson) contains **4 dashboards and 5 data views**. The 39 Lens panels are embedded in the dashboards, so a clean import reports **9 saved objects**.

## Run locally

The team tested Elasticsearch and Kibana 9.6.0 with Docker. The local endpoints are [Elasticsearch](http://localhost:9201) and [Kibana](http://localhost:5602). The export contains dashboard definitions only. The V5 pipeline must populate the following Elasticsearch indices for the panels to display results.

| Elasticsearch index | Time field | What each record represents |
|---|---|---|
| `products-v5` | `event_time` | A classified product |
| `pipeline_metrics` | `timestamp` | Pipeline metrics for a run |
| `bloom-evaluation` | `evaluated_at` | A lookup strategy evaluation |
| `flagged-ingredients-5m` | `window_start` | An ingredient and classification aggregated by Spark Structured Streaming over five minutes |
| `batch-insights` | None | Spark batch analytics |

### Import through Kibana

1. Open the target space. Use an empty space for the first test.
2. Go to **Stack Management → Saved Objects → Import**.
3. Select `kibana/halallens-dashboards-v5.ndjson` and click **Import**. The five data views are included.
4. Open **Analytics → Dashboards** in the same space and check the four dashboards below.

### Import with Bash

Use this method as an alternative to the UI. Run from the repository root with Bash, curl 7.76+ and Python 3. On Windows, use Git Bash. Create the target space first and replace `your-space-id` with the exact identifier shown after `/s/` in its URL.

```bash
KIBANA_URL="http://localhost:5602/s/your-space-id" bash scripts/import-dashboards.sh
```

The [import script](scripts/import-dashboards.sh) defaults to the default space at `http://localhost:5602` when `KIBANA_URL` is unset. It does not request automatic overwrite. The tested setup uses local HTTP without credentials. Secured deployments require authentication and appropriate permissions.

## Dashboard guide

### HalalLens Overview

![Overview of product classifications and ingredient counts](screenshots/overview.png)

| Panels | Interpretation |
|---|---|
| Total Products and Classification Distribution | Product record count and share by `halal_status` |
| HALAL, HARAM, MUSHBOOH and NEEDS_VERIFICATION | Four product counts filtered by status |
| Product Classification by Country | Product records by country tag and status. A product can carry several tags. |
| Top 10 Suspicious Ingredients by Product Count | Products containing each of the most common `ingredients_suspect` values |
| Unknown Ingredient Count per Product | Distribution of products across ranges of `unknown_ingredient_count` |
| Top 10 Ingredients Requiring Verification | Product counts by `ingredients_needs_verification` |

The reference run contains **100,000 products**. The four status counts reconcile to this total.

| HALAL | HARAM | MUSHBOOH | NEEDS_VERIFICATION |
|---:|---:|---:|---:|
| 7,003 | 4,222 | 63,426 | 25,349 |

### HalalLens Pipeline & Bloom Performance

![Pipeline validation, Bloom filter metrics and lookup benchmarks](screenshots/pipeline-bloom-performance.png)

| Panel | Reference result or measure |
|---|---|
| Bloom Filter Coverage | 93.16% ingredient coverage |
| Pipeline Processing & Validation | 100,000 classified products and 0 classification mismatches |
| Bloom False Positive Evaluation | 384 false positives and a reported rate of 0.073% |
| Bloom Lookup Statistics | 2,346,793 exact Elasticsearch lookups and 527,933 avoided lookups |
| Elasticsearch Lookup Reduction | 18.36% reported reduction in lookups |
| Average Execution Time by Strategy | Mean `total_time_ms` for each strategy |
| Average Throughput by Strategy | Mean `throughput_per_second` for each strategy |

The first four panels select `metric_type: "dataset_snapshot" and run_id: "v5-dataset-100k" and is_test_data: false`. Lookup reduction filters by run ID alone. The two benchmark charts select `evaluation_type: "real_workload_benchmark"`.

| Strategy | Mean execution time (ms) | Mean throughput (per second) |
|---|---:|---:|
| Elasticsearch only | 12,612.52 | 221.83 |
| Bloom filter | 10,204.45 | 271.22 |
| Hash set | 10,145.94 | 269.77 |

Each mean covers five repetitions. Hash set recorded the lowest mean time and Bloom filter the highest mean throughput. The small difference between them does not establish a consistent winner. Classification mismatches measure agreement in the validation check, not independent ground-truth accuracy.

### HalalLens Streaming Analytics

![Flagged ingredient rankings and five-minute trends](screenshots/streaming-analytics.png)

| Panels | Interpretation |
|---|---|
| Total Flagged Ingredient Occurrences | Sum of `count` across the selected windows |
| Unique Flagged Ingredients | Estimated distinct count of `ingredient` values |
| Flagged Ingredient Distribution | Share of occurrences by `kind` |
| Four Top 10 rankings | Ingredients or terms ranked by summed occurrences within `suspect`, `haram`, `unknown` and `needs_verification` |
| Flagged Ingredient Occurrences per 5-Minute Window | Stacked occurrence counts by classification |
| Top 5 Suspicious Ingredients Over Time | Five-minute trends for the leading suspect ingredients |

The reference data contains **1,095,775 flagged occurrences** and approximately **50,069 distinct ingredient values**. Each record already aggregates occurrences. Counting records instead of summing `count` would measure a different quantity. Unrecognized terms can include fragments of label text. This index covers flagged terms only, so it cannot determine the share of halal products.

### HalalLens - Overall Batch Analytics

![Spark Batch Analytics](screenshots/spark-batch.png)

This dashboard presents dataset-wide analytics computed using Apache Spark and Scala.

- Elasticsearch index: `batch-insights`
- Data view: Batch Insights
- Time field: None
- Reference snapshot: 110 aggregated records from 100,000 products.

| Visualization | Purpose |
|---|---|
| Ingredient Origins by Classification | Analyze ingredient origins through knowledge base joins |
| Top 10 Brands | Rank brands by products not classified as Halal |
| Product Classification by Country | Compare classification percentages |
| Haram Ingredient Origins by Country | Compare animal and alcoholic origins |
| Top 5 Haram Ingredients | Identify frequent Haram ingredients |
| Top 5 Mushbooh Ingredients | Identify ingredients requiring source verification |

Country rankings use total product counts. The Haram origin comparison excludes `en:world`.

Products may appear under multiple countries or ingredient origins.

#### Import Spark batch results

Use the [Spark Batch repository](https://github.com/HalalLens-BigDataProject/halallens-spark-batch).

Place result files from one run inside `batch-results/data/batch-insights/`.

Run from the Spark Batch repository with Python and requests installed.

    python batch-results/import-batch-results.py --dry-run
    python batch-results/import-batch-results.py --es-url http://localhost:9201

Skip data import if the intended snapshot is already loaded.

Batch analytics summarize the complete dataset at processing time.
Streaming analytics track flagged ingredients in five-minute windows.

### Live demonstration

On **Pipeline & Bloom Performance**, the live panels use the selected run and the dashboard time range. Edit the saved KQL to replace the sample run ID with the run ID shown in the website's live section. Keep the `not metric_type: "micro_batch"` branch of the query so the historical panels still receive their records. Set the dashboard start time before the first batch if you need full-run totals. The historical panels retain the original time range.

**Streaming Analytics** opens at Last 1 hour and refreshes every 5 seconds. Choose a different range for replayed event timestamps. A window appears after Spark closes it.

## Verify the display

The original three-dashboard export was tested through the UI and import script. Verify the expanded export in an empty space. The figures above describe the V5 reference dataset and may change with new runs.

- Overview and the historical Pipeline & Bloom panels use the reference range of **1 December 2026 00:00 through 13 December 2026 00:00** in Palestine time (UTC+2). The live Pipeline & Bloom panels open at Last 24 hours.
- If dashboards are missing, compare the active space ID with the URL used by the script. A space display name can differ from its ID.
- If panels are empty, check index names, timestamps, dashboard filters and the saved run ID. For another live run, update the dashboard KQL as described above.
- If the import reports conflicts, inspect Saved Objects in the target space before retrying. A fresh test space avoids overwriting existing work.

## Update the export

Save the dashboards, select all four in **Stack Management → Saved Objects**, then export with related objects included. Replace the tracked NDJSON file, test in a fresh space and refresh the four screenshots.

## Elastic documentation

[Saved objects](https://www.elastic.co/docs/explore-analyze/find-and-organize/saved-objects) · [Import API](https://www.elastic.co/docs/api/doc/kibana/operation/operation-importsavedobjects) · [Spaces](https://www.elastic.co/docs/deploy-manage/manage-spaces)
