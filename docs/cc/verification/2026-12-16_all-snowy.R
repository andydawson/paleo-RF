# The fully snowy level (snow_weights = 'all_snowy'; Chris, 13 and 16 December 2026): mix the saved loc100_linear
# snow-free and snowy predictions with weight 1 wherever the MOD10CM mix keeps a cell-month, and run the forcing
# pipeline. No refits. The checks are the row identities the reviews agreed (Fable 13 December, finding 7; Astra 6.3,
# 16 December): in the ten snowy months this run equals the snowy run, in July and August the snow-free run, row by
# row, in the predictions and in every forcing column; and today's MOD10CM mix (c0c8f13) is (1 - w) x snow-free + w x
# this run in every forcing column, which is what makes the in-between levels exact blends of finished runs.
verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
sources = file.path(verify, '85057e2/.rundirs', paste0('loc100-', c('snowfree', 'snowy'), '-full'))
modern = file.path(verify, 'c0c8f13/.rundirs/snow-mixing')
baseline = file.path(verify, '50649fb/.rundirs/full-run-dalton')
out = '.rundirs/all-snowy'
checks = "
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
  cat(id, ':', nrow(this), 'rows, the same as in the modern mix; each equal to its source run in', paste(columns, collapse = ', '), '\n')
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
cat('forcing:', length(columns), 'columns; this run equals its source runs, and the modern mix is (1 - w) x snow-free + w x fully snowy on all', nrow(mix), 'rows\n')
"
list(
  name     = 'all-snowy',
  commit   = '0072f5b07f0192a62d0a32490d9ea06d53f6546f',
  config   = 'config.R',
  settings = list(analysis = list(draws = list(seed = 1549466984), prediction = list(
    snow_weights = 'all_snowy', snow_free_run = sources[1], snowy_run = sources[2]))),
  scripts  = c('scripts/6_prediction_model.R', 'scripts/7_plot_preds.R', 'scripts/7a_alb_diff_full.R',
               'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R', 'scripts/10_forcing_breakdown.R'),
  checks   = list('tests/test_snow_mixing.R', 'tests/test_paths.R', 'tests/test_config.R',
                  c('-e', checks, sources, out, modern),
                  c('tools/compare_hemlock_snow.R', file.path(out, 'hemlock'), baseline, sources[2], sources[1], out, '--fill-missing')),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
