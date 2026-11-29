# Verification model-default-loc100: PASS

- verdict: **PASS**
- commit: 0e07ad3c3e81979adb0cc58d159f4d98226fb21c
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/questions/docs/cc/verification/2026-11-29_model-default-loc100.R`
- started 2026-11-29 11:49:28 UTC, finished 2026-11-29 11:50:03 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/0e07ad3` at 0e07ad3c3e81979adb0cc58d159f4d98226fb21c; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/model-default-loc100`; configuration `.rundirs/model-default-loc100/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_model_registry.R`: exit status 0
- `-e id = function(f) eval(parse(f))$analysis$calibration$model_id
stopifnot(identical(id('config.R'), 'loc100_linear'), identical(id('configs/legacy_config.R'), 'mod8'))`: exit status 0

## Failures

- none
