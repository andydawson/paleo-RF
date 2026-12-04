# Re-run on 4 December after bringing chris-dev into the branch, so the merge check finds the merged code verified; otherwise as 2026-12-04_snow-maps-plot.R.

# The snow maps for Andria (tools/plotting/plot_snow_weights.R; Chris, 3 December 2026). A plotting tool only:
# no pipeline script runs. Its inputs (data/mod10cm/, data/albedo_modis_cells.csv) are not frozen inputs, so
# they are not linked into the verification worktree and the tool cannot run there; the check is that it
# parses. It was run by hand in its worktree on 3 December to make the maps sent to Chris.
list(
  name    = 'snow-maps-plot-2',
  commit  = '4d3f3d42850bb65e7542dfd7b26fe3176f507d4e',
  config  = 'config.R',
  scripts = character(),
  checks  = list(c('-e', "invisible(parse('tools/plotting/plot_snow_weights.R'))")),
  rscript = 'tools/rscript.sh',
  env     = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
