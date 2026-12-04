# Verification cv-autocorr-check: FAIL

- verdict: **FAIL**
- commit: 7b3281503f103f2e7c30e3053866e93f3ae1e7bf
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-autocorr/docs/cc/verification/2026-12-03_cv-autocorr-check.R`
- started 2026-12-03 15:40:03 UTC, finished 2026-12-03 15:41:18 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/7b32815` at 7b3281503f103f2e7c30e3053866e93f3ae1e7bf; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/cv-autocorr-check`; configuration `.rundirs/cv-autocorr-check/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_cross_validation.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tools/check_cv_far_cells.R /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts .rundirs/cv-autocorr-check/out`: exit status 0
- `-e 
suppressMessages(source('tools/cross_validate_albedo.R'))
run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; far_29_nov = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far'; out = '.rundirs/cv-autocorr-check/out'
p2 = function(name) read.csv(cv_file(run, name)); o = function(name) read.csv(file.path(out, name))
h = readRDS(cv_file(run, 'holdouts.rds')); target = h$target
s = o('distance_scores.csv'); fz = o('distance_feasibility.csv')
side = function(cutoff, which) s[s$cutoff_km == cutoff & s$side == which, ]
stopifnot(nrow(s) == 6 * length(CV_MODELS), nrow(fz) == 6 * 36,
          all(tapply(s$eligible, s$model, function(e) length(unique(e)) == 1)))   # eligibility fixed across sides

# Under 250 km is protocol 2's own score: scores.csv exactly.
n = p2('scores.csv'); u = side(250, 'under'); u = u[match(n$model, u$model), ]
stopifnot(identical(u$score, n$score), identical(u$difference, n$difference), identical(u$se_difference, n$se_difference),
          identical(u$eligible, n$eligible), identical(u$chosen, n$chosen), all(u$represented == n$represented),
          all(u$resamples_missing_a_group == n$resamples_missing_a_group))
# Over 250 km is the far-cell check of 29 November: its far_scores.csv exactly; margin and at-place tables unchanged.
f = read.csv(file.path(far_29_nov, 'far_scores.csv')); v = side(250, 'over'); v = v[match(f$model, v$model), ]
stopifnot(identical(v$score, f$far_score), identical(v$difference, f$far_difference), identical(v$se_difference, f$far_se_difference),
          identical(v$chosen, f$far_chosen), all(v$represented == f$far_represented),
          all(v$resamples_missing_a_group == f$far_resamples_missing_a_group))
for (name in c('far_by_direction.csv', 'far_by_block.csv', 'far_at_place.csv'))
  stopifnot(isTRUE(all.equal(o(name), read.csv(file.path(far_29_nov, name)), tolerance = 0)))

# Every side by another route: pooled errors of by_distance_month.csv (bands at exactly 100, 250 and 500 km)
# per group, on the holdout-months the side scores, with the frozen target weights (common rows with
# model 8, complete here, so valid for every eligible model); represented weight from the same groups.
d = p2('by_distance_month.csv'); d = d[d$region == 'all', ]
d$group = paste(d$month, d$own_direction, d$cover_band); d = d[d$group %in% target$group[target$weight > 0], ]
lower_km = as.numeric(sub('^\\[([^,]*),.*', '\\1', d$km_band))
for (cutoff in c(100, 250, 500)) for (which in c('under', 'over')) {
  scored = fz[fz$cutoff_km == cutoff & fz$side == which & fz$scored, ]
  r = d[paste(d$holdout, d$month) %in% paste(scored$holdout, scored$month) & (lower_km < cutoff) == (which == 'under'), ]
  g = aggregate(cbind(se = mse * cell_month_holdouts, n = cell_month_holdouts) ~ model + group, r, sum)
  g$w = target$weight[match(g$group, target$group)]
  x = side(cutoff, which); route = sapply(split(g, g$model), function(m) sum(m$se / m$n * m$w) / sum(m$w))[x$model]
  groups = unique(g$group)
  stopifnot(isTRUE(all.equal(unname(route[x$eligible]), x$score[x$eligible], tolerance = 1e-10)),
            isTRUE(all.equal(sum(target$weight[target$group %in% groups]) / sum(target$weight), x$represented[1], tolerance = 1e-12)),
            x$direction_months[1] == nrow(scored), all(scored$blocks >= CV_MIN_BLOCKS))
}

