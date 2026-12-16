# Script 6 changed (all_snowy): repeat the seed-1 gate's evaluation and prediction with its saved inputs and fits.
legacy = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/9c8dea1/.rundirs/gate-legacy-full'
fits = list.files(file.path(legacy, 'output/calibration'), pattern = '\\.RDS$')
inputs = c('data/calibration_modern_lct_interp_bluesky.RDS', 'data/lct_paleo_reveals_interp.RDS',
           file.path('output/calibration', fits[!grepl('_selected_', fits)]))
list(
  name     = 'all-snowy-legacy',
  commit   = '0072f5b07f0192a62d0a32490d9ea06d53f6546f',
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
", legacy, '.rundirs/all-snowy-legacy')),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', CORES = '8-15'))
