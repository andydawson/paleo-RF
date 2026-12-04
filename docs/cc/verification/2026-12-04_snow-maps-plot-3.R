# Re-run on 4 December with chris-dev (now including cv-autocorr) merged in, and cv-diagram-1203, which merges just before it; otherwise as 2026-12-04_snow-maps-plot-2.R.

# The snow maps for Andria (tools/plotting/plot_snow_weights.R; Chris, 3 December 2026). A plotting tool only:
# no pipeline script runs. Its inputs (data/mod10cm/, data/albedo_modis_cells.csv) are not frozen inputs, so
# they are not linked into the verification worktree and the tool cannot run there; the check is that it
# parses. It was run by hand in its worktree on 3 December to make the maps sent to Chris.
list(
  name    = 'snow-maps-plot-3',
  commit  = '10238a4b9e7bd0237acb97a6b3119f2ef071c392',
  config  = 'config.R',
  scripts = character(),
  checks  = list(c('-e', "invisible(parse('tools/plotting/plot_snow_weights.R'))")),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
