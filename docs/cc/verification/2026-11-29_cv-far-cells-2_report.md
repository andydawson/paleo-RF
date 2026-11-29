# Verification cv-far-cells-2: FAIL

- verdict: **FAIL**
- commit: 8af92d126d8485cf5dd77ad6b81be55868518c25
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/cv-folds/docs/cc/verification/2026-11-29_cv-far-cells-2.R`
- started 2026-11-29 09:38:39 UTC, finished 2026-11-29 09:39:50 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/8af92d1` at 8af92d126d8485cf5dd77ad6b81be55868518c25; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/cv-far-cells-2`; configuration `.rundirs/cv-far-cells-2/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_cross_validation.R`: exit status 0
- `tests/test_cross_validation_stages.R`: exit status 0
- `tools/check_cv_far_cells.R /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts .rundirs/cv-far-cells/far`: exit status 0
- `-e src = readLines('tools/check_cv_far_cells.R'); i = which(startsWith(src, 'far_rows = '))
stopifnot(length(i) == 1, grepl('r$km >= CV_NEARBY_KM', src[i], fixed = TRUE))
src[i] = sub('r$km >= CV_NEARBY_KM', 'r$km < CV_NEARBY_KM', src[i], fixed = TRUE); writeLines(src, '.rundirs/cv-far-cells/check_near_cells.R')`: exit status 0
- `.rundirs/cv-far-cells/check_near_cells.R /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts .rundirs/cv-far-cells/near`: exit status 0
- `-e 
suppressMessages(source('tools/cross_validate_albedo.R'))
run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; far = '.rundirs/cv-far-cells/far'; near = '.rundirs/cv-far-cells/near'
p2 = function(name) read.csv(cv_file(run, name)); out = function(dir, name) read.csv(file.path(dir, name))
h = readRDS(cv_file(run, 'holdouts.rds')); target = h$target; hm = function(r) paste(r$holdout, r$month)
s = out(far, 'far_scores.csv'); f = out(far, 'far_feasibility.csv'); at = out(far, 'far_at_place.csv')

# Every frozen validation row once per candidate, geometry unchanged: stage_score()'s own comparison,
# evaluated from its source so that no copy of it can drift.
holdouts = h; src = readLines('tools/cross_validate_albedo.R'); from = which(startsWith(src, '  frozen = holdouts$validation['))
to = from + which(src[-seq_len(from)] == '  }')[1]
predictions = read_predictions(run, cv_file(run, sprintf('predictions_%s_%s.rds', h$feasibility$holdout, h$feasibility$month)))
stopifnot(length(from) == 1, nrow(h$feasibility) == 36, length(unique(predictions$model)) == 15); eval(parse(text = src[from:to]))

# Reversed distance: protocol 2's scores.csv exactly.
r = out(near, 'far_scores.csv'); n = p2('scores.csv'); r = r[match(n$model, r$model), ]
stopifnot(identical(r$far_score, n$score), identical(r$eligible, n$eligible), identical(r$far_se_difference, n$se_difference), identical(r$far_chosen, n$chosen))

# Far score by another route: pooled far-band errors of by_distance_month.csv per group, with the
# frozen target weights (common rows with model 8, complete here, so valid for every eligible model).
d = p2('by_distance_month.csv'); d = d[d$region == 'all' & d$km_band %in% c('[250,500)', '[500,Inf)'), ]
d$group = paste(d$month, d$own_direction, d$cover_band); d = d[d$group %in% target$group[target$weight > 0], ]
g = aggregate(cbind(se = mse * cell_month_holdouts, n = cell_month_holdouts) ~ model + group, d, sum)
g$w = target$weight[match(g$group, target$group)]
route = sapply(split(g, g$model), function(x) sum(x$se / x$n * x$w) / sum(x$w))[s$model]
stopifnot(identical(is.finite(s$far_score), is.finite(s$nearby_score)),
          isTRUE(all.equal(unname(route[s$eligible]), s$far_score[s$eligible], tolerance = 1e-10)))

