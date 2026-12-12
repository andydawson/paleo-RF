# Verification snow-mixing: PASS

- verdict: **PASS**
- commit: c0c8f1368f01f12487e288ada2b84a57dd3c63c3
- spec: `docs/cc/verification/2026-12-12_snow-mixing.R`
- started 2026-12-12 16:01:36 UTC, finished 2026-12-12 18:35:57 UTC
- worktree `/home/expert/Documents/contracting/Andria/paleo-RF-verify/c0c8f13` at c0c8f1368f01f12487e288ada2b84a57dd3c63c3; 261 frozen inputs linked from the main checkout
- run folder `.rundirs/snow-mixing`; configuration `.rundirs/snow-mixing/config_used.R` (from `config.R`); 0 files copied in
- runner `tools/rscript.sh` with THREADS=1 OPENBLAS_NUM_THREADS=1

## Scripts

- scripts/6_prediction_model.R: exit status 0, 9.3 min, run record `20261212T160152.355Z_2124770.md`, 38 outputs
- scripts/7_plot_preds.R: exit status 0, 77.6 min, run record `20261212T161112.275Z_2145111.md`, 4 outputs
- scripts/7a_alb_diff_full.R: exit status 0, 63.7 min, run record `20261212T172850.735Z_2325383.md`, 1 outputs
- scripts/8_radiative.R: exit status 0, 0.4 min, run record `20261212T183234.570Z_2463534.md`, 1 outputs
- scripts/9_forcing_barplot.R: exit status 0, 0.8 min, run record `20261212T183300.427Z_2464487.md`, 4 outputs
- scripts/10_forcing_breakdown.R: exit status 0, 0.3 min, run record `20261212T183347.645Z_2466215.md`, 1 outputs

## Anchors


## Checks

