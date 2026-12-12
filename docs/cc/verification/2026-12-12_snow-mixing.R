# Mix the saved loc100_linear predictions and run the forcing pipeline.
verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
sources = file.path(verify, '85057e2/.rundirs', paste0('loc100-', c('snowfree', 'snowy'), '-full'))
out = '.rundirs/snow-mixing'
checks = "
source('R/hindcast_comparison.R')
source('R/snow_mixing.R')
dirs = commandArgs(TRUE)
records = lapply(dirs, function(dir) read_manifest(tail(list.files(file.path(dir, 'runs/6_prediction_model'), full.names = TRUE), 1)))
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
weights$value[is.na(weights$value) & weights$night] = 1
summary = function(i) readRDS(product(i, 'prediction_summary'))
free = summary(1); snowy = summary(2); mixed = summary(3)
cell_month = function(rows) with(rows, paste(x, y, month))
w = weights$value[match(cell_month(free), cell_month(weights))]
expected = (1 - w) * free$alb_mean + w * snowy$alb_mean[match(row_key(free), row_key(snowy))]
summer = free$month %in% c('jul', 'aug')
expected[summer] = free$alb_mean[summer]
keep = !is.na(expected)
error = expected[keep] - mixed$alb_mean[match(row_key(free)[keep], row_key(mixed))]
stopifnot(nrow(mixed) == sum(keep), all(abs(error) < 1e-12))
rm(free, snowy, mixed)
cells = read.csv(product(3, 'albedo_modis_cells'))
retrieval = mix_snow_predictions(dirs[1], dirs[2], cells, 'jan', 'full_75_share_snowy')
free = readRDS(product(1, 'prediction_point_month', 'jan'))
eligible = subset(cells, month == 'jan' & !is.na(full_75_share_snowy))
keep = paste(free$x, free$y) %in% paste(eligible$x, eligible$y)
stopifnot(any(keep), any(!keep), identical(as.list(retrieval$points[, c('x', 'y', 'year')]), as.list(free[keep, c('x', 'y', 'year')])))
cat('MOD10CM mean identity and input records match; January retrieval retains', sum(keep), 'of', nrow(free), 'cell-slices\\n')
"
list(
  name     = 'snow-mixing',
  commit   = 'COMMIT',
  config   = 'config.R',
  settings = list(analysis = list(draws = list(seed = 1549466984), prediction = list(
    snow_weights = 'mod10cm', snow_free_run = sources[1], snowy_run = sources[2]))),
  scripts  = c('scripts/6_prediction_model.R', 'scripts/7_plot_preds.R', 'scripts/7a_alb_diff_full.R',
               'scripts/8_radiative.R', 'scripts/9_forcing_barplot.R', 'scripts/10_forcing_breakdown.R'),
  checks   = list('tests/test_snow_mixing.R', 'tests/test_paths.R', 'tests/test_config.R', 'tests/test_hindcast_comparison.R',
                  c('-e', checks, sources, out),
                  c('tools/compare_hemlock_snow.R', file.path(out, 'hemlock'),
                    file.path(verify, '50649fb/.rundirs/full-run-dalton'), sources[2], sources[1], out)),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