# The mask on the real rows: far plus nearby scored rows are the withheld rows in weighted groups, in
# every holdout-month; far counts match protocol 2's groups.csv; every holdout-month scored on ten blocks.
v = h$validation[h$validation$group %in% target$group[target$weight > 0], ]
groups = p2('groups.csv'); groups = groups[groups$weight > 0, ]
by_dm = tapply(groups$far_cells, paste(groups$direction, groups$month), sum)
stopifnot(nrow(f) == 36, all(f$far_scored_cells + f$nearby_scored_cells == as.vector(table(factor(hm(v), hm(f))))),
          all(f$far_scored_cells == by_dm[hm(f)]), sum(f$far_scored_cells) == 6940, all(f$scored), all(f$far_blocks >= CV_MIN_BLOCKS))

# Direction parts and block parts each sum to the margin over the leader, negative parts included.
leader = s$model[s$eligible & s$far_difference == 0]; e = s[s$eligible & s$model != leader, ]
for (name in c('far_by_direction.csv', 'far_by_block.csv')) {
  parts = tapply(out(far, name)$margin_part, out(far, name)$model, sum)[e$model]
  stopifnot(isTRUE(all.equal(unname(parts), e$far_difference, tolerance = 1e-10)))
}

# At-place table: its denominators are the frozen target's sums by month and direction; shares in [0, 1].
sums = aggregate(weight ~ month + direction, target, sum); at = at[match(paste(sums$month, sums$direction), paste(at$month, at$direction)), ]
stopifnot(nrow(at) == 36, isTRUE(all.equal(at$target_weight, sums$weight, tolerance = 1e-12)), all(at$share >= 0 & at$share <= 1))
# One numerator by hand, membership by distance (under 1 km) rather than the script's matching of
# coordinates: December, direction d1, where the share is far from 1.
paths = pipeline_paths(NULL, redirected_paths(run)); a = h$analysis; cal = readRDS(path_file(paths, 'calibration_table'))
past = cv_target_weights(readRDS(path_file(paths, 'lct_paleo')), readRDS(path_file(paths, 'albedo_differences')),
                         a$ages, length(a$months), a$domain$lat_min, a$domain$lat_max)
fc = cal[complete_rows(cal, 'dec'), ]; angle = departure_angle(past, training_hull(fc)); k = which(!is.na(angle))
k = k[nearest_direction(angle[k], h$directions) == 'd1']
hand = sum(past$weight[k][nearest_km(past$x[k], past$y[k], fc$x, fc$y) < 1])
stopifnot(isTRUE(all.equal(hand, at$at_fitted_place[at$month == 'dec' & at$direction == 'd1'], tolerance = 1e-12)))

# Pinned results of 26 November (far score confirmed to 15 digits from by_distance_month.csv).
stopifnot(identical(leader, 'loc100_linear'), identical(s$model[s$far_chosen], 'loc100_linear'),
          abs(s$far_score[s$model == leader] / 0.00346038066 - 1) < 1e-8,
          round(sum(at$at_fitted_place) / sum(at$target_weight), 6) == 0.938791)
