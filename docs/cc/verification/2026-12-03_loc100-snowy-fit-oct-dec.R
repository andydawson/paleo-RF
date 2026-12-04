# Snow refit with loc100_linear (Chris, 3 December 2026: "Refit now"), snowy days, months oct-dec: one of six
# month-split model-fitting parts, as runs 2 and 7 of 2 to 4 November (model 8), now with the default model
# loc100_linear (config.R). Same cell table version (full_75) and fixed seed 1549466984 as those runs.
# July and August are left out of the snowy fits, as in run 7 (Chris, 1 November).
list(
  name     = 'loc100-snowy-fit-oct-dec',
  commit   = '24e64f07f646ad23173ac2840de1b8777a352ffe',
  config   = 'config.R',
  settings = list(analysis = list(months = c('oct','nov','dec'), albedo = list(statistic = 'snowy'), draws = list(seed = 1549466984))),
  scripts  = c('scripts/1_veg_lct_prep.R', 'scripts/2_calibration_lct_bluesky.R', 'scripts/4_calibration_model.R'),
  checks   = list('tests/test_config.R', 'tests/test_paths.R'),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
