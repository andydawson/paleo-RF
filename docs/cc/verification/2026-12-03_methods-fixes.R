# Methods-draft corrections; the only code file touched is a comment in scripts/9_forcing_barplot.R.
# No pipeline script runs; checks: script 9 still parses, and the configuration and path tests pass.
list(
  name    = 'methods-fixes',
  commit  = '48091147ca208a34255811a156f1600c49d289f4',
  config  = 'config.R',
  scripts = character(),
  checks  = list(c('-e', "invisible(parse('scripts/9_forcing_barplot.R'))"), 'tests/test_config.R', 'tests/test_paths.R'),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
