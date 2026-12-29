"""Build the fictional example embedded in the standalone dashboard."""
import base64
import datetime
import gzip
import json
import random
import re
from pathlib import Path

rng = random.Random(480)
rows = ["date week_start country country_tier platform app_version ad_format ad_source ad_requests matched_requests impressions clicks ad_revenue_usd".split()]
start = datetime.date(2026, 5, 4)
for i in range(28):
    day = start + datetime.timedelta(days=i)
    for country, weight, price in [('US', 3, 12), ('GB', 2, 8), ('DE', 2, 7), ('JP', 2, 9), ('BR', 3, 3), ('IN', 4, 2)]:
        for os in ['iOS', 'Android']:
            for version in ['2.1', '2.2']:
                for ad in ['Rewarded', 'Interstitial']:
                    for network in ['Cedar', 'Maple']:
                        scale = 1.14 if day.weekday() >= 5 else 1
                        requests = round(4200 * weight * scale * rng.uniform(.90, 1.10))
                        matched = round(requests * rng.uniform(.84, .88))
                        shown = round(matched * rng.uniform(.80, .85))
                        clicks = round(shown * rng.uniform(.01, .03))
                        ecpm = price * (1.45 if ad == 'Rewarded' else .65) * rng.uniform(.94, 1.06)
                        if i >= 21 and os == 'iOS' and network == 'Maple':
                            ecpm *= .34 if country == 'US' else .60
                        rows.append([day.isoformat(), (day-datetime.timedelta(days=day.weekday())).isoformat(),
                                     country, 'Tier 1' if price > 4 else 'Tier 2', os, version, ad, network,
                                     requests, matched, shown, clicks, round(shown * ecpm / 1000, 2)])
payload = base64.b64encode(gzip.compress(json.dumps(rows).encode(), mtime=0)).decode()
page = Path(__file__).resolve().parents[1] / 'index.html'
html, count = re.subn(r"atob\('[^']*'\)", "atob('" + payload + "')", page.read_text(encoding='utf8'))
assert count == 1
page.write_text(html, encoding='utf8')
