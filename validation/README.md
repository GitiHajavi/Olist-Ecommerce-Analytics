# Validation

[Project overview](../README.md) · [Validation methods and findings](../docs/validation.md) · [Performance benchmark](../docs/performance-benchmark.md)

I kept the validation queries and their recorded results alongside the model so that a reviewer can check the calculations rather than rely on the dashboard alone. Start with the current queries, not the archived versions.

| Directory | What it contains |
|---|---|
| [queries/](queries/) | 21 current DAX validation suites, including the five V14 workloads and the revised V16 exception checks |
| [results/](results/) | Recorded regression summaries, 36 exception checks and 50 benchmark executions |
| [archive/](archive/) | Earlier query versions and historical reference values; not the current acceptance baseline |
| [revalidation/](revalidation/) | Instructions and an execution-log template for future runs |

The recorded regression comprises 299 passed checks, 17 informational or diagnostic results and no failures across 316 result rows. These are not independent test cases. V14 performance timings are separate observations, not additional pass/fail checks. See the [results notes](results/README.md) for the origin and limitations of the evidence.

The [query inventory](query-inventory.csv) includes the SHA-256 hashes of the exported current query files. Open the public PBIT and load the data before running DAX queries. For instructions, see the [setup guide](../docs/setup-guide.md) and [revalidation procedure](revalidation/README.md).