# Pinned 500 km far side (Fable's and Astra's hand checks of 3 December): direction 1 in all twelve months
# only, 1,412 rows in 16 blocks, represented weight 0.446844598; MSEs 0.009414292 (loc100_linear) and
# 0.016269633 (lin_cover_noloc).
x = side(500, 'over'); sc = setNames(x$score, x$model)
stopifnot(x$direction_months[1] == 12, all(fz$holdout[fz$cutoff_km == 500 & fz$side == 'over' & fz$scored] == 'd1'),
          x$rows[1] == 1412, x$blocks[1] == 16, abs(x$represented[1] - 0.446844598) < 1e-9,
          abs(sc[['loc100_linear']] - 0.009414292) < 1e-9, abs(sc[['lin_cover_noloc']] - 0.016269633) < 1e-9)

# Semivariogram: every series pairs all its rows and only them (n(n - 1)/2 pairs, so none across
# holdouts or months), and its pair-weighted mean over the bins, the open bin included, is its variance.
sv = o('semivariogram.csv')
pairs = aggregate(cbind(pairs, weighted = pairs * ifelse(is.na(semivariance), 0, semivariance)) ~ model + holdout + month + variance, sv, sum)
predictions = read_predictions(run, cv_file(run, sprintf('predictions_%s_%s.rds', h$feasibility$holdout, h$feasibility$month)))
ok = predictions$converged & is.finite(predictions$predicted)
both = with(predictions[ok & predictions$model %in% c('loc100_linear', 'lin_cover_noloc') & predictions$group %in% target$group[target$weight > 0], ],
            table(paste(holdout, month, x, y)))
n_rows = table(sub(' [^ ]+ [^ ]+$', '', names(both)[both == 2]))
stopifnot(nrow(pairs) == 72, setequal(sv$model, c('loc100_linear', 'lin_cover_noloc')),
          all(pairs$pairs == (n_rows * (n_rows - 1) / 2)[paste(pairs$holdout, pairs$month)]),
          isTRUE(all.equal(pairs$weighted / pairs$pairs, pairs$variance, tolerance = 1e-10)))
