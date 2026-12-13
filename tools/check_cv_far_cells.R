# Is protocol 2's model choice an artefact of spatial autocorrelation? Chris's reviewer concern of
# 3 December 2026: the choice is made on withheld cells under 250 km from the nearest training cell, the
# ones most likely to share errors with their training neighbours, and the 250 km cut is a judgement,
# never measured. This check reads protocol 2's saved withheld predictions and gives
# (approved 3 December, kept lean; docs/cc/2026-12-03_cv_autocorrelation_check_*.md and
# docs/cc/2026-11-26_cv_spatial_folds_decisions.md):
#   1. the score and the choice again on the cells under and over 100, 250 and 500 km from training.
#      Under 250 km is protocol 2's own score; over 250 km is the far-cell check of 26 November, with
#      where each model's margin comes from and how much of the past target lies at a fitted cell's own
#      place. Each side keeps protocol 2's groups, weights, eligibility and ten-block rule;
#   2. how far the withheld errors stay alike: their semivariogram by holdout and month, for the chosen
#      model and its twin without a location term, with spherical fits before and after detrending.
#      The raw and detrended curves show whether the fitted plateau is plausible. Training neighbours are
#      never removed, and the withheld cells lie wherever the cover tails happen to be.
#
#   Rscript tools/check_cv_far_cells.R <protocol-2 run dir> <output dir>

source('tools/cross_validate_albedo.R')   # sourced, its command-line block does not run

args = commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop('usage: Rscript tools/check_cv_far_cells.R <protocol-2 run dir> <output dir>')
run_dir = args[1]
out_dir = args[2]
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
paths = pipeline_paths(NULL, redirected_paths(run_dir))
holdouts = readRDS(cv_file(run_dir, 'holdouts.rds'))
check_inputs(holdouts, paths)
target = holdouts$target
hm = function(r) paste(r$holdout, r$month)
CUTOFFS_KM = c(100, CV_NEARBY_KM, 500)
BUFFER_KM = 590  # Chris, 11 December 2026: median of lin_cover_noloc's ranges
VARIOGRAM_MODELS = c('loc100_linear', 'lin_cover_noloc')   # protocol 2's choice and its twin without location

# cv_scoring_rows() with a cutoff and a side: 'under' at 250 km is protocol 2's own selection; a cell
# exactly at the cutoff is 'over', as in protocol 2.
side_rows = function(r, cutoff, side) {
  under = r$km < cutoff
  is.finite(r$km) & (if (side == 'under') under else !under) & r$group %in% target$group[target$weight > 0]
}

# The saved predictions, as stage_score() reads them (stale files are refused by their holdouts MD5).
f = holdouts$feasibility
fitted = f[f$feasible, ]
predictions = read_predictions(run_dir, cv_file(run_dir, sprintf('predictions_%s_%s.rds', fitted$holdout, fitted$month)))
ok = predictions$converged & is.finite(predictions$predicted)
ids = c('holdout', 'month', 'x', 'y', 'own_direction', 'group', 'km', 'distance')
errors = wide_by_model(predictions, ids, ifelse(ok, (predictions$predicted - predictions$observed)^2, NA), CV_MODELS)
errors$block = cv_block(errors$x, errors$y)
# Eligibility as in protocol 2 (every fit converged), the same on every side: a side that loses a
# holdout-month must not revive a model that failed there.
eligible = vapply(CV_MODELS, function(m) all(ok[predictions$model == m]), TRUE)

# One side of one cutoff: the ten-block rule per holdout-month on this side's cells (only holdout-months
# fitted in protocol 2 can be scored), then protocol 2's score, 1,000 paired block resamples and choice.
score_side = function(cutoff, side) {
  v = holdouts$validation[side_rows(holdouts$validation, cutoff, side), ]
  blocks = vapply(hm(f), function(k) length(unique(cv_block(v$x, v$y)[hm(v) == k])), 0L)
  feasibility = data.frame(cutoff_km = cutoff, side = side, holdout = f$holdout, month = f$month,
                           scored_cells = as.vector(table(factor(hm(v), hm(f)))), blocks = blocks,
                           scored = f$feasible & blocks >= CV_MIN_BLOCKS)
  e = errors[side_rows(errors, cutoff, side) & hm(errors) %in% hm(f)[feasibility$scored], ]
  scored = cv_score(e, target, CV_MODELS, seed = SEEDS$resample)
  choice = cv_choose(scored, CV_COEFFICIENTS, eligible)
  scores = data.frame(cutoff_km = cutoff, side = side,
                      choice[, c('model', 'score', 'rmse', 'difference', 'se_difference', 'coefficients', 'eligible', 'comparable', 'chosen')],
                      represented = scored$represented, direction_months = sum(feasibility$scored), rows = nrow(e),
                      cells = nrow(unique(e[, c('x', 'y')])), blocks = length(unique(e$block)),
                      resamples_missing_a_group = scored$resamples_missing_a_group)
  list(scores = scores, feasibility = feasibility, errors = e)
}
sides = expand.grid(side = c('under', 'over'), cutoff_km = CUTOFFS_KM, stringsAsFactors = FALSE)
results = Map(score_side, sides$cutoff_km, sides$side)
distance_scores = do.call(rbind, lapply(results, `[[`, 'scores'))
distance_feasibility = do.call(rbind, lapply(results, `[[`, 'feasibility'))

