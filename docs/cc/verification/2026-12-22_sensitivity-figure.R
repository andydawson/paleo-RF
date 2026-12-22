# The forcing sensitivity figure (tools/plotting/plot_forcing_sensitivity.R; issue #33, Chris 21-22 December
# 2026). A plotting tool only: no pipeline script runs. Checks: the tool runs on the finished runs it reads
# (read only, by absolute path under ../paleo-RF-verify) and exits 0, which includes its own stop unless
# every run's vegetation and ice parts add up to its total; then its PNG and PDF exist in the run folder.
# The x0.75 and x1.25 snow runs need the snow_scale setting (merged from chris-dev, e6d48b2) in the code at this
# commit, or their saved configurations are refused.
out = '.rundirs/sensitivity-figure/figures'
list(
  name    = 'sensitivity-figure',
  commit  = '24847b48a87c4be654fbbb215ae488b226b8e0e3',
  config  = 'config.R',
  scripts = character(),
  checks  = list(c('tools/plotting/plot_forcing_sensitivity.R', out),
                 c('-e', sprintf("stopifnot(file.exists(file.path('%s', c('forcing_sensitivity.png', 'forcing_sensitivity.pdf'))))", out))),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
