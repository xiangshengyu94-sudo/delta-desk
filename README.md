# Delta Desk — Autonomous Data Analysis Agent

Explore a change in a spreadsheet, review the scope before running a question, and inspect how the numbers reconcile. Two modes share the same analysis code.

| Mode | How to run | What handles a question |
| --- | --- | --- |
| Offline | Download [index.html](index.html) using **Download raw file** and open it in Edge or Chrome. | A controlled English/Chinese parser and a local search over dimensions. |
| Local AI | On Windows x64, follow the setup below. | Qwen2.5 1.5B proposes an investigation focus and selects relevant evidence and a follow-up from bounded choices. |

The initial dashboard always uses deterministic calculations. In AI mode, submit a question to invoke the model. The same scope parser runs first in both modes. Unknown terms can trigger clarification. Inspect every plan, especially ambiguous names, exclusions and dates. This is a focused analysis assistant with a limited vocabulary.

![Local analysis with reviewed scope and reconciliation checks](preview.png)

## Run with Qwen locally

Use Node.js 22 or newer and Windows x64. Clone this repository or extract its ZIP. In PowerShell, from the project directory, run the following commands.

~~~powershell
.\setup.ps1
.\Start.cmd
~~~

Setup downloads about 1.15 GB once. It checks SHA-256 digests for the pinned [llama.cpp CPU runtime](https://github.com/ggml-org/llama.cpp/releases/tag/b13793) and [Qwen2.5-1.5B-Instruct GGUF](https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF) before use. The model also has an official ModelScope fallback. Model weights and executables are excluded from Git. Keep the console open and press Ctrl+C to stop the session. For an existing compatible runtime, place model.gguf and the llama directory under runtime/ and use node local.cjs.

The launcher binds to 127.0.0.1 on ephemeral ports. The browser sends the local model a question, column and filter labels, up to two prior prompts and selected computed evidence. Raw rows stay in browser memory. No cloud API key is needed. The model cannot execute code, invent numerical output or change your filters. It can select an unhelpful focus or check, so review suggestions. Disable Qwen for the next question using the toggle. If model inference fails the UI labels the fallback.

## Trust checks

- **Review first.** Enter “Why did ad revenue drop last week?” and select **Review plan**. Verify the metric, date windows, inclusive or exclusive filters and starting dimension. Select **Run analysis**. Ask “What if we exclude the US?” and then “Why did ad revenue drop on version 2.2?” to combine filters. A new filter for the same field replaces the previous one.
- **Session history.** Restore up to 12 submitted scopes for this file. Restoring reruns the calculation under the current duplicate policy. Refreshing or loading another file clears history.
- **Pause on missing evidence.** Invalid dates, incomplete periods, invalid numeric values, undefined ratios and inconsistent ad counts can block a report. A repeated full row triggers a choice to keep all occurrences or count identical rows once. The decision applies to this file. Business-key duplicates with differing values require separate review.
- **Flag unusually large daily moves.** With at least seven usable daily observations, flag deviations beyond 5.19 median absolute deviations from the pooled median. If the deviation scale is zero, use a 50% deviation with a small numerical floor. This is a review signal only. Nothing is discarded automatically.
- **Reconcile independently.** A second reverse scan with compensated summation checks both period totals, current group contributions, the selected path and applicable overall ad effects. It shares the same parsed input and metric definitions. Agreement cannot verify source accuracy, business definitions or causal claims.
- **Review evidence.** Open the investigation log and save the text report. Facts, exploratory explanations and recommended next checks are presented separately. The breakdown is observational, without a statistical significance test.


## Try the example

Download [index.html](index.html) using GitHub’s **Download raw file** button, then open it in a recent version of Edge or Chrome. There is no installation step or backend.

The fictional game in the example earned **12.3% less ad revenue** in the week ending May 31, 2026, even though ad requests increased slightly.

On initial load the agent selects **iOS → Maple → US** automatically. To reproduce the same segment in a different order, follow these steps.

1. Compare the four revenue factors. Effective revenue per thousand impressions (eCPM) fell from $6.62 to $5.79.
2. Select **US** in the country table, then **iOS** under **Platform**.
3. Choose **Ad network** and select **Maple**. This segment lost $2,134.08, roughly 47% of the total decline. Check pricing and the mix of impressions for this network first.

The example uses 2,688 generated rows. All network names are fictional. The data generator is in [scripts/sample.py](scripts/sample.py). Run it with Python 3 to refresh the embedded example.

## Ask a question

Open the app and try these questions on the sample, starting with no filters.

- **Why did ad revenue drop last week?** The agent compares the seven days ending on the selected end date with the previous seven days.
- **Explain the change by country.** Start with a particular dimension and let the agent choose subsequent splits.
- **Which day changed most?** Identify the largest absolute daily contribution. The segment search still covers the whole period.
- **Why did ad revenue drop on iOS in the US?** Apply matching sample labels. Use the visible filter chips to check the scope or remove filters before another question.

Select **Investigation log** to review the candidates and reconciliation checks. **Inspect segment** applies the chosen path to the dashboard. **Save report** downloads the findings and evidence as text.

## Investigation method and limits

1. The agent pauses attribution when dates or values are missing or the selected ratio is undefined. Missing days within a candidate group prompt a coverage check.
2. At each step it compares group contributions in the direction of the net movement. It subtracts a baseline allowance equal to the absolute parent movement times the group’s share of absolute previous numerator totals, weighted by 0.75 at the first split and 1 thereafter. This gives more weight to shifts concentrated in smaller groups.
3. It searches up to three levels, stopping when a further split scores below 8% of the parent movement. It scans at most 32 initial dimensions by default and skips dimensions with over 250 groups. This greedy search can miss other paths. Contributions along a path overlap.
4. For ad revenue, it repeats the four-factor breakdown inside the chosen segment. When eCPM dominates and all groups have impressions in both periods, it applies previous group prices to current impressions to separate mix from within-group price changes. The result depends on the grouping and order.
5. For a flat total, it looks for offsetting movements. Daily contributions to ratios use period denominators. Percentage contributions can exceed 100% when other groups offset a decline.

Use the metric, formula, date and filter controls for precise scope. The parser recognizes common change questions, selected field names, some category labels and relative day counts. Unsupported wording may be ignored. Always check the scope before using a result. The agent does not establish causality or forecast future values.

Run the offline regression checks with **node scripts/test.cjs** and **node scripts/trust.cjs** from the project directory.

## Analyze a spreadsheet

Drop in an XLSX, CSV or TSV file up to 30 MB. Choose a worksheet, date column and additive metric. Use a single header row, daily observations and no subtotals. ISO dates such as 2026-05-31 work best.

| date | country | clicks | impressions |
| --- | --- | ---: | ---: |
| 2026-05-30 | US | 90 | 4500 |
| 2026-05-31 | US | 108 | 6000 |

Choose **Formula** and divide clicks by impressions to compare click-through rates. The dashboard divides period totals, so a small segment does not get the same weight as a large one. Use the date control to compare equal, non-overlapping windows.

Copy a summary in English or Chinese, export the current breakdown as CSV, or print the dashboard to PDF. Imported rows stay in browser memory. Refreshing the page restores the example.

## How to read the numbers

- For sums, each group contributes its current total minus its previous total.
- For ratios, compute each group's numerator divided by the overall denominator in each period, then subtract the previous result from the current one.
- Each dimension describes the same change. Adding country and platform contributions together double counts it.
- The ad breakdown requires positive totals for ad_requests, matched_requests, impressions and ad_revenue_usd. It replaces requests, fill rate, show rate and eCPM in that order. The assigned amounts depend on the order and do not prove causation.
- Missing days are flagged. Check coverage before interpreting a change. For Excel, use unencrypted workbooks with cached formula results and the 1900 date system.
