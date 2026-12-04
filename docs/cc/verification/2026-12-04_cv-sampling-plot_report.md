# Verification cv-sampling-plot: PASS

- verdict: **PASS**
- commit: 287df1dd3bf463dac404b3be91f144465e40020f
- spec: `../paleo-RF-wt/cv-diagram/docs/cc/verification/2026-12-04_cv-sampling-plot.R`
- started 2026-12-04 21:24:04 UTC, finished 2026-12-04 21:24:38 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/287df1d` at 287df1dd3bf463dac404b3be91f144465e40020f; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/cv-sampling-plot`; configuration `.rundirs/cv-sampling-plot/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tools/plotting/plot_cv_sampling.R`: exit status 0
- `-e stopifnot(file.exists(c('figures/diagnostics/cv_triangles.png', 'figures/diagnostics/cv_map.png')))`: exit status 0

## Failures

- none
