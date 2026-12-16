# Five fixed snow levels: first results (working note, 16 December 2026)

Working note, not a final result. The method (model choice, cross-validation, snow) is not settled.
Issue #31. Model: loc100_linear. Snow is held fixed over the Holocene at each level (no ramp), so a change
in snow never enters the vegetation forcing as a snow term.

## Levels and how they were computed

| Level | Snow weight in each cell and month (July and August always snow-free) |
|---|---|
| none | 0 (snow-free run) |
| halfway to none | half of today's MOD10CM weight |
| today | today's MOD10CM weight (the merged mix) |
| halfway to fully snowy | halfway between today's weight and 1 |
| fully snowy | 1 (`snow_weights = 'all_snowy'`) |

The two halfway levels were not run. Because the weight is fixed and the forcing is linear in it, each is the
average of its two neighbouring runs, exactly, for means (not for SDs or quantiles). The verification of
`all_snowy` (report `verification/2026-12-16_all-snowy_report.md`, PASS) checked the identity this relies on:
today's mix equals (1 − w) × snow-free + w × fully snowy in every forcing row, within 1e-9.

Runs (all seed 1549466984, 100 draws): snow-free `paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full`;
today `c0c8f13/.rundirs/snow-mixing`; fully snowy `0072f5b/.rundirs/all-snowy`. Read from script 9 and 10
outputs (`output/forcing/`). Signs: positive forcing is warming, relative to the later step.

## Totals by period and kernel (global equivalent, W/m²)

| Kernel | Period | none | halfway to none | today | halfway to snowy | fully snowy |
|---|---|---|---|---|---|---|
| HadGEM3 | 0.05–0.5 ka | −0.0027 | −0.0035 | −0.0043 | −0.0094 | −0.0144 |
| HadGEM3 | 0.5–2 ka | −0.0026 | −0.0046 | −0.0066 | −0.0083 | −0.0100 |
| HadGEM3 | 2–4 ka | 0.0058 | 0.0034 | 0.0009 | 0.0017 | 0.0025 |
| HadGEM3 | 4–6 ka | 0.0090 | 0.0076 | 0.0063 | 0.0093 | 0.0124 |
| HadGEM3 | 6–8 ka | 0.0902 | 0.0754 | 0.0606 | 0.0575 | 0.0544 |
| HadGEM3 | 8–10 ka | 0.2596 | 0.2251 | 0.1905 | 0.1684 | 0.1462 |
| HadGEM3 | 10–11.5 ka | 0.1366 | 0.1263 | 0.1160 | 0.1056 | 0.0951 |
| CAM5 | 0.05–0.5 ka | −0.0025 | −0.0036 | −0.0046 | −0.0094 | −0.0143 |
| CAM5 | 0.5–2 ka | −0.0024 | −0.0050 | −0.0076 | −0.0095 | −0.0113 |
| CAM5 | 2–4 ka | 0.0055 | 0.0020 | −0.0016 | −0.0017 | −0.0018 |
| CAM5 | 4–6 ka | 0.0141 | 0.0115 | 0.0089 | 0.0116 | 0.0143 |
| CAM5 | 6–8 ka | 0.1127 | 0.0932 | 0.0736 | 0.0686 | 0.0635 |
| CAM5 | 8–10 ka | 0.3053 | 0.2601 | 0.2150 | 0.1900 | 0.1651 |
| CAM5 | 10–11.5 ka | 0.1522 | 0.1387 | 0.1252 | 0.1147 | 0.1041 |
| CACK | 0.05–0.5 ka | −0.0022 | −0.0030 | −0.0038 | −0.0082 | −0.0126 |
| CACK | 0.5–2 ka | −0.0025 | −0.0046 | −0.0067 | −0.0083 | −0.0099 |
| CACK | 2–4 ka | 0.0050 | 0.0023 | −0.0004 | −0.0004 | −0.0004 |
| CACK | 4–6 ka | 0.0105 | 0.0087 | 0.0069 | 0.0096 | 0.0122 |
| CACK | 6–8 ka | 0.0912 | 0.0758 | 0.0605 | 0.0568 | 0.0532 |
| CACK | 8–10 ka | 0.2463 | 0.2097 | 0.1730 | 0.1529 | 0.1327 |
| CACK | 10–11.5 ka | 0.1234 | 0.1124 | 0.1015 | 0.0921 | 0.0827 |

## Vegetation and ice parts (HadGEM3, global equivalent, W/m²)

Script 9 gives the split for HadGEM3 only.

