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
source('R/hindcast_comparison.R')
dirs = commandArgs(TRUE)   # snow-free, snowy, this run, today's MOD10CM mix
product = function(i, id) readRDS(path_file(list(root = dirs[i], tag = ALBEDO_TAG), id))
summer = c('jul', 'aug')
key = function(t) paste(t$x, t$y, t$year, t$month)
# Predictions: kept cell-months equal the snowy run (ten months) or the snow-free run (July, August), exactly.
s = lapply(1:3, function(i) product(i, 'prediction_summary'))
all_snowy = s[[3]]
source_of = ifelse(all_snowy$month %in% summer, 1L, 2L)
for (i in 1:2) {
  rows = all_snowy[source_of == i, ]
  at = match(key(rows), key(s[[i]]))
  stopifnot(!anyNA(at), identical(rows$alb_mean, s[[i]]$alb_mean[at]), identical(rows$alb_sd, s[[i]]$alb_sd[at]))
}
weights = read.csv(path_file(list(root = dirs[3], tag = ALBEDO_TAG), 'snow_mod10cm_cells'))
dropped = paste(weights$x, weights$y, weights$month)[is.na(weights$value) & !weights$night & !weights$month %in% summer]
free_cm = paste(s[[1]]$x, s[[1]]$y, s[[1]]$month)
stopifnot(nrow(all_snowy) == sum(!free_cm %in% dropped))
cat('predictions: ', nrow(all_snowy), 'rows equal their source run;', length(dropped), 'cell-months dropped as in the MOD10CM mix\\n')
rm(s, all_snowy)
# Forcing: every rf_ column, row by row.
f = lapply(1:4, function(i) product(i, 'forcing'))
columns = grep('^rf_', names(f[[3]]), value = TRUE)
fkey = function(t) paste(t$x, t$y, t$year, t$month)
this = f[[3]]
for (i in 1:2) {
  rows = this[this$month %in% summer == (i == 1), ]
  at = match(fkey(rows), fkey(f[[i]]))
  stopifnot(!anyNA(at))
  for (column in columns) stopifnot(isTRUE(all.equal(rows[[column]], f[[i]][[column]][at], tolerance = 0)))
}
mix = f[[4]]
w = weights$value; w[is.na(w) & weights$night] = 1
w = w[match(paste(mix$x, mix$y, mix$month), paste(weights$x, weights$y, weights$month))]
w[mix$month %in% summer] = 0
at_free = match(fkey(mix), fkey(f[[1]])); at_all = match(fkey(mix), fkey(this))
stopifnot(!anyNA(at_free), !anyNA(at_all), !anyNA(w))
for (column in columns) {
  blend = (1 - w) * f[[1]][[column]][at_free] + w * this[[column]][at_all]
  stopifnot(identical(is.na(blend), is.na(mix[[column]])), all(abs(blend - mix[[column]]) < 1e-9, na.rm = TRUE))
}
cat('forcing: ', length(columns), 'columns; this run equals its source runs and today\\'s mix is (1 - w) x snow-free + w x fully snowy on all', nrow(mix), 'rows\\n')
"
list(
  name     = 'all-snowy',
  commit   = 'COMMIT',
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
