# Query Performance Benchmark

[Validation](validation.md) · [Benchmark runs](../validation/results/performance-benchmark-runs.csv) · [Summary statistics](../validation/results/performance-benchmark-summary.csv)

## Why I measured performance

After validating the calculations, I wanted to understand how the model behaves when it executes representative analytical queries. I kept the performance measurements separate from the correctness checks: a fast calculation can still be wrong, and a slow calculation is not necessarily incorrect.

## Test conditions

I used DAX Studio Run Benchmark against the local Power BI Desktop model on 26 December 2026. I ran each of the five EVALUATE blocks in [V14](../validation/queries/V14%20-%20Performance%20Validation.dax) separately, with five cold-cache and five warm-cache runs per workload. This gives 50 measured executions. The cold runs clear the cache before each execution; warm runs allow reuse of cached results. All runs are retained, including unusually fast or slow ones.

The run-level CSV is a transcription of the displayed DAX Studio results, not a native tool export. I calculated sample standard deviations and medians from the recorded runs and checked the reported averages and standard deviations against the screenshots. Times are in milliseconds. The exact CPU, RAM, DAX Studio version and competing processes were not recorded.

## Results

| Workload | Scope | Cold mean (ms) | Warm mean (ms) | Warm time reduction | Cold / warm |
|---|---|---:|---:|---:|---:|
| W01 | Overall KPI calculations | 1,023.20 | 403.80 | 60.54% | 2.53× |
| W02 | Product category analysis | 36.60 | 8.00 | 78.14% | 4.58× |
| W03 | Top 20 sellers | 401.40 | 453.60 | -13.00% | 0.88× |
| W04 | State-level analysis | 1,506.80 | 814.40 | 45.95% | 1.85× |
| W05 | Daily time intelligence (May 2018) | 222.20 | 72.00 | 67.60% | 3.09× |

A negative reduction means the warm mean was higher. All 25 warm executions took less than one second; the maximum cold execution was 1,597 ms. These are measurements, not a predefined acceptance threshold.

### Engine timings

| Workload | Cold SE / FE (ms) | Warm SE / FE (ms) | Cold SE queries / cache matches | Warm SE queries / cache matches |
|---|---:|---:|---:|---:|
| W01 | 626.60 / 396.60 | 183.80 / 220.00 | 18 / 2 | 18 / 15 |
| W02 | 26.00 / 10.60 | 0.80 / 7.20 | 3 / 0 | 3 / 3 |
| W03 | 382.60 / 18.80 | 436.60 / 17.00 | 2 / 0 | 2 / 1 |
| W04 | 1292.00 / 214.80 | 621.40 / 193.00 | 26 / 0 | 26 / 19 |
| W05 | 167.00 / 55.20 | 17.20 / 54.80 | 18 / 3 | 17 / 16 |

SE = Storage Engine; FE = Formula Engine. The query and cache-match counts in this table are means per execution. All DirectQuery durations were zero. The detailed CSV retains CPU timings as well.

## What I learned

- **Overall KPIs:** the cold timings were variable (500–1,290 ms); I retained the fifth cold run at 500 ms because there was no evidence that it was invalid. Warm timings were much more consistent (390–420 ms).
- **Product categories:** the mean fell from 36.60 to 8.00 ms. All three SE queries reported cache matches in the warm runs.
- **Top sellers:** warm execution was 13.00% slower on average despite one cache match per run. Over 95% of mean time was reported in the SE in both cache states. This is an observation, not proof of a cache defect or a particular expensive measure. I would repeat the test and isolate the distance and ranking calculations before deciding on an optimization.
- **State-level analysis:** this was the longest workload in both conditions. The warm mean was 814.40 ms, compared with 1,506.80 ms cold. The reduction in reported SE duration explains most of the difference.
- **Daily time intelligence:** for May 2018, the warm mean fell to 72.00 ms; mean SE duration dropped from 167.00 to 17.20 ms, while FE duration stayed close to 55 ms.

## Decision and boundaries

I kept the model unchanged. These measurements give me a baseline to compare against future revisions, not a reason to optimize a measure without knowing where the cost comes from. Five runs per cache condition are useful for a small descriptive benchmark but do not establish statistical significance, a service-level agreement, or a general ranking of individual measures.

The timings cover query execution on one local model and machine. I did not measure visual rendering, Power Query refresh time, network or Power BI Service latency, concurrent-user workloads, or larger datasets. I did not capture a separate query-plan investigation. I would record the hardware, software versions and test conditions, repeat the same workloads, and test actual page interactions before making a deployment or scalability claim.
