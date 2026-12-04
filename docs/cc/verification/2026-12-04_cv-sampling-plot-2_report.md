# Verification cv-sampling-plot-2: PASS

- verdict: **PASS**
- commit: 85b9583c756517e1b8d23f256220ad5fd288e3cb
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-diagram/docs/cc/verification/2026-12-04_cv-sampling-plot-2.R`
- started 2026-12-04 21:26:31 UTC, finished 2026-12-04 21:27:06 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/85b9583` at 85b9583c756517e1b8d23f256220ad5fd288e3cb; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/cv-sampling-plot-2`; configuration `.rundirs/cv-sampling-plot-2/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tools/plotting/plot_cv_sampling.R`: exit status 0
- `-e stopifnot(file.exists(c('figures/diagnostics/cv_triangles.png', 'figures/diagnostics/cv_map.png')))`: exit status 0

## Failures

- none
