# snow_scale = 1 must change nothing (issue #32): script 6 with the MOD10CM weights reproduces today's mix of
# c0c8f13 (same sources, same seed), every prediction file identical as an R object.
verify = '/home/expert/Documents/contracting/Andria/paleo-RF-verify'
sources = file.path(verify, '85057e2/.rundirs', paste0('loc100-', c('snowfree', 'snowy'), '-full'))
modern = file.path(verify, 'c0c8f13/.rundirs/snow-mixing')
list(
  name     = 'snow-scale-1',
  commit   = '72d464edd2e95cdb8b6f3827a8e44e9efb75d5eb',
  config   = 'config.R',
  settings = list(analysis = list(draws = list(prediction = 100, seed = 1549466984), prediction = list(
    snow_weights = 'mod10cm', snow_free_run = sources[1], snowy_run = sources[2], snow_scale = 1))),
  scripts  = 'scripts/6_prediction_model.R',
  checks   = list(c('-e', "
dirs = file.path(commandArgs(TRUE), 'output/prediction')   # 1 today's mix (c0c8f13), 2 this run
files = list.files(dirs[1])
stopifnot(length(files) > 0, identical(sort(list.files(dirs[2])), sort(files)))
for (f in files) stopifnot(identical(readRDS(file.path(dirs[2], f)), readRDS(file.path(dirs[1], f))))
same_bytes = unname(tools::md5sum(file.path(dirs[1], files)) == tools::md5sum(file.path(dirs[2], files)))
cat(length(files), 'prediction files identical as R objects to c0c8f13; byte-identical:', sum(same_bytes), '\n')
", modern, '.rundirs/snow-scale-1')),
  rscript  = 'tools/rscript.sh',
  env      = c(THREADS = '1', OPENBLAS_NUM_THREADS = '1'))
