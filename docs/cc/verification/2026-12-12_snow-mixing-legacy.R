# Repeat the seed-1 gate's evaluation and prediction with its saved inputs and fits.
legacy = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/9c8dea1/.rundirs/gate-legacy-full'
fits = list.files(file.path(legacy, 'output/calibration'), pattern = '\\.RDS$')
inputs = c('data/calibration_modern_lct_interp_bluesky.RDS', 'data/lct_paleo_reveals_interp.RDS',
           file.path('output/calibration', fits[!grepl('_selected_', fits)]))
list(
  name     = 'snow-mixing-legacy',
  commit   = 'COMMIT',
  config   = 'configs/legacy_config.R',
  settings = list(analysis = list(prediction = list(snow_weights = 'none'))),
  copy     = lapply(inputs, function(p) c(file.path(legacy, p), p)),
  scripts  = c('scripts/5_calibration_eval.R', 'scripts/6_prediction_model.R'),
  anchors  = 'tests/anchors/interp-seed1-2026-10-14',
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '8', CORES = '8-15'))