- `tests/test_snow_mixing.R`: exit status 0
- `tests/test_paths.R`: exit status 0
- `tests/test_config.R`: exit status 0
- `tests/test_hindcast_comparison.R`: exit status 0
- `-e 
source('R/hindcast_comparison.R')
dirs = commandArgs(TRUE)
records = lapply(dirs[1:3], function(dir) read_manifest(tail(list.files(file.path(dir, 'runs/6_prediction_model'), full.names = TRUE), 1)))
field = function(entries, name) vapply(entries, function(entry) entry[[name]], '')
product = function(i, id, month = NULL) path_file(list(root = dirs[i], tag = ALBEDO_TAG), id, month = month)
details = records[[3]]$details
used = unlist(details[startsWith(names(details), 'snow_sources_')], recursive = FALSE, use.names = FALSE)
used = setNames(field(used, 'md5'), field(used, 'path'))
stopifnot(length(used) == 44L)
for (i in 1:2) {
  cfg = file.path(dirs[i], 'config_used.R'); record = records[[i]]
  files = unlist(lapply(unlist(record$config$analysis$months), function(m)
    c(product(i, 'prediction_point_month', m), product(i, 'prediction_samples_month', m))))
  summary_file = product(i, 'prediction_summary')
  hashes = setNames(field(record$outputs, 'md5'), basename(field(record$outputs, 'path')))
  stopifnot(identical(unname(tools::md5sum(cfg)), record$config_md5),
            identical(config_record(source(cfg)$value)$analysis, record$config$analysis),
            identical(record$config$analysis$albedo$statistic[[1]], c('snow_free', 'snowy')[i]),
            identical(unname(used[files]), unname(hashes[basename(files)])),
            identical(tools::md5sum(c(files, summary_file)), setNames(hashes[basename(c(files, summary_file))], c(files, summary_file))))
}
weights = read.csv(product(3, 'snow_mod10cm_cells'))
summary = function(i) readRDS(product(i, 'prediction_summary'))
free = summary(1); snowy = summary(2); mixed = summary(3)
cell_month = function(rows) with(rows, paste(x, y, month))
hindcast_cells = unique(free[c('x', 'y')])
hindcast_cell_months = cell_month(merge(hindcast_cells, data.frame(month = MONTHS), by = NULL))
stopifnot(nrow(hindcast_cells) == 2870L, setequal(hindcast_cell_months, cell_month(weights)), !anyDuplicated(cell_month(weights)))
summer_weights = weights$month %in% c('jul', 'aug')
night_fill = is.na(weights$value) & weights$night
cat('MOD10CM cell-months:', sum(!summer_weights & !is.na(weights$value)), 'mixed,',
    sum(!summer_weights & night_fill), 'filled by night,', sum(!summer_weights & is.na(weights$value) & !night_fill),
    'dropped,', sum(summer_weights), 'snow-free in July/August\n')
weights$value[night_fill] = 1
w = weights$value[match(cell_month(free), cell_month(weights))]
expected = (1 - w) * free$alb_mean + w * snowy$alb_mean[match(row_key(free), row_key(snowy))]
summer = free$month %in% c('jul', 'aug')
expected[summer] = free$alb_mean[summer]
keep = !is.na(expected)
error = expected[keep] - mixed$alb_mean[match(row_key(free)[keep], row_key(mixed))]
stopifnot(nrow(mixed) == sum(keep), all(abs(error) < 1e-12))
cat('MOD10CM mean identity and input records match\n')
rm(free, snowy, mixed)

cfg = load_config(file.path(dirs[3], 'config_used.R'))
columns = paste0('rf_', cfg$analysis$forcing$report_kernels, '_', cfg$analysis$forcing$variant)
# Check the CSVs share their cells, months, slice pairs and finite forcing before comparing them.
pairs = lapply(3:4, function(i) readRDS(product(i, 'forcing'))[, c('x', 'y', 'year', 'month', 'area', columns)])
at = match(row_key(pairs[[1]]), row_key(pairs[[2]]))
stopifnot(!anyNA(at), !anyDuplicated(at), length(at) == nrow(pairs[[2]]),
          identical(as.numeric(pairs[[1]]$area), as.numeric(pairs[[2]]$area[at])))
for (column in columns) check_common_availability(cbind(pairs[[1]][[column]], pairs[[2]][[column]][at]), column)
headline = merge(read.csv(product(3, 'forcing_by_period')), read.csv(product(4, 'forcing_by_period')),
                 by = c('kernel', 'period'), suffixes = c('_mixed', '_baseline'), sort = FALSE)
cat('Forcing by period on common cells and months (W/m2)\n')
print(transform(headline, domain_difference = domain_mean_mixed - domain_mean_baseline,
                global_difference = global_equiv_mixed - global_equiv_baseline), row.names = FALSE)
rm(pairs)

cfg$analysis$months = 'jan'
cfg$analysis$prediction$snow_weights = 'retrieval_share'
dirs[5] = cfg$run$dir = file.path(dirs[3], 'retrieval-jan')
dir.create(cfg$run$dir)
retrieval_config = file.path(cfg$run$dir, 'config_used.R')
dput(cfg, file = retrieval_config)
status = system2('tools/rscript.sh', shQuote(c('scripts/6_prediction_model.R', '--config', retrieval_config)))
if (status != 0L) quit(save = 'no', status = status)
cells = read.csv(product(3, 'albedo_modis_cells'))
monthly = function(i, id) readRDS(product(i, id, 'jan'))
free = monthly(1, 'prediction_point_month'); snowy = monthly(2, 'prediction_point_month')
retrieval = monthly(5, 'prediction_point_month')
w = cells[[paste0(cfg$analysis$albedo$version, '_share_snowy')]][match(cell_month(transform(free, month = 'jan')), cell_month(cells))]
keep = !is.na(w)
keys = c('x', 'y', 'year')
stopifnot(any(!keep), identical(as.list(retrieval[keys]), as.list(free[keep, keys])),
          all(abs(retrieval$alb_mean - ((1 - w[keep]) * free$alb_mean[keep] + w[keep] * snowy$alb_mean[keep])) < 1e-12))
# Use a partially snowy cell-slice to check the saved summary against the paired source draws.
partial = which(w > 0 & w < 1)[1]
one = free[partial, keys]
at_cell_slice = function(table) subset(table, x == one$x & y == one$y & year == one$year)
draws = function(i) at_cell_slice(monthly(i, 'prediction_samples_month'))$value
weight = w[partial]
expected = (1 - weight) * draws(1) + weight * draws(2)
spread = at_cell_slice(monthly(5, 'prediction_summary_month'))
stopifnot(all(abs(unlist(spread[c('alb_sd', 'alb_lo', 'alb_mid', 'alb_hi')]) -
                  c(sd(expected), quantile(expected, c(.025, .5, .975), names = FALSE))) < 1e-12))
cat('January retrieval retains', sum(keep), 'of', nrow(free), 'cell-slices; weighted predictions and spread match\n')
 /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowy-full .rundirs/snow-mixing /home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb/.rundirs/full-run-dalton`: exit status 0
- `tools/compare_hemlock_snow.R .rundirs/snow-mixing/hemlock /home/expert/Documents/contracting/Andria/paleo-RF-verify/50649fb/.rundirs/full-run-dalton /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowy-full /home/expert/Documents/contracting/Andria/paleo-RF-verify/85057e2/.rundirs/loc100-snowfree-full .rundirs/snow-mixing --fill-missing`: exit status 0

## Failures

- none