| Part | Period | none | halfway to none | today | halfway to snowy | fully snowy |
|---|---|---|---|---|---|---|
| vegetation | 0.05–0.5 ka | −0.0027 | −0.0035 | −0.0043 | −0.0094 | −0.0144 |
| vegetation | 0.5–2 ka | −0.0031 | −0.0050 | −0.0068 | −0.0085 | −0.0102 |
| vegetation | 2–4 ka | 0.0047 | 0.0026 | 0.0005 | 0.0013 | 0.0022 |
| vegetation | 4–6 ka | 0.0010 | 0.0018 | 0.0026 | 0.0060 | 0.0095 |
| vegetation | 6–8 ka | 0.0003 | 0.0032 | 0.0061 | 0.0082 | 0.0104 |
| vegetation | 8–10 ka | 0.0009 | 0.0030 | 0.0051 | −0.0008 | −0.0068 |
| vegetation | 10–11.5 ka | −0.0021 | 0.0032 | 0.0085 | 0.0066 | 0.0047 |
| ice | 0.05–0.5 ka | 0.0000 | 0.0000 | 0.0000 | 0.0000 | 0.0000 |
| ice | 0.5–2 ka | 0.0005 | 0.0004 | 0.0002 | 0.0002 | 0.0002 |
| ice | 2–4 ka | 0.0011 | 0.0007 | 0.0004 | 0.0004 | 0.0003 |
| ice | 4–6 ka | 0.0080 | 0.0058 | 0.0037 | 0.0033 | 0.0029 |
| ice | 6–8 ka | 0.0899 | 0.0722 | 0.0546 | 0.0493 | 0.0441 |
| ice | 8–10 ka | 0.2587 | 0.2221 | 0.1854 | 0.1692 | 0.1530 |
| ice | 10–11.5 ka | 0.1387 | 0.1231 | 0.1076 | 0.0990 | 0.0904 |

## What the tables show

- **Ice retreat, 6–11.5 ka:** the total falls steadily as snow increases, by about 45% from none to fully
  snowy (HadGEM3 8–10 ka: 0.260 → 0.146). Almost all of this is the ice part: the land exposed by retreating
  ice is brighter when snowy, so it contrasts less with the ice.
- **Last 2 ka:** more snow makes the vegetation forcing more negative (cooling), about five times from none to
  fully snowy in 0.05–0.5 ka. All of it is vegetation; there is no ice change.
- **2–6 ka (including the hemlock decline):** no steady direction. Today's level is the smallest; both ends are
  larger. In CAM5 and CACK the 2–4 ka sign differs between none and the other levels.
- **The vegetation part changes sign with the snow level** at 8–10 ka (+0.0051 today, −0.0068 fully snowy) and
  10–11.5 ka (none −0.0021, today +0.0085). These parts are small against the ice part, but they are what the
  paper is about.

## Monthly picture and support

HadGEM3 contributions of each month to the annual global equivalent (W/m²). July and August are the same at
every level (always snow-free).

| Month | 4–6 ka none | today | fully snowy | 8–10 ka none | today | fully snowy |
|---|---|---|---|---|---|---|
| Jan | 0.0001 | 0.0004 | 0.0007 | 0.0053 | 0.0029 | 0.0022 |
| Feb | 0.0005 | 0.0007 | 0.0009 | 0.0121 | 0.0052 | 0.0037 |
| Mar | 0.0010 | 0.0005 | 0.0009 | 0.0206 | 0.0078 | 0.0055 |
| Apr | 0.0014 | 0.0006 | 0.0012 | 0.0342 | 0.0122 | 0.0083 |
| May | 0.0015 | 0.0004 | 0.0014 | 0.0364 | 0.0212 | 0.0139 |
| Jun | 0.0011 | 0.0004 | 0.0019 | 0.0404 | 0.0359 | 0.0217 |
| Jul | 0.0014 | 0.0014 | 0.0014 | 0.0383 | 0.0383 | 0.0383 |
| Aug | 0.0011 | 0.0011 | 0.0011 | 0.0349 | 0.0349 | 0.0349 |
| Sep | 0.0006 | 0.0004 | 0.0009 | 0.0202 | 0.0195 | 0.0119 |
| Oct | 0.0003 | 0.0002 | 0.0005 | 0.0091 | 0.0074 | 0.0031 |
| Nov | 0.0000 | 0.0000 | 0.0007 | 0.0049 | 0.0032 | 0.0015 |
| Dec | 0.0001 | 0.0001 | 0.0008 | 0.0031 | 0.0021 | 0.0014 |

Support for the snowier levels: the percentage of land cells with a snowy calibration albedo (MODIS, full_75)
in each month and latitude band. Where it is low, the snowy model is extrapolated there.

