# Re-run on 4 December after bringing chris-dev into the branch, so the merge check finds the merged code verified; otherwise as 2026-12-04_cv-sampling-plot.R.

# The cross-validation explainer deck's pictures (tools/plotting/plot_cv_sampling.R; Chris, 3 December 2026).
# A plotting tool only: no pipeline script runs. Checks: the tool parses and runs on the finished protocol 2
# holdouts run it reads (read only), writing its two figures in the verification worktree.
list(
  name    = 'cv-sampling-plot-2',
  commit  = '85b9583c756517e1b8d23f256220ad5fd288e3cb',
  config  = 'config.R',
  scripts = character(),
  checks  = list('tools/plotting/plot_cv_sampling.R',
                 c('-e', "stopifnot(file.exists(c('figures/diagnostics/cv_triangles.png', 'figures/diagnostics/cv_map.png')))")),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
