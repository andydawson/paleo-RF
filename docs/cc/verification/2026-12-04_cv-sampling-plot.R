# The cross-validation explainer deck's pictures (tools/plotting/plot_cv_sampling.R; Chris, 3 December 2026).
# A plotting tool only: no pipeline script runs. Checks: the tool parses and runs on the finished protocol 2
# holdouts run it reads (read only), writing its two figures in the verification worktree.
list(
  name    = 'cv-sampling-plot',
  commit  = '287df1dd3bf463dac404b3be91f144465e40020f',
  config  = 'config.R',
  scripts = character(),
  checks  = list('tools/plotting/plot_cv_sampling.R',
                 c('-e', "stopifnot(file.exists(c('figures/diagnostics/cv_triangles.png', 'figures/diagnostics/cv_map.png')))")),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