| Month | <35°N | 35–45°N | 45–55°N | 55–65°N | >65°N |
|---|---|---|---|---|---|
| Jan | 14 | 93 | 100 | 100 | – |
| Feb | 9 | 89 | 100 | 100 | 100 |
| Mar | 6 | 75 | 100 | 100 | 100 |
| Apr | 2 | 45 | 98 | 100 | 100 |
| May | 1 | 24 | 57 | 98 | 100 |
| Jun | 0 | 12 | 24 | 65 | 96 |
| Sep | 0 | 5 | 8 | 58 | 99 |
| Oct | 1 | 37 | 61 | 98 | 100 |
| Nov | 5 | 62 | 97 | 99 | – |
| Dec | 14 | 93 | 100 | – | – |

(– no cells with an albedo in that month, polar night.) Northeast, 83 cells: April 61, May 7, June 0,
September 0, October 6, November 42 with snowy albedo.

So the fully snowy level rests on extrapolation south of 55°N in May, June and September, and south of 35°N
in every month. The 4–6 ka rise from today to fully snowy comes mostly from May–June and November–December (0.0039 of 0.0061), and
the 8–10 ka fall mostly from April–June and September (0.0330 of 0.0442): months with weak support at mid-latitudes.

## Open

- Andria (question file, section 13): quote the snowier levels for the whole domain, or only where snow
  occurs today?
- Splitting out a snow term for a changing-snow scenario is deferred.

## Appendix: the script (read-only, from the main checkout)

```r
# Five uniform snow levels as exact blends of finished runs (means only), read-only.
# F snow-free (85057e2), M today's MOD10CM mix (c0c8f13), A all_snowy (0072f5b).
V = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
runs = c(F = '85057e2/.rundirs/loc100-snowfree-full', M = 'c0c8f13/.rundirs/snow-mixing', A = '0072f5b/.rundirs/all-snowy')
rd = function(r, f) read.csv(file.path(V, runs[[r]], 'output/forcing', f))
levels = function(F, M, A) cbind(none = F, half_to_none = (F + M) / 2, today = M, half_to_snowy = (M + A) / 2, fully_snowy = A)
key = function(d, cols) do.call(paste, d[cols])
show = function(file, cols, value, filter = NULL) {
  d = lapply(names(runs), function(r) { x = rd(r, file); if (!is.null(filter)) x = x[filter(x), ]; x })
  names(d) = names(runs)
  k = key(d$M, cols)
  for (r in c('F', 'A')) stopifnot(setequal(key(d[[r]], cols), k))
  g = function(r) d[[r]][[value]][match(k, key(d[[r]], cols))]
  out = data.frame(d$M[cols], round(levels(g('F'), g('M'), g('A')), 4))
  print(out, row.names = FALSE)
}
cat('\n## Totals, global equivalent W/m2, by kernel and period\n')
show('forcing_by_period.csv', c('kernel', 'period'), 'global_equiv')
cat('\n## HadGEM3 vegetation and ice parts, global equivalent W/m2\n')
show('forcing_by_period_variant_sensitivity.csv', c('variant', 'period'), 'global_equiv', function(x) x$variant %in% c('veg_part', 'ice_part', 'veg_ice_parts'))
cat('\n## HadGEM3 monthly contributions to the annual global equivalent, 8-10 ka and 4-6 ka (W/m2)\n')
mon = lapply(names(runs), function(r) { x = rd(r, 'forcing_by_month_latitude.csv'); x = x[x$kernel == 'hadgem', ]
  aggregate(contribution_to_annual ~ period + month, x, sum) })
names(mon) = names(runs)
k = key(mon$M, c('period', 'month')); g = function(r) mon[[r]]$contribution_to_annual[match(k, key(mon[[r]], c('period', 'month')))]
m = data.frame(mon$M[c('period', 'month')], round(levels(g('F'), g('M'), g('A')), 4))
m = m[m$period %in% unique(m$period)[grepl('^(4|8)', unique(m$period))], ]
m$month = factor(m$month, tolower(month.abb)); print(m[order(m$period, m$month), ], row.names = FALSE)
cat('\n## Support: share of land cells with a snowy calibration albedo (full_75), by month and latitude\n')
cal = read.csv('/home/expert/Documents/contracting/Andria/paleo-RF/data/albedo_modis_cells.csv')
cal = cal[!is.na(cal$full_75), ]
cal$band = cut(cal$y, c(-Inf, 35, 45, 55, 65, Inf), c('<35N', '35-45N', '45-55N', '55-65N', '>65N'))
s = with(cal, tapply(!is.na(full_75_snowy), list(month, band), mean))
s = round(100 * s[tolower(month.abb), ]); print(s)
ne = cal$x > -80 & cal$x < -66 & cal$y > 40 & cal$y < 48
print(with(cal[ne, ], tapply(!is.na(full_75_snowy), month, sum))[tolower(month.abb)]); cat('NE cells:', sum(ne & cal$month == 'jan'), '\n')
```