# Each model's margin over the far leader (250 km or more) is a sum over rows: a row's weight is its
# group's target weight shared among the group's rows (as in cv_score), times the difference of squared errors.
far = results[[which(sides$cutoff_km == CV_NEARBY_KM & sides$side == 'over')]]
e = far$errors
leader = far$scores$model[far$scores$eligible & far$scores$difference %in% 0][1]
w = target$weight[match(e$group, target$group)] / ave(rep(1, nrow(e)), e$group, FUN = length)
contribution = (as.matrix(e[, CV_MODELS]) - e[[leader]]) * w / sum(w)
margin_share = function(part) {
  s = rowsum(contribution, part)
  out = data.frame(part = rownames(s), model = rep(colnames(s), each = nrow(s)), margin_part = c(s),
                   share_of_margin = c(sweep(s, 2, colSums(s), '/')))
  out = out[out$model != leader, ]
  out[order(out$model, -abs(out$share_of_margin)), ]
}
block_name = function(x, y) sprintf('lon %d to %d, lat %d to %d (%s)', 5 * floor(x / 5), 5 * floor(x / 5) + 5,
                                    5 * floor(y / 5), 5 * floor(y / 5) + 5, region_of(5 * floor(x / 5) + 2.5, 5 * floor(y / 5) + 2.5))
far_by_direction = margin_share(e$own_direction)
far_by_block = margin_share(block_name(e$x, e$y))

# The past target as protocol 2 builds it (stage_holdouts()), per cell: outside-hull mixes, each with
# its target weight, and whether its cell is a full-data calibration cell of that month (0 km).
a = holdouts$analysis
cal = readRDS(path_file(paths, 'calibration_table'))
past = cv_target_weights(readRDS(path_file(paths, 'lct_paleo')), readRDS(path_file(paths, 'albedo_differences')),
                         a$ages, length(a$months), a$domain$lat_min, a$domain$lat_max)
hindcast = do.call(rbind, lapply(a$months, function(m) {
  fitted_cells = cal[complete_rows(cal, m), ]
  hull = training_hull(fitted_cells)
  data.frame(month = m, weight = past$weight, angle = departure_angle(past, hull),
             at_place = paste(past$x, past$y) %in% paste(fitted_cells$x, fitted_cells$y))
}))
hindcast = hindcast[!is.na(hindcast$angle), ]
hindcast$direction = nearest_direction(hindcast$angle, holdouts$directions)
far_at_place = aggregate(cbind(target_weight = weight, at_fitted_place = weight * at_place) ~ month + direction, hindcast, sum)
far_at_place$share = far_at_place$at_fitted_place / far_at_place$target_weight

# Semivariogram of the two models' signed errors on the same rows: positive target, every distance from
# training, both predictions usable.
signed = wide_by_model(predictions, ids, ifelse(ok, predictions$predicted - predictions$observed, NA), CV_MODELS)
common = signed[signed$group %in% target$group[target$weight > 0] & stats::complete.cases(signed[, VARIOGRAM_MODELS]), ]
semivariogram = do.call(rbind, lapply(VARIOGRAM_MODELS, function(m) {
  raw = common[[m]]
  detrended = ave(seq_along(raw), hm(common), FUN = function(i) cv_detrend(common[i, ], raw[i]))
  rbind(data.frame(model = m, errors = 'raw', cv_semivariogram(common, raw)),
        data.frame(model = m, errors = 'detrended', cv_semivariogram(common, detrended)))
}))
series = split(semivariogram, semivariogram[, c('errors', 'model', 'holdout', 'month')], drop = TRUE)
fits = do.call(rbind, lapply(series, function(s)
  data.frame(s[1, c('errors', 'model', 'month', 'holdout', 'cells')], pairs_all = sum(s$pairs), max_km = s$max_km[1],
             cv_fit_range(s))))
semivariogram_ranges = subset(fits, errors == 'detrended', select = -errors)
semivariogram_ranges$correlation_at_buffer = with(semivariogram_ranges,
  cv_spherical_correlation(BUFFER_KM, range_km, nugget, partial_sill))

