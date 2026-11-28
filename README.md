# list-net-growth

Lua command line tool and library. Give it a CSV with new subscribers, unsubscribes and bounces per month and it prints, month by month, the opening list size, new subscribers, lost subscribers (unsubscribes plus bounced), net change, closing size, growth rate (net change / opening size) and churn rate (lost / opening size), then the totals over the period. Months are sorted, and rows for the same month are added together.

Part of the [OneGTMLab](https://www.onegtmlab.dev) free GTM tools. Background on the idea: [lead magnet](https://www.onegtmlab.dev/glossary/lead-magnet).

## Install

```
luarocks install list-net-growth
```

## Use

CSV columns: month, new_subscribers, unsubscribes, bounced. Use --start N for the list size at the start of the first month (default 0). Growth and churn show n/a when the opening size is 0. The tool stops with an error if a closing size would go negative. The totals line uses the opening size of the first month as its base.

```
$ lua bin/list-net-growth --start 5000 sample.csv
month       opening     new    lost      net   closing   growth    churn
2026-01        5000     400      80      320      5320     6.4%     1.6%
2026-02        5320     350      70      280      5600     5.3%     1.3%
2026-03        5600     500     120      380      5980     6.8%     2.1%
2026-04        5980     300      80      220      6200     3.7%     1.3%
2026-05        6200     250     150      100      6300     1.6%     2.4%
2026-06        6300     200     200        0      6300     0.0%     3.2%
TOTAL          5000    2000     700     1300      6300    26.0%    14.0%
```

## Test

```
lua tests/run.lua
```

Offline, no network calls, no dependencies beyond the language runtime. MIT licensed.
