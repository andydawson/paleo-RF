# compare_hemlock_snow.R: the all-days, snowy, snow-free and optionally mixed runs over the hemlock
# decline, month by month, to compare modelled albedo change and vegetation forcing.
#
# WHY (Chris, 4 December 2026; design: docs/cc/2026-12-04_hemlock_snow_comparison_reconciliation_codex_gpt6astra.md).
# The three runs differ only in which days' albedo they were calibrated on (config_used.R,
# analysis$albedo$statistic) and so in their months: the snowy run has no July or August fits, and
# those months compare the all-days and snow-free runs rather than being left out. A diagnostic, not
# a pipeline step. Run it by hand from the repository root, after the three runs have finished:
#   Rscript tools/compare_hemlock_snow.R <output-dir> <all-days-run-dir> <snowy-run-dir> <snow-free-run-dir> [mixed-run-dir]
# The three calibration runs are named by their albedo statistic; the optional fourth is named mixed.
#
# WHAT COMES IN, from each run directory, by the fixed names of R/paths.R (nothing is written there)
#   config_used.R                                                  the run's settings
#   data/calibration_modern_lct_interp_bluesky.RDS                 script 2: today's cover and albedo
#   output/calibration/calibration_prediction_fit_<month>_bluesky.RDS   script 4: the fit the hindcast uses
#   output/prediction/paleo_interp_predict_gam_bluesky.RDS         script 6: the fitted albedo (predict())
#   output/prediction/paleo_interp_predict_gam_summary_bluesky.RDS script 6: the mean of the simulated
#       albedo, which the forcing is made from
#   output/forcing/RF_holocene_all_cases.RDS                       script 8: forcing, kernel, area and ice
#   The mixed run supplies settings, prediction tables and forcing only.
#
# WHAT GOES OUT, into <output-dir>
#   hemlock_by_month_and_run.csv  one row per month and run that has it: the northeast (80 to 66 W,
#                                 40 to 48 N) from 6 to 4.5 ka; the header lines (#) say what each column is
#   record.txt                    the code version, the runs, their settings and the MD5 sum of every file read
#
# SIGNS: a positive albedo change is BRIGHTER; a positive forcing is WARMING. A brighter surface gives
# a negative forcing, so the same change has opposite signs in the albedo and the forcing columns.
#
# THE ARITHMETIC
#   1. The hemlock interval is the three steps ending at 5500, 5000 and 4500 BP. A cell takes part in
#      a month if it has all three steps with a value in every run that has the month
#      (assign_forcing_periods(), period_cell_months()); every run's means of that
#      month then rest on the same cells and the same area.
#   2. Albedo change: the 4.5 ka albedo minus the 6 ka albedo, cell by cell, area-weighted; from the
#      fitted albedo and, beside it, from the pipeline's simulated mean.
#   3. Forcing: HadGEM3's vegetation part, summed over the three steps per cell, area-weighted. Once
#      as saved by script 8 (from the simulated albedo), once from the fitted albedo by the same
#      equation (vegetation_forcing()), with the saved kernel and ice fractions. The equation is
#      checked by reproducing every saved step from the saved simulated albedo, and the saved steps by
#      their sum: on ice-free cells they must add up to the change between the interval's ends.
#   4. summergreen_minus_evergreen: the fit's coefficient of summergreen minus that of evergreen, on
#      the logit scale, with its standard error. It is the whole domain's response to summergreen
#      replacing evergreen with open land fixed, not a northeast quantity.

source('R/forcing_periods.R')
source('R/hindcast_comparison.R')

library(dplyr)
library(mgcv)                       # predict() for the saved fits

args = commandArgs(trailingOnly = TRUE)
if (!length(args) %in% 4:5) {
  cat('usage: Rscript tools/compare_hemlock_snow.R <output-dir> <all-days-run-dir> <snowy-run-dir> <snow-free-run-dir> [mixed-run-dir]\n')
  quit(status = 2)
}
out_dir = args[1]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