cat('cv-far-cells: every check passed\n')
`: exit status 1

## Failures

- check failed: -e 
suppressMessages(source('tools/cross_validate_albedo.R'))
run = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts'; far = '.rundirs/cv-far-cells/far'; near = '.rundirs/cv-far-cells/near'
p2 = function(name) read.csv(cv_file(run, name)); out = function(dir, name) read.csv(file.path(dir, name))
h = readRDS(cv_file(run, 'holdouts.rds')); target = h$target; hm = function(r) paste(r$holdout, r$month)
s = out(far, 'far_scores.csv'); f = out(far, 'far_feasibility.csv'); at = out(far, 'far_at_place.csv')

# Every frozen validation row once per candidate, geometry unchanged: stage_score()'s own comparison,
# evaluated from its source so that no copy of it can drift.
holdouts = h; src = readLines('tools/cross_validate_albedo.R'); from = which(startsWith(src, '  frozen = holdouts$validation['))
to = from + which(src[-seq_len(from)] == '  }')[1]
predictions = read_predictions(run, cv_file(run, sprintf('predictions_%s_%s.rds', h$feasibility$holdout, h$feasibility$month)))
stopifnot(length(from) == 1, nrow(h$feasibility) == 36, length(unique(predictions$model)) == 15); eval(parse(text = src[from:to]))

# Reversed distance: protocol 2's scores.csv exactly.
r = out(near, 'far_scores.csv'); n = p2('scores.csv'); r = r[match(n$model, r$model), ]
stopifnot(identical(r$far_score, n$score), identical(r$eligible, n$eligible), identical(r$far_se_difference, n$se_difference), identical(r$far_chosen, n$chosen))

# Far score by another route: pooled far-band errors of by_distance_month.csv per group, with the
# frozen target weights (common rows with model 8, complete here, so valid for every eligible model).
d = p2('by_distance_month.csv'); d = d[d$region == 'all' & d$km_band %in% c('[250,500)', '[500,Inf)'), ]
d$group = paste(d$month, d$own_direction, d$cover_band); d = d[d$group %in% target$group[target$weight > 0], ]
g = aggregate(cbind(se = mse * cell_month_holdouts, n = cell_month_holdouts) ~ model + group, d, sum)
g$w = target$weight[match(g$group, target$group)]
route = sapply(split(g, g$model), function(x) sum(x$se / x$n * x$w) / sum(x$w))[s$model]
stopifnot(identical(is.finite(s$far_score), is.finite(s$nearby_score)),
          isTRUE(all.equal(unname(route[s$eligible]), s$far_score[s$eligible], tolerance = 1e-10)))

# The mask on the real rows: far plus nearby scored rows are the withheld rows in weighted groups, in
# every holdout-month; far counts match protocol 2's groups.csv; every holdout-month scored on ten blocks.
v = h$validation[h$validation$group %in% target$group[target$weight > 0], ]
groups = p2('groups.csv'); groups = groups[groups$weight > 0, ]
by_dm = tapply(groups$far_cells, paste(groups$direction, groups$month), sum)
stopifnot(nrow(f) == 36, all(f$far_scored_cells + f$nearby_scored_cells == as.vector(table(factor(hm(v), hm(f))))),
          all(f$far_scored_cells == by_dm[hm(f)]), sum(f$far_scored_cells) == 6940, all(f$scored), all(f$far_blocks >= CV_MIN_BLOCKS))

# Direction parts and block parts each sum to the margin over the leader, negative parts included.
leader = s$model[s$eligible & s$far_difference == 0]; e = s[s$eligible & s$model != leader, ]
for (name in c('far_by_direction.csv', 'far_by_block.csv')) {
  parts = tapply(out(far, name)$margin_part, out(far, name)$model, sum)[e$model]
  stopifnot(isTRUE(all.equal(unname(parts), e$far_difference, tolerance = 1e-10)))
}

# At-place table: its denominators are the frozen target's sums by month and direction; shares in [0, 1].
sums = aggregate(weight ~ month + direction, target, sum); at = at[match(paste(sums$month, sums$direction), paste(at$month, at$direction)), ]
stopifnot(nrow(at) == 36, isTRUE(all.equal(at$target_weight, sums$weight, tolerance = 1e-12)), all(at$share >= 0 & at$share <= 1))
# One numerator by hand, membership by distance (under 1 km) rather than the script's matching of
# coordinates: December, direction d1, where the share is far from 1.
paths = pipeline_paths(NULL, redirected_paths(run)); a = h$analysis; cal = readRDS(path_file(paths, 'calibration_table'))
past = cv_target_weights(readRDS(path_file(paths, 'lct_paleo')), readRDS(path_file(paths, 'albedo_differences')),
                         a$ages, length(a$months), a$domain$lat_min, a$domain$lat_max)
fc = cal[complete_rows(cal, 'dec'), ]; angle = departure_angle(past, training_hull(fc)); k = which(!is.na(angle))
k = k[nearest_direction(angle[k], h$directions) == 'd1']
hand = sum(past$weight[k][nearest_km(past$x[k], past$y[k], fc$x, fc$y) < 1])
stopifnot(isTRUE(all.equal(hand, at$at_fitted_place[at$month == 'dec' & at$direction == 'd1'], tolerance = 1e-12)))

# Pinned results of 26 November (far score confirmed to 15 digits from by_distance_month.csv).
stopifnot(identical(leader, 'loc100_linear'), identical(s$model[s$far_chosen], 'loc100_linear'),
          abs(s$far_score[s$model == leader] / 0.00346038066 - 1) < 1e-8,
          round(sum(at$at_fitted_place) / sum(at$target_weight), 6) == 0.938791)
cat('cv-far-cells: every check passed\n')
 (log: /home/expert/Documents/contracting/Andria/paleo-RF-verify/8af92d1/.rundirs/cv-far-cells-2/checks.log)
