# Verification sensitivity-figure: PASS

- verdict: **PASS**
- commit: 24847b48a87c4be654fbbb215ae488b226b8e0e3
- spec: `docs/cc/verification/2026-12-22_sensitivity-figure.R`
- started 2026-12-22 21:16:46 UTC, finished 2026-12-22 21:17:20 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/24847b4` at 24847b48a87c4be654fbbb215ae488b226b8e0e3; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/sensitivity-figure`; configuration `.rundirs/sensitivity-figure/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tools/plotting/plot_forcing_sensitivity.R .rundirs/sensitivity-figure/figures`: exit status 0
- `-e stopifnot(file.exists(file.path('.rundirs/sensitivity-figure/figures', c('forcing_sensitivity.png', 'forcing_sensitivity.pdf'))))`: exit status 0

## Failures

- none