runs = lapply(args[2:4], open_run, fill_missing = TRUE)
names(runs) = sapply(runs, function(run) run$cfg$analysis$albedo$statistic)
if (length(args) == 5) runs$mixed = open_run(args[5], fill_missing = TRUE)
shared_settings = function(run) {
  analysis = run$cfg$analysis
  analysis$albedo$statistic = NULL
  analysis$months = NULL
  analysis$prediction = NULL
  analysis
}
for (name in names(runs)[-1]) if (!identical(shared_settings(runs[[name]]), shared_settings(runs[[1]])))
  stop('run ', name, ' differs from ', names(runs)[1], ' in more than the albedo statistic, months and prediction settings (config_used.R, analysis)', call. = FALSE)
slices = runs[[1]]$cfg$analysis$ages

# Each run's northeast: the fitted and the simulated albedo at the four slices, script 8's steps of the
# interval, and per cell and month the saved forcing and the forcing from the fitted albedo, summed.
northeast_interval = function(rows) rows[separation_northeast(rows) & rows$year >= HEMLOCK_INTERVAL[1] & rows$year <= HEMLOCK_INTERVAL[2], ]
products = lapply(names(runs), function(name) {
  run = runs[[name]]
  point = northeast_interval(read_product(run, 'prediction_point'))
  simulated = northeast_interval(read_product(run, 'prediction_summary'))
  forcing = read_product(run, 'forcing')
  steps = forcing[separation_northeast(forcing), c('cell_id', 'x', 'y', 'year', 'month', 'area', 'ice_frac_young', 'ice_frac_old', 'rk_hadgem',
                                                    'alb_diff_veg_part', 'rf_hadgem_veg_part')]
  steps$area = as.numeric(steps$area)   # script 7a stores the area with its unit (m2)
  steps = assign_forcing_periods(steps, HEMLOCK_INTERVAL, slices)
  albedo_at = function(table, age) table$alb_mean[match(paste(steps$x, steps$y, age, steps$month), row_key(table))]
  forcing_from = function(table) vegetation_forcing(albedo_at(table, steps$year), albedo_at(table, steps$age_old), steps$ice_frac_old, steps$rk_hadgem)
  reproduced = forcing_from(simulated)
  if (!identical(is.na(reproduced), is.na(steps$rf_hadgem_veg_part)) || any(abs(reproduced - steps$rf_hadgem_veg_part) > 1e-9, na.rm = TRUE))
    stop('run ', run$dir, ': the saved vegetation forcing is not reproduced from the saved simulated albedo', call. = FALSE)
  # The kept steps must sum to the change between the interval's ends, where they telescope (no ice):
  # assign_forcing_periods() counts a cell complete against the steps the table has, so a table that
  # lacks a whole step everywhere would otherwise pass and sum two steps as if they were three.
  iced = paste(steps$cell_id, steps$month)[steps$ice_frac_young != 0 | steps$ice_frac_old != 0]
  ice_free = steps[!paste(steps$cell_id, steps$month) %in% iced, ]
  ends = ice_free[ice_free$year == HEMLOCK_INTERVAL[1], ]   # the youngest step's row stands for its cell-month
  ends$young = simulated$alb_mean[match(row_key(ends), row_key(simulated))]
  ends$old = simulated$alb_mean[match(row_key(transform(ends, year = HEMLOCK_INTERVAL[2])), row_key(simulated))]
  gap = step_sum_gap(data.frame(cell = ice_free$cell_id, month = ice_free$month, change = ice_free$alb_diff_veg_part),
                     data.frame(cell = ends$cell_id, month = ends$month, young = ends$young, old = ends$old))
  if (!isTRUE(gap <= 1e-9)) stop('run ', run$dir, ': the steps of the hemlock interval do not sum to the change between its ends', call. = FALSE)
  steps$rf_fitted = forcing_from(point)
  list(point = point, simulated = simulated,
       calibration = if (name != 'mixed') read_product(run, 'calibration_table'),
       saved = period_cell_months(steps, 'rf_hadgem_veg_part'), fitted = period_cell_months(steps, 'rf_fitted'),
       cell_xy = unique(steps[, c('cell_id', 'x', 'y')]))
})
names(products) = names(runs)

