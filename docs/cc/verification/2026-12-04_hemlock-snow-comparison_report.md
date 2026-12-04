# Verification hemlock-snow-comparison: PASS

- verdict: **PASS**
- commit: 0a531b220d902b4998943a9034117232783bb835
- spec: `/home/expert/Documents/contracting/Andria/paleo-RF-wt/hemlock-compare/docs/cc/verification/2026-12-04_hemlock-snow-comparison.R`
- started 2026-12-04 18:17:41 UTC, finished 2026-12-04 18:21:47 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/0a531b2` at 0a531b220d902b4998943a9034117232783bb835; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/hemlock-snow-comparison`; configuration `.rundirs/hemlock-snow-comparison/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts


## Anchors


## Checks

- `tests/test_hindcast_comparison.R`: exit status 0
- `tools/compare_cv_hindcasts.R .rundirs/hemlock-snow-comparison/cv_comparison /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-holdouts/output/cross_validation_v2 /home/expert/Documents/contracting/Andria/paleo-RF-verify/f05628d/.rundirs/cv-mod8 /home/expert/Documents/contracting/Andria/paleo-RF-verify/1d31cfc/.rundirs/cv2-winner /home/expert/Documents/contracting/Andria/paleo-RF-verify/e82f399/.rundirs/cv-chosen --fill-missing`: exit status 0
- `-e 
baseline = '/home/expert/Documents/contracting/Andria/paleo-RF-verify/a182855/.rundirs/cv-hindcast-refactor-baseline/comparison'; out = '.rundirs/hemlock-snow-comparison/cv_comparison'
files = c('albedo_by_month_slice.csv', 'forcing_by_period.csv', 'northeast_by_month.csv', 'validation_and_tested_limits.csv',
          'geographic_support_by_month.csv', 'albedo_series.png', 'albedo_difference_maps.png', 'forcing_difference_maps.png',
          'northeast_cover_response_apr_may.png')
stopifnot(all(file.exists(file.path(baseline, files))), identical(unname(tools::md5sum(file.path(out, files))), unname(tools::md5sum(file.path(baseline, files)))))
version_line = function(lines) grepl('^(time|commit|branch|uncommitted changes):', lines)
before = readLines(file.path(baseline, 'record.txt')); after = readLines(file.path(out, 'record.txt'))
stopifnot(sum(version_line(before)) == 4, identical(before[!version_line(before)], after[!version_line(after)]))
cat('the refactored CV tool: tables and figures byte-identical, record identical apart from time and version\n')
`: exit status 0
- `tools/compare_hemlock_snow.R .rundirs/hemlock-snow-comparison/hemlock /home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb/.rundirs/full-run-dalton /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowy-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full`: exit status 0
- `-e 
read = function(file) read.csv(file, comment.char = '#')
h = read(file.path('.rundirs/hemlock-snow-comparison/hemlock', 'hemlock_by_month_and_run.csv'))
months = c('jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec')
stopifnot(nrow(h) == 34, identical(unique(h$month), months), !any(h$run == 'snowy' & h$month %in% c('jul', 'aug')),
          identical(as.vector(table(h$run)[c('all_days', 'snowy', 'snow_free')]), c(12L, 10L, 12L)),
          all(tapply(h$cells, h$month, function(v) length(unique(v)) == 1)), all(tapply(h$area_m2, h$month, function(v) length(unique(v)) == 1)),
          all(is.finite(as.matrix(h[, -(1:2)]))))
# The all-days rows against the CV tool's loc100_linear rows (northeast table; HadGEM3 vegetation part of 4.5 - 6 ka).
days = h[h$run == 'all_days', ]
cv = read(file.path('.rundirs/hemlock-snow-comparison/cv_comparison', 'northeast_by_month.csv')); cv = cv[cv$run == 'loc100_linear', ]; cv = cv[match(days$month, cv$month), ]
f = read(file.path('.rundirs/hemlock-snow-comparison/cv_comparison', 'forcing_by_period.csv'))
f = f[f$region == 'northeast' & f$kernel == 'hadgem' & f$run == 'loc100_linear' & f$period == '4.5 - 6 ka', ]; f = f[match(days$month, f$month), ]
stopifnot(all(cv$cells == days$cells), max(abs(cv$change_6_to_4.5ka - days$change_6_to_4.5ka)) < 1e-12,
          max(abs(cv$change_6_to_4.5ka_simulated - days$change_6_to_4.5ka_simulated)) < 1e-12,
          max(abs(f$vegetation_forcing - days$vegetation_forcing_simulated)) < 1e-12, all(f$area_m2 == days$area_m2))
cat('hemlock-snow-comparison: every table check passed\n')
`: exit status 0

## Failures

- none
