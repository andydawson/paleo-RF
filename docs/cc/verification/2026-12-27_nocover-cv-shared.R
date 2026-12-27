# Not a spec: the shared part of the 2026-12-27_nocover-cv-*.R specs (issue #36, DRAFTS, not yet run). They fit
# loc12_nocover and loc100_nocover (tools/cv_cover_value.R) on the splits of the finished NADI-1 cross-validations
# (issue #34): the nearby design in nadi1-cv-holdouts' folder and the buffered design at 590 km in
# nadi1-cv-buffered-prepare's. The new files go to output/cross_validation_v2/cover_value/ in each folder; the
# finished outputs are only read. Order: the timing job first (Chris sees its runtime), then the three fit jobs
# (any order, one core each), then the nearby score, then the buffered score.
verify   = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
commit   = 'c80a2e8ef71f84c415001a4ad1d058e56db755df'   # no-cover-cv: the tool as committed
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
