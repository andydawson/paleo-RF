# Verification nocover-cv-score: PASS

- verdict: **PASS**
- commit: c68a918e6bb444938ff2fea2a9c5f666ffd10597
- spec: `docs/cc/verification/2026-12-27_nocover-cv-score.R`
- started 2026-12-27 12:53:05 UTC, finished 2026-12-27 12:53:52 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/c68a918` at c68a918e6bb444938ff2fea2a9c5f666ffd10597; 0 frozen inputs linked from the main checkout
- run folder `.rundirs/nocover-cv-score`; configuration `.rundirs/nocover-cv-score/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tools/cv_cover_value.R score /home/expert/Documents/contracting/Andria/paleo-RF-verify/3f3530c/.rundirs/nadi1-cv-holdouts`: exit status 0
- `-e 
d = file.path('/home/expert/Documents/contracting/Andria/paleo-RF-verify/3f3530c/.rundirs/nadi1-cv-holdouts', 'output', 'cross_validation_v2')
new = read.csv(file.path(d, 'cover_value', 'cover_value_scores.csv')); old = read.csv(file.path(d, 'scores.csv'))
b = new[new$model %in% c('loc12_linear', 'loc100_linear'), ]
stopifnot(isTRUE(all.equal(b$score, old$score[match(b$model, old$model)], tolerance = 1e-12)))
print(new, row.names = FALSE, digits = 4)`: exit status 0
- `tools/cv_cover_value.R score /home/expert/Documents/contracting/Andria/paleo-RF-verify/f72e29a/.rundirs/nadi1-cv-buffered-prepare/buffer-590`: exit status 0
- `-e 
d = file.path('/home/expert/Documents/contracting/Andria/paleo-RF-verify/f72e29a/.rundirs/nadi1-cv-buffered-prepare/buffer-590', 'output', 'cross_validation_v2')
new = read.csv(file.path(d, 'cover_value', 'cover_value_scores.csv')); old = read.csv(file.path(d, 'scores.csv'))
b = new[new$model %in% c('loc12_linear', 'loc100_linear'), ]
stopifnot(isTRUE(all.equal(b$score, old$score[match(b$model, old$model)], tolerance = 1e-12)))
print(new, row.names = FALSE, digits = 4)`: exit status 0
- `-e 
s = read.csv(file.path('/home/expert/Documents/contracting/Andria/paleo-RF-verify/3f3530c/.rundirs/nadi1-cv-holdouts', 'output', 'cross_validation_v2', 'cover_value', 'cover_value_scores.csv'))
r = s[s$model == 'loc12_linear', ]
stopifnot(abs(r$difference_vs_loc100_linear - 0.00284803345773929) < 1e-12, abs(r$se_difference_vs_loc100_linear - 0.000591146521864609) < 1e-12)`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0

## Failures

- none
