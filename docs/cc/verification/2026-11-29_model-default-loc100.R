# The default prediction model becomes loc100_linear (config.R); configs/legacy_config.R keeps model 8.
# No pipeline script runs: the whole pipeline with this model ran in the cv2-winner verification
# (7 November, with an override), and the full run will exercise the default. Checks: the configuration
# and registry tests, and both configurations resolve to the intended model.
resolve = "id = function(f) eval(parse(f))$analysis$calibration$model_id
stopifnot(identical(id('config.R'), 'loc100_linear'), identical(id('configs/legacy_config.R'), 'mod8'))"
list(
  name    = 'model-default-loc100',
  commit  = '0e07ad3c3e81979adb0cc58d159f4d98226fb21c',
  config  = 'config.R',
  scripts = character(),
  checks  = list('tests/test_config.R', 'tests/test_paths.R', 'tests/test_model_registry.R', c('-e', resolve)),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
