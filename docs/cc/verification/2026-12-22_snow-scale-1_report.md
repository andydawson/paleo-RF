# Verification snow-scale-1: PASS

- verdict: **PASS**
- commit: 72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb
- spec: `docs/cc/verification/2026-12-22_snow-scale-1.R`
- started 2026-12-22 02:53:15 UTC, finished 2026-12-22 03:04:07 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/72d464e` at 72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/snow-scale-1`; configuration `.rundirs/snow-scale-1/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/6_prediction_model.R: exit status 0, 9.3 min, run record `20261222T025332.746Z_3237786.md`, 38 outputs

## Anchors


## Checks

- `-e 
dirs = file.path(commandArgs(TRUE), 'output/prediction')   # 1 today's mix (c0c8f13), 2 this run
files = list.files(dirs[1])
stopifnot(length(files) > 0, identical(sort(list.files(dirs[2])), sort(files)))
for (f in files) stopifnot(identical(readRDS(file.path(dirs[2], f)), readRDS(file.path(dirs[1], f))))
same_bytes = unname(tools::md5sum(file.path(dirs[1], files)) == tools::md5sum(file.path(dirs[2], files)))
cat(length(files), 'prediction files identical as R objects to c0c8f13; byte-identical:', sum(same_bytes), '
')
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/c0c8f13/.rundirs/snow-mixing .rundirs/snow-scale-1`: exit status 0

## Failures

- none