# Match the raw and detrended panel scales to show how much the plane changes the errors.
colours = setNames(c('#0072B2', '#D55E00'), VARIOGRAM_MODELS)
draw_semivariograms = function() {
  graphics::par(mfrow = c(12, 6), mar = c(2, 2.5, 1.5, 0.5), oma = c(3, 2, 3, 0), mgp = c(1.4, 0.4, 0), tcl = -0.2, cex = 0.6)
  for (kind in c('raw', 'detrended')) for (k in hm(f)) {
    s = semivariogram[hm(semivariogram) == k & is.finite(semivariogram$km_to), ]
    fitted = fits[hm(fits) == k & !is.na(fits$range_km), ]
    ylim = range(0, s$semivariance, s$variance, fitted$nugget + fitted$partial_sill, na.rm = TRUE)
    graphics::plot(NA, xlim = c(0, 2000), ylim = ylim, xlab = '', ylab = '', main = paste(k, kind))
    for (m in VARIOGRAM_MODELS) {
      r = s[s$model == m & s$errors == kind, ]
      colour = colours[[m]]
      graphics::lines(r$km_mean, r$semivariance, type = 'o', pch = 16, cex = 0.5, col = colour)
      graphics::abline(h = r$variance[1], lty = 2, col = colour)
      a = fitted[fitted$model == m & fitted$errors == kind, ]
      if (nrow(a)) {
        km = seq(min(r$km_mean, na.rm = TRUE), max(r$km_mean, na.rm = TRUE), length.out = 200)
        graphics::lines(km, a$nugget + a$partial_sill * cv_spherical(km, a$range_km), lwd = 2, col = colour)
        graphics::rug(a$range_km, ticksize = 0.08, lwd = 2, col = colour)
      }
    }
    graphics::abline(v = CV_NEARBY_KM, lty = 3, col = 'grey40')
  }
  graphics::mtext('distance between withheld cells (km)', side = 1, outer = TRUE, line = 1)
  graphics::mtext('semivariance of the error (albedo squared)', side = 2, outer = TRUE, line = 0.5)
  graphics::mtext(paste0(VARIOGRAM_MODELS[1], ' (blue), ', VARIOGRAM_MODELS[2], ' (orange). ',
                        'Thick lines: spherical fits. Coloured ticks: ranges. Dashed: sample variance. Dotted: 250 km.'), side = 3, outer = TRUE, line = 1)
}
grDevices::pdf(file.path(out_dir, 'semivariogram.pdf'), width = 14, height = 24)
draw_semivariograms()
invisible(grDevices::dev.off())
grDevices::png(file.path(out_dir, 'semivariogram.png'), width = 14, height = 24, units = 'in', res = 120)
draw_semivariograms()
invisible(grDevices::dev.off())

for (name in c('distance_scores', 'distance_feasibility', 'far_by_direction', 'far_by_block', 'far_at_place',
               'semivariogram', 'semivariogram_ranges'))
  utils::write.csv(get(name), file.path(out_dir, paste0(name, '.csv')), row.names = FALSE)

cat('Score and choice on each side of each cutoff (no choice: no eligible model or unsupported uncertainty):\n')
by_side = distance_scores[!duplicated(distance_scores[, c('cutoff_km', 'side')]),
                          c('cutoff_km', 'side', 'represented', 'direction_months', 'rows', 'cells', 'blocks', 'resamples_missing_a_group')]
chosen = distance_scores[distance_scores$chosen, ]
by_side$chosen = chosen$model[match(paste(by_side$cutoff_km, by_side$side), paste(chosen$cutoff_km, chosen$side))]
print(by_side, row.names = FALSE, digits = 3)
cat('Far (250 km or more) leader:', leader, '\n')
cat('\nShare of the past (outside-range) target at a fitted cell\'s own place, by month and overall:\n')
by_month = aggregate(cbind(target_weight, at_fitted_place) ~ month, far_at_place, sum)
print(transform(by_month, share = at_fitted_place / target_weight), row.names = FALSE, digits = 3)
cat(sprintf('Overall: %.4f\n', sum(far_at_place$at_fitted_place) / sum(far_at_place$target_weight)))
cat('\nEvery fitted range is kept, including curves that rise and then fall at long distances, since no published method blanks curves by eye.\n',
    'Detrended range quartiles (km) exclude the rows without a range listed below.\n', sep = '')
by_model = with(semivariogram_ranges, split(range_km, model))
print(t(sapply(by_model, function(km) stats::quantile(km[is.finite(km)], c(.25, .5, .75), type = 7))))
print(subset(semivariogram_ranges, !is.finite(range_km), select = c(model, month, holdout, reason)), row.names = FALSE)
