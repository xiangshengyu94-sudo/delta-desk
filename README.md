# Delta Desk

Explore why a metric changed between two periods. Open one HTML file, select a segment, and see how much it contributed to the overall change.

![Delta Desk showing the simulated weekly revenue decline and its four components](preview.png)

## Try the example

Download [index.html](index.html) using GitHub’s **Download raw file** button, then open it in a recent version of Edge or Chrome. There is no installation step or backend.

The fictional game in the example earned **12.3% less ad revenue** in the week ending May 31, 2026, even though ad requests increased slightly.

1. Compare the four revenue factors. Effective revenue per thousand impressions (eCPM) fell from $6.62 to $5.79.
2. Select **US** in the country table, then **iOS** under **Platform**.
3. Choose **Ad network** and select **Maple**. This segment lost $2,134.08, roughly 47% of the total decline. Check pricing and the mix of impressions for this network first.

The example uses 2,688 generated rows. All network names are fictional. The data generator is in [scripts/sample.py](scripts/sample.py). Run it with Python 3 to refresh the embedded example.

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
