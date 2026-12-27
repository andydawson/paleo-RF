# Not a spec: shared by the 2026-12-27_nocover-cv-*.R specs (issue #36), which fit and score loc12_nocover and
# loc100_nocover (tools/cv_cover_value.R) on the finished NADI-1 nearby and 590 km buffered CVs (issue #34).
# Order: timing, then fit, then score.
verify   = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
commit   = 'c68a918e6bb444938ff2fea2a9c5f666ffd10597'   # no-cover-cv: the tool and test as reviewed
months   = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec')
nearby   = file.path(verify, '3f3530c/.rundirs/nadi1-cv-holdouts')
buffered = file.path(verify, 'f72e29a/.rundirs/nadi1-cv-buffered-prepare/buffer-590')
fit      = function(dir, split, months) c('tools/cv_cover_value.R', 'fit', dir, split, months)
# The score, then a check that the baselines' scores equal the finished CV's scores.csv (same rows, weights, seed).
score = function(dir) list(c('tools/cv_cover_value.R', 'score', dir), c('-e', sprintf("
d = file.path('%s', 'output', 'cross_validation_v2')
new = read.csv(file.path(d, 'cover_value', 'cover_value_scores.csv')); old = read.csv(file.path(d, 'scores.csv'))
b = new[new$model %%in%% c('loc12_linear', 'loc100_linear'), ]
stopifnot(isTRUE(all.equal(b$score, old$score[match(b$model, old$model)], tolerance = 1e-12)))
print(new, row.names = FALSE, digits = 4)", dir)))
# THREADS 1, as every earlier cross-validation job: each fit is one single-threaded mgcv fit.
spec = function(name, checks) list(name = name, commit = commit, config = 'config.R', settings = NULL, copy = NULL,
  scripts = character(), checks = checks, rscript = 'tools/rscript.sh', env = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
list(months = months, nearby = nearby, buffered = buffered, fit = fit, score = score, spec = spec)
