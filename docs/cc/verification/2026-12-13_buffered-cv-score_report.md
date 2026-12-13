# Verification buffered-cv-score: PASS

- verdict: **PASS**
- commit: bc15a9df1645802b3ae4fe55eb38ec7202764ce0
- spec: `docs/cc/verification/2026-12-12_buffered-cv-score.R`
- started 2026-12-13 06:52:44 UTC, finished 2026-12-13 06:53:27 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/bc15a9d` at bc15a9df1645802b3ae4fe55eb38ec7202764ce0; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/buffered-cv-score`; configuration `.rundirs/buffered-cv-score/config_used.R` (from `config.R`); 0 files copied in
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

## Failures

- none
