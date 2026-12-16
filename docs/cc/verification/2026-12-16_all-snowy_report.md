# Verification all-snowy: PASS

- verdict: **PASS**
- commit: 0072f5b07f0192a62d0a32490d9ea06d53f6546f
- spec: `docs/cc/verification/2026-12-16_all-snowy.R`
- started 2026-12-16 07:41:55 UTC, finished 2026-12-16 10:15:54 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/0072f5b` at 0072f5b07f0192a62d0a32490d9ea06d53f6546f; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/all-snowy`; configuration `.rundirs/all-snowy/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/6_prediction_model.R: exit status 0, 9.6 min, run record `20261216T074208.601Z_1342935.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 77.2 min, run record `20261216T075151.276Z_1365528.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 63.3 min, run record `20261216T090906.021Z_1537336.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261216T101223.743Z_1675010.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261216T101249.626Z_1675901.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261216T101337.763Z_1677670.md`, 1 outputs

## Anchors


## Checks

- `tests/test_snow_mixing.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_config.R`: exit status 0
- `-e 
source('R/hindcast_comparison.R')   # row_key(): x, y, year, month
dirs = commandArgs(TRUE)   # 1 snow-free, 2 snowy, 3 this run, 4 today's MOD10CM mix
product = function(i, id) readRDS(path_file(list(root = dirs[i], tag = ALBEDO_TAG), id))
summer = c('jul', 'aug')
one_to_one = function(rows, table) { at = match(row_key(rows), row_key(table)); stopifnot(!anyNA(at), !anyDuplicated(at)); at }
# Predictions: the same rows as today's mix, one to one; each equal to the snowy run (ten months) or the
# snow-free run (July, August) in the point prediction and every summary column, exactly.
for (id in c('prediction_point', 'prediction_summary')) {
  t = lapply(1:4, function(i) as.data.frame(product(i, id)))
  this = t[[3]]
  stopifnot(identical(sort(row_key(this)), sort(row_key(t[[4]]))))
  columns = grep('^alb_', names(this), value = TRUE)
  for (i in 1:2) {
    rows = this[(this$month %in% summer) == (i == 1), ]
    at = one_to_one(rows, t[[i]])
    for (column in columns) stopifnot(identical(rows[[column]], t[[i]][[column]][at]))
  }
  cat(id, ':', nrow(this), 'rows, the same as in the modern mix; each equal to its source run in', paste(columns, collapse = ', '), '
')
}
# Forcing: every rf_ column of today's mix, row by row.
f = lapply(1:4, function(i) as.data.frame(product(i, 'forcing')))
mix = f[[4]]; this = f[[3]]
columns = grep('^rf_', names(mix), value = TRUE)
stopifnot(identical(sort(row_key(this)), sort(row_key(mix))))
for (i in 1:2) {
  rows = this[(this$month %in% summer) == (i == 1), ]
  at = one_to_one(rows, f[[i]])
  stopifnot(identical(as.numeric(rows$area), as.numeric(f[[i]]$area[at])))
  for (column in columns) stopifnot(identical(rows[[column]], f[[i]][[column]][at]))
}
weights = read.csv(path_file(list(root = dirs[3], tag = ALBEDO_TAG), 'snow_mod10cm_cells'))
w = weights$value; w[is.na(w) & weights$night] = 1
w = w[match(paste(mix$x, mix$y, mix$month), paste(weights$x, weights$y, weights$month))]
w[mix$month %in% summer] = 0
at_free = one_to_one(mix, f[[1]]); at_all = one_to_one(mix, this)
stopifnot(!anyNA(w), identical(as.numeric(mix$area), as.numeric(this$area[at_all])))
for (column in columns) {
  blend = (1 - w) * f[[1]][[column]][at_free] + w * this[[column]][at_all]
  stopifnot(identical(is.na(blend), is.na(mix[[column]])), all(abs(blend - mix[[column]]) < 1e-9, na.rm = TRUE))
}
cat('forcing:', length(columns), 'columns; this run equals its source runs, and the modern mix is (1 - w) x snow-free + w x fully snowy on all', nrow(mix), 'rows
')
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowy-full .rundirs/all-snowy /home/expert/Documents/contracting/Andria/paleo-RF-verify/c0c8f13/.rundirs/snow-mixing`: exit status 0
- `tools/compare_hemlock_snow.R .rundirs/all-snowy/hemlock /home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb/.rundirs/full-run-dalton /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowy-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full .rundirs/all-snowy --fill-missing`: exit status 0

## Failures

- none
