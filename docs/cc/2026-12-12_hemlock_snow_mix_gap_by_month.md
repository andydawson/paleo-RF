# Why the modern-snow mix differs from the all-days baseline on the hemlock decline

12 December 2026. Chris asked for a month-by-month check of the gap after the first mixed run (merged a14819e,
issue #30). Read-only on the saved runs; no refits. Reviewed by Astra and Fable
(`2026-12-12_hemlock_snow_mix_gap_review_codex_gpt6astra.md`, `..._review_fable.md`); their findings are applied here.

**The gap.** Northeast (80 to 66 W, 40 to 48 N), hemlock decline 6 to 4.5 ka, HadGEM3 vegetation forcing (script 8's
`rf_hadgem_veg_part`, summed over the three steps, area-weighted, the same 83 cells in every month and run): 12-month
mean −1.20 W/m² for the mix (MOD10CM weights) against −0.83 for the all-days run, a gap of −0.37. Negative forcing is
cooling: the surface brightens as summergreen trees replace evergreens.

**The split.** Per cell, the mix is (1 − w) × snow-free + w × snowy, so the gap splits exactly into
(1 − w)(snow-free − all-days), the snow-free share, plus w(snowy − all-days), the snowy share, computed per cell and
then averaged over the region. The cell identity was checked on every cell-month (to 1e-9), and the two shares add up
to the gap in every month. W/m²:

| Month | Mean weight | All days | Snowy | Snow-free | Mix | Gap | From snow-free share | From snowy share |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Jan | 0.85 | 1.90 | 0.09 | −0.16 | 0.04 | −1.86 | −0.27 | −1.59 |
| Feb | 0.86 | 0.60 | 0.05 | 0.27 | 0.09 | −0.50 | −0.05 | −0.46 |
| Mar | 0.68 | −3.44 | 0.51 | −0.50 | 0.16 | +3.60 | +0.80 | +2.81 |
| Apr | 0.22 | 0.29 | −1.95 | −0.68 | −0.93 | −1.22 | −0.75 | −0.47 |
| May | 0.006 | −0.65 | −2.26 | −1.70 | −1.70 | −1.05 | −1.05 | 0.00 |
| Jun | 0.001 | −2.41 | −2.76 | −4.03 | −4.03 | −1.62 | −1.62 | 0.00 |
| Jul | 0 | −3.13 | — | −3.32 | −3.32 | −0.18 | −0.18 | 0 |
| Aug | 0 | −2.78 | — | −2.74 | −2.74 | +0.04 | +0.04 | 0 |
| Sep | 0.001 | −1.58 | −0.64 | −1.63 | −1.63 | −0.06 | −0.06 | 0.00 |
| Oct | 0.02 | −0.76 | −2.61 | −0.48 | −0.51 | +0.25 | +0.28 | −0.03 |
| Nov | 0.17 | 0.67 | 0.47 | −0.55 | −0.43 | −1.09 | −1.06 | −0.03 |
| Dec | 0.68 | 1.31 | 0.94 | −0.14 | 0.56 | −0.75 | −0.45 | −0.30 |
| **12-month mean** | | **−0.83** | | | **−1.20** | **−0.37** | **−0.36** | **−0.01** |

Mean weight: the area-weighted MOD10CM snow fraction (night-coded gaps as 1; none occur in this box; July and August
0 by design). Monthly contributions to the 12-month gap are the Gap column divided by 12.

**What it shows.**
- Nearly all of the 12-month gap (−0.36 of −0.37) comes from the snow-free share: the snow-free calibration gives a
  stronger brightening, so more cooling, than the all-days calibration, mainly in April, May, June and November.
- By month: December to March (mean weight above 0.5) net +0.04 of the 12-month gap; April to November give −0.41,
  of which April to June −0.32 and November −0.09; July and August −0.01.
- The snowy share is large in single months but cancels over the year (January −1.59, March +2.81).
- July to October agree within 0.3 W/m² month by month.
- In winter the all-days run swings more than either source (January +1.90 and March −3.44, against sources between
  −0.50 and +0.51).

**The model terms.** The fitted summergreen-minus-evergreen difference (logit scale, ± standard error; the whole
domain's, not the northeast's):

| Month | All days | Snowy | Snow-free |
|---|---|---|---|
| Apr | −0.10 ± 0.20 | 0.39 ± 0.25 | 0.24 ± 0.14 |
| May | 0.15 ± 0.25 | 0.41 ± 0.28 | 0.43 ± 0.10 |
| Jun | 0.43 ± 0.18 | 0.40 ± 0.39 | 0.70 ± 0.10 |
| Nov | −0.60 ± 0.22 | −0.15 ± 0.38 | 0.58 ± 0.14 |

In April, May and November the all-days point estimate lies below both sources', so on point estimates the all-days
fit is not simply a blend of the two. Snow-free minus all-days is about 1.4 (April), 1.0 (May), 1.3 (June) and 4.5
(November) standard errors on an independence assumption; the fits share data (snow-free days are part of all days),
so these are a rough guide. A likely cause is that the all-days fit pools snowy and snow-free retrievals across the
whole domain; that is not tested here.

**Not checked.** Why the all-days fit departs from both sources; other kernels and regions; draw-level spread.

**Correction.** My closing comment on issue #30 said the gap came mostly from the snow-free calibration's summer
response: right on the calibration, wrong on the season (it is April to June and November). The first correction
posted there said the gap came from the snowy months, which is wrong: December to March net +0.04.

## How it was computed

Runs under `paleo-RF-verify/`: all days `50649fb/.rundirs/full-run-dalton`; snowy and snow-free
`85057e2/.rundirs/loc100-{snowy,snowfree}-full`; mix `c0c8f13/.rundirs/snow-mixing`. Weights
`data/snow_mod10cm_cells.csv`. Saved forcing tables read with the functions of `R/hindcast_comparison.R` and
`R/forcing_periods.R` (as `tools/compare_hemlock_snow.R` does); the monthly totals equal that tool's
`hemlock_by_month_and_run.csv` in the mixed run folder. The script (run read-only; a first version averaged before
splitting, found by both reviewers, and was fixed):

```r
# Split the hemlock-decline gap (mixed minus all-days vegetation forcing, HadGEM3, 6 to 4.5 ka, northeast)
# by month into the part from the snow-free share and the part from the snowy share. Read-only on saved runs.
# Per cell: mixed = (1 - w) free + w snowy, so mixed - all = (1 - w)(free - all) + w (snowy - all).
setwd('/home/expert/Documents/contracting/Andria/paleo-RF-wt/questions')   # chris-dev with the mixing merged
source('R/forcing_periods.R'); source('R/hindcast_comparison.R'); library(dplyr)
V = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/'
dirs = c(all_days = '50649fb/.rundirs/full-run-dalton', snowy = '85057e2/.rundirs/loc100-snowy-full',
         snow_free = '85057e2/.rundirs/loc100-snowfree-full', mixed = 'c0c8f13/.rundirs/snow-mixing')
sums = lapply(names(dirs), function(name) {
  run = open_run(paste0(V, dirs[[name]]), TRUE)
  f = read_product(run, 'forcing')
  f = f[separation_northeast(f), c('cell_id', 'x', 'y', 'year', 'month', 'area', 'rf_hadgem_veg_part')]
  f$area = as.numeric(f$area)
  s = period_cell_months(assign_forcing_periods(f, HEMLOCK_INTERVAL, run$cfg$analysis$ages), 'rf_hadgem_veg_part')
  xy = unique(f[c('cell_id', 'x', 'y')])
  s = s[!is.na(s$period), ]
  s = cbind(s, xy[match(s$cell_id, xy$cell_id), c('x', 'y')])
  setNames(s[c('cell_id', 'x', 'y', 'month', 'area', 'value')], c('cell_id', 'x', 'y', 'month', 'area', name))
})
t = Reduce(function(a, b) merge(a, b[c('cell_id', 'month', names(b)[6])], by = c('cell_id', 'month'), all.x = TRUE), sums)
w = read.csv('data/snow_mod10cm_cells.csv')
w$value[is.na(w$value) & w$night] = 1
t$w = w$value[match(paste(t$x, t$y, t$month), paste(w$x, w$y, w$month))]
summer = t$month %in% c('jul', 'aug'); t$w[summer] = 0; t$snowy[summer] = 0
t = t[is.finite(t$all_days) & is.finite(t$snow_free) & is.finite(t$snowy) & is.finite(t$mixed) & !is.na(t$w), ]
stopifnot(all(abs(t$mixed - ((1 - t$w) * t$snow_free + t$w * t$snowy)) < 1e-9))
# The shares are computed per cell before any regional mean (summarise() would otherwise reuse the means).
t$from_snow_free_share = (1 - t$w) * (t$snow_free - t$all_days)
t$from_snowy_share = t$w * (t$snowy - t$all_days)
out = t %>% group_by(month) %>% summarise(cells = n(), mean_weight = weighted.mean(w, area),
  all_days = weighted.mean(all_days, area), snowy = weighted.mean(snowy, area), snow_free = weighted.mean(snow_free, area),
  mixed = weighted.mean(mixed, area), gap = mixed - all_days,
  from_snow_free_share = weighted.mean(from_snow_free_share, area),
  from_snowy_share = weighted.mean(from_snowy_share, area), .groups = 'drop')
out = out[match(MONTHS, out$month), ]
out$snowy[out$month %in% c('jul', 'aug')] = NA
print(as.data.frame(out), digits = 3, row.names = FALSE)
cat('12-month means:', sprintf('%s %.3f', c('all_days', 'mixed', 'gap', 'from_snow_free_share', 'from_snowy_share'),
    colMeans(out[c('all_days', 'mixed', 'gap', 'from_snow_free_share', 'from_snowy_share')])), '\n')
```
