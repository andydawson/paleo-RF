# Verification snow-scale-125: PASS

- verdict: **PASS**
- commit: 72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb
- spec: `docs/cc/verification/2026-12-22_snow-scale-125.R`
- started 2026-12-22 06:16:56 UTC, finished 2026-12-22 09:09:12 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/72d464e` at 72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/snow-scale-125`; configuration `.rundirs/snow-scale-125/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/6_prediction_model.R: exit status 0, 9.4 min, run record `20261222T061709.058Z_3690825.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 75.8 min, run record `20261222T062637.079Z_3711583.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 83.8 min, run record `20261222T074223.580Z_3876824.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261222T090611.019Z_4063330.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261222T090635.721Z_4064249.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261222T090721.780Z_4065935.md`, 1 outputs

## Anchors


## Checks

- `tests/test_snow_mixing.R`: exit status 0
- `tests/test_config.R`: exit status 0
- `-e 
source('R/hindcast_comparison.R')   # row_key(): x, y, year, month
args = commandArgs(TRUE)   # 1 snow-free, 2 fully snowy, 3 this run, 4 today's MOD10CM mix, 5 the scale
dirs = args[1:4]; scale = as.numeric(args[5])
product = function(i, id) as.data.frame(readRDS(path_file(list(root = dirs[i], tag = ALBEDO_TAG), id)))
one_to_one = function(rows, table) { at = match(row_key(rows), row_key(table)); stopifnot(!anyNA(at), !anyDuplicated(at)); at }
weights = read.csv(path_file(list(tag = ALBEDO_TAG), 'snow_mod10cm_cells'))
# w' for each row, and how many rows reach 1 by the night fill and by the cap (July and August excluded).
scaled_weight = function(rows) {
  at = match(paste(rows$x, rows$y, rows$month), paste(weights$x, weights$y, weights$month))
  w = weights$value[at]
  summer = rows$month %in% c('jul', 'aug')
  night = is.na(w) & weights$night[at] %in% TRUE & !summer
  cap = !is.na(w) & scale * w >= 1 & !summer
  w = pmin(1, scale * w); w[night] = 1; w[summer] = 0
  stopifnot(!anyNA(w))
  list(w = w, night = sum(night), cap = sum(cap))
}
blend_check = function(id, columns) {
  t = lapply(1:4, product, id = id)
  this = t[[3]]
  stopifnot(identical(sort(row_key(this)), sort(row_key(t[[4]]))))
  w = scaled_weight(this)
  at_free = one_to_one(this, t[[1]]); at_snowy = one_to_one(this, t[[2]])
  for (column in columns) {
    blend = (1 - w$w) * t[[1]][[column]][at_free] + w$w * t[[2]][[column]][at_snowy]
    stopifnot(identical(is.na(blend), is.na(this[[column]])), all(abs(blend - this[[column]]) < 1e-9, na.rm = TRUE))
  }
  cat(id, ': scale', scale, ';', nrow(this), 'rows, keys as in the modern mix; blend holds in', length(columns),
      'columns; w = 1 at night on', w$night, 'rows, by the cap on', w$cap, 'rows
')
}
blend_check('prediction_point', 'alb_mean')
blend_check('prediction_summary', 'alb_mean')
blend_check('forcing', grep('^rf_', names(product(3, 'forcing')), value = TRUE))
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/0072f5b/.rundirs/all-snowy .rundirs/snow-scale-125 /home/expert/Documents/contracting/Andria/paleo-RF-verify/c0c8f13/.rundirs/snow-mixing 1.25`: exit status 0

## Failures

- none
