# Script 6 changed (snow_scale, issue #32): repeat the seed-1 gate's evaluation and prediction with its saved inputs and fits.
legacy = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/9c8dea1/.rundirs/gate-legacy-full'
fits = list.files(file.path(legacy, 'output/calibration'), pattern = '\\.RDS$')
inputs = c('data/calibration_modern_lct_interp_bluesky.RDS', 'data/lct_paleo_reveals_interp.RDS',
           file.path('output/calibration', fits[!grepl('_selected_', fits)]))
list(
  name     = 'snow-scale-legacy',
  commit   = '72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb',
  config   = 'configs/legacy_config.R',
  settings = list(analysis = list(prediction = list(snow_weights = 'none'))),
  copy     = lapply(inputs, function(p) c(file.path(legacy, p), p)),
  scripts  = c('scripts/5_calibration_eval.R', 'scripts/6_prediction_model.R'),
  anchors  = 'tests/anchors/interp-seed1-2026-10-14',
  checks   = list(c('-e', "
source('R/paths.R')
dirs = commandArgs(TRUE)
paths = list(tag = ALBEDO_TAG)
files = c(vapply(MONTHS, function(m) path_file(paths, 'prediction_point_month', m), ''),
          path_file(paths, 'prediction_point'))
expected = unname(tools::md5sum(file.path(dirs[1], files)))
stopifnot(!anyNA(expected), identical(unname(tools::md5sum(file.path(dirs[2], files))), expected))
cat(length(files), 'point prediction files are byte-identical to the seed-1 gate\\n')
", legacy, '.rundirs/snow-scale-legacy')),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', CORES = '8-15'))
