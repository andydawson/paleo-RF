# Snow refit with loc100_linear (Chris, 3 December 2026: "Refit now"), snow_free days, months may-aug: one of six
# month-split model-fitting parts, as runs 2 and 7 of 2 to 4 November (model 8), now with the default model
# loc100_linear (config.R). Same cell table version (full_75) and fixed seed 1549466984 as those runs.
# July and August are left out of the snowy fits, as in run 7 (Chris, 1 November).
list(
  name     = 'loc100-snowfree-fit-may-aug',
  commit   = '2f80eefd59621af0f0ea3b9dae5a5871f8ebfc0d',
  config   = 'config.R',
  settings = list(analysis = list(months = c('may','jun','jul','aug'), albedo = list(statistic = 'snow_free'), draws = list(seed = 1549466984))),
  scripts  = c('scripts/1_veg_lct_prep.R', 'scripts/2_calibration_lct_bluesky.R', 'scripts/4_calibration_model.R'),
  checks   = list('tests/test_config.R', 'tests/test_paths.R'),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
