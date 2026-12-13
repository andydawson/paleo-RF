# Verification buffered-cv-merged: PASS

- verdict: **PASS**
- commit: 7cc91a524a56817cae922fcd0fd97777e6442c05
- spec: `docs/cc/verification/2026-12-13_buffered-cv-merged.R`
- started 2026-12-13 07:09:55 UTC, finished 2026-12-13 07:11:10 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/7cc91a5` at 7cc91a524a56817cae922fcd0fd97777e6442c05; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/buffered-cv-merged`; configuration `.rundirs/buffered-cv-merged/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tools/cross_validate_buffered.R score /home/expert/Documents/contracting/Andria/paleo-RF-verify/buffered-590-fits`: exit status 0
- `-e 
dir = file.path('/home/expert/Documents/contracting/Andria/paleo-RF-verify/buffered-590-fits', 'output', 'cross_validation_v2')
read = function(name) read.csv(file.path(dir, paste0(name, '.csv')))
feasibility = read('feasibility')
stopifnot(sum(feasibility$feasible) == 135L)
status = read('fit_status')
stopifnot(nrow(unique(status[c('holdout', 'month')])) == 135L)
cat('fits not converged:', sum(!status$converged), 'of', nrow(status), '\n')
print(status[!status$converged, ], row.names = FALSE)
print(read('comparison'), row.names = FALSE, digits = 4)
`: exit status 0
- `tests/test_cross_validation.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tests/test_cv_separation.R`: exit status 0
- `tests/test_snow_mixing.R`: exit status 0
- `tests/test_config.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_hindcast_comparison.R`: exit status 0
- `tests/test_check_merge_evidence.R`: exit status 0

## Failures

- none