cat('cv-autocorr-check: every check passed\n')
`: exit status 1

## Failures

- check failed: -e 
suppressMessages(source('tools/cross_validate_albedo.R'))
run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; far_29_nov = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/b140008/.rundirs/cv-far-cells-4/far'; out = '.rundirs/cv-autocorr-check/out'
p2 = function(name) read.csv(cv_file(run, name)); o = function(name) read.csv(file.path(out, name))
h = readRDS(cv_file(run, 'holdouts.rds')); target = h$target
s = o('distance_scores.csv'); fz = o('distance_feasibility.csv')
side = function(cutoff, which) s[s$cutoff_km == cutoff & s$side == which, ]
stopifnot(nrow(s) == 6 * length(CV_MODELS), nrow(fz) == 6 * 36,
          all(tapply(s$eligible, s$model, function(e) length(unique(e)) == 1)))   # eligibility fixed across sides

# Under 250 km is protocol 2's own score: scores.csv exactly.
n = p2('scores.csv'); u = side(250, 'under'); u = u[match(n$model, u$model), ]
stopifnot(identical(u$score, n$score), identical(u$difference, n$difference), identical(u$se_difference, n$se_difference),
          identical(u$eligible, n$eligible), identical(u$chosen, n$chosen), all(u$represented == n$represented),
          all(u$resamples_missing_a_group == n$resamples_missing_a_group))
# Over 250 km is the far-cell check of 29 November: its far_scores.csv exactly; margin and at-place tables unchanged.
f = read.csv(file.path(far_29_nov, 'far_scores.csv')); v = side(250, 'over'); v = v[match(f$model, v$model), ]
stopifnot(identical(v$score, f$far_score), identical(v$difference, f$far_difference), identical(v$se_difference, f$far_se_difference),
          identical(v$chosen, f$far_chosen), all(v$represented == f$far_represented),
          all(v$resamples_missing_a_group == f$far_resamples_missing_a_group))
for (name in c('far_by_direction.csv', 'far_by_block.csv', 'far_at_place.csv'))
  stopifnot(isTRUE(all.equal(o(name), read.csv(file.path(far_29_nov, name)), tolerance = 0)))

# Every side by another route: pooled errors of by_distance_month.csv (bands at exactly 100, 250 and 500 km)
# per group, on the holdout-months the side scores, with the frozen target weights (common rows with
# model 8, complete here, so valid for every eligible model); represented weight from the same groups.
d = p2('by_distance_month.csv'); d = d[d$region == 'all', ]
d$group = paste(d$month, d$own_direction, d$cover_band); d = d[d$group %in% target$group[target$weight > 0], ]
lower_km = as.numeric(sub('^\\[([^,]*),.*', '\\1', d$km_band))
for (cutoff in c(100, 250, 500)) for (which in c('under', 'over')) {
  scored = fz[fz$cutoff_km == cutoff & fz$side == which & fz$scored, ]
  r = d[paste(d$holdout, d$month) %in% paste(scored$holdout, scored$month) & (lower_km < cutoff) == (which == 'under'), ]
  g = aggregate(cbind(se = mse * cell_month_holdouts, n = cell_month_holdouts) ~ model + group, r, sum)
  g$w = target$weight[match(g$group, target$group)]
  x = side(cutoff, which); route = sapply(split(g, g$model), function(m) sum(m$se / m$n * m$w) / sum(m$w))[x$model]
  groups = unique(g$group)
  stopifnot(isTRUE(all.equal(unname(route[x$eligible]), x$score[x$eligible], tolerance = 1e-10)),
            isTRUE(all.equal(sum(target$weight[target$group %in% groups]) / sum(target$weight), x$represented[1], tolerance = 1e-12)),
            x$direction_months[1] == nrow(scored), all(scored$blocks >= CV_MIN_BLOCKS))
}

# Pinned 500 km far side (Fable's and Astra's hand checks of 3 December): direction 1 in all twelve months
# only, 1,412 rows in 16 blocks, represented weight 0.446844598; MSEs 0.009414292 (loc100_linear) and
# 0.016269633 (lin_cover_noloc).
x = side(500, 'over'); sc = setNames(x$score, x$model)
stopifnot(x$direction_months[1] == 12, all(fz$holdout[fz$cutoff_km == 500 & fz$side == 'over' & fz$scored] == 'd1'),
          x$rows[1] == 1412, x$blocks[1] == 16, abs(x$represented[1] - 0.446844598) < 1e-9,
          abs(sc[['loc100_linear']] - 0.009414292) < 1e-9, abs(sc[['lin_cover_noloc']] - 0.016269633) < 1e-9)

# Semivariogram: every series pairs all its rows and only them (n(n - 1)/2 pairs, so none across
# holdouts or months), and its pair-weighted mean over the bins, the open bin included, is its variance.
sv = o('semivariogram.csv')
pairs = aggregate(cbind(pairs, weighted = pairs * ifelse(is.na(semivariance), 0, semivariance)) ~ model + holdout + month + variance, sv, sum)
predictions = read_predictions(run, cv_file(run, sprintf('predictions_%s_%s.rds', h$feasibility$holdout, h$feasibility$month)))
ok = predictions$converged & is.finite(predictions$predicted)
both = with(predictions[ok & predictions$model %in% c('loc100_linear', 'lin_cover_noloc') & predictions$group %in% target$group[target$weight > 0], ],
            table(paste(holdout, month, x, y)))
n_rows = table(sub(' [^ ]+ [^ ]+$', '', names(both)[both == 2]))
stopifnot(nrow(pairs) == 72, setequal(sv$model, c('loc100_linear', 'lin_cover_noloc')),
          all(pairs$pairs == (n_rows * (n_rows - 1) / 2)[paste(pairs$holdout, pairs$month)]),
          isTRUE(all.equal(pairs$weighted / pairs$pairs, pairs$variance, tolerance = 1e-10)))
cat('cv-autocorr-check: every check passed\n')
 (log: /home/expert/Documents/contracting/Andria/paleo-RF-verify/7b32815/.rundirs/cv-autocorr-check/checks.log)