results = NULL
for (month in MONTHS) {
  # The runs whose months include this one (the snowy run has no July or August), and the cells with a
  # finite sum over the three steps in every one of them: one denominator for every run of the month.
  present = names(runs)[sapply(runs, function(run) month %in% run$cfg$analysis$months)]
  available = lapply(products[present], function(p) p$saved$cell_id[p$saved$month == month & is.finite(p$saved$value)])
  cells = Reduce(intersect, available)
  for (name in present) {
    p = products[[name]]
    xy = p$cell_xy[match(cells, p$cell_xy$cell_id), ]
    albedo_rows = function(table, age) match(paste(xy$x, xy$y, age, month), row_key(table))
    sums_of = function(sums) { sums = sums[sums$month == month, ]; sums[match(cells, sums$cell_id), ] }
    saved = sums_of(p$saved)
    contrast = contrast_se = NA_real_
    if (name != 'mixed') {
      fit = read_product(runs[[name]], 'calibration_prediction_fit', month = month)
      check_full_month_rows(fit, p$calibration, month)
      four_slices = unlist(lapply(c(6000, 5500, 5000, 4500), function(age) albedo_rows(p$point, age)))
      if (length(four_slices))
        check_saved_predictions(fit, p$point[four_slices, c('x', 'y', 'elev', 'OL', 'ET', 'ST')], p$point$alb_mean[four_slices],
                                sprintf('run %s, %s, 6 to 4.5 ka', name, month))
      b = coef(fit); V = vcov(fit)
      contrast = unname(b['ST'] - b['ET'])
      contrast_se = sqrt(V['ST', 'ST'] + V['ET', 'ET'] - 2 * V['ST', 'ET'])
      rm(fit)
    }
    change = function(table) table$alb_mean[albedo_rows(table, 4500)] - table$alb_mean[albedo_rows(table, 6000)]
    common_mean = function(value) if (length(cells)) area_mean(value, saved$area) else NA_real_
    row = data.frame(month = month, run = name, cells = length(cells), area_m2 = sum(saved$area),
      change_6_to_4.5ka = common_mean(change(p$point)),
      change_6_to_4.5ka_simulated = common_mean(change(p$simulated)),
      vegetation_forcing_simulated = common_mean(saved$value),
      vegetation_forcing_fitted = common_mean(sums_of(p$fitted)$value),
      summergreen_minus_evergreen = contrast, summergreen_minus_evergreen_se = contrast_se)
    if ('mixed' %in% names(runs)) row$available_cells = length(available[[name]])
    results = rbind(results, row)
  }
}

write_table(results, file.path(out_dir, 'hemlock_by_month_and_run.csv'), c(
  'The northeast (80 to 66 W, 40 to 48 N) over the hemlock decline, 6 to 4.5 ka (the steps ending at 5500, 5000 and 4500 BP), by month and run.',
  'SIGNS: a positive albedo change is BRIGHTER; a positive forcing is WARMING.',
  sprintf('Runs%s: %s. Each month has the runs whose months include it (the snowy run has no July or August).',
          if ('mixed' %in% names(runs)) '' else ', named by the days their albedo was calibrated on', paste(names(runs), collapse = ', ')),
  'cells, area_m2: the cells with all three steps in every run of that month, and their area; every run of a month uses the same cells.',
  'change_6_to_4.5ka: the 4.5 ka minus the 6 ka fitted albedo (predict(), no simulation), area-weighted; _simulated: the same from the pipeline\'s albedo (the mean of the simulated albedo).',
  'vegetation_forcing_simulated: script 8\'s HadGEM3 vegetation part (rf_hadgem_veg_part) summed over the three steps, area-weighted, in W/m2 over the region; vegetation_forcing_fitted: the same equation on the fitted albedo.',
  'summergreen_minus_evergreen (and _se): the fit\'s summergreen minus evergreen coefficient, logit scale: the whole domain\'s response to summergreen replacing evergreen with open land fixed, not a northeast quantity.',
  if ('mixed' %in% names(runs)) 'Mixed rows use the weighted point predictions in the fitted columns and have no fit coefficients. available_cells gives each run\'s count before taking the common cells.'))

write_record(file.path(out_dir, 'record.txt'), c('mgcv', 'dplyr'), c(
  sprintf('run %s: %s', names(runs), sapply(runs, function(run) run$dir)),
  sprintf('months of %s: %s', names(runs), sapply(runs, function(run) paste(run$cfg$analysis$months, collapse = ' '))),
  sprintf('hemlock interval: %s to %s BP; HadGEM3 kernel', HEMLOCK_INTERVAL[2], HEMLOCK_INTERVAL[1])))

options(width = 220)
print(results, row.names = FALSE, digits = 3)
cat('\nwritten to', out_dir, '\n')
