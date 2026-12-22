# Not a spec: the shared part of 2026-12-22_snow-scale-075.R and -125.R (issue #32). Its value is a
# function of the scale that returns the spec, so the two levels run the same scripts and the same check.
# Today's snow times the scale (snow_weights = 'mod10cm', snow_scale; Chris, 21 December 2026) mixes the
# saved loc100_linear snow-free and snowy predictions, and the forcing pipeline runs on the mix. No refits.
# The check: this run's rows are today's mix's (c0c8f13), and on every row this run =
# (1 - w') x snow-free run + w' x fully snowy run (0072f5b), with w' = min(1, scale x w), w' = 1 where w is
# missing at polar night, and w' = 0 in July and August. The fully snowy run equals the snowy run in the ten
# snowy months (2026-12-16_all-snowy.R), and the forcing is linear in the albedo of each cell-month, so the
# identity holds in the predictions' alb_mean and in every rf_ column.
function(scale, name) {
  verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
  sources = file.path(verify, '85057e2/.rundirs', paste0('loc100-', c('snowfree', 'snowy'), '-full'))
  all_snowy = file.path(verify, '0072f5b/.rundirs/all-snowy')
  modern = file.path(verify, 'c0c8f13/.rundirs/snow-mixing')
  out = file.path('.rundirs', name)
  checks = "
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
      'columns; w = 1 at night on', w$night, 'rows, by the cap on', w$cap, 'rows\n')
}
blend_check('prediction_point', 'alb_mean')
blend_check('prediction_summary', 'alb_mean')
blend_check('forcing', grep('^rf_', names(product(3, 'forcing')), value = TRUE))
"
  list(
    name     = name,
    commit   = '72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb',
    config   = 'config.R',
    settings = list(analysis = list(draws = list(prediction = 100, seed = 1549466984), prediction = list(
      snow_weights = 'mod10cm', snow_free_run = sources[1], snowy_run = sources[2], snow_scale = scale))),
    scripts  = c('scripts/6_prediction_model.R', 'scripts/7_plot_preds.R', 'scripts/7a_alb_diff_full.R',
                 'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R', 'scripts/10_forcing_breakdown.R'),
    checks   = list('tests/test_snow_mixing.R', 'tests/test_config.R',
                    c('-e', checks, sources[1], all_snowy, out, modern, format(scale))),
    rscript  = 'tools/rscript.sh',
    env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
}
