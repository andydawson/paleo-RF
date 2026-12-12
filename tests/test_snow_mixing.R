source('R/config.R')
source('R/paths.R')
source('R/snow_mixing.R')

fixture = tempfile('snow_mixing_')
free = list(root = file.path(fixture, 'free'), tag = ALBEDO_TAG)
snowy = list(root = file.path(fixture, 'snowy'), tag = ALBEDO_TAG)
point = data.frame(x = rep(1:4, each = 2), y = 50, year = c(6000, 4500), elev = 100, ET = .2, OL = .3, ST = .5)
free_points = transform(point, alb_mean = c(.2, .3, .3, .2, .3, .2, .3, .2))
snowy_points = transform(point, alb_mean = c(.7, .5, .7, .6, .7, .6, .7, .6))
samples = function(d) transform(d[rep(seq_len(nrow(d)), 2), names(point)], iter = rep(1:2, each = nrow(d)),
                                value = rep(d$alb_mean, 2) + rep(c(-.05, .05), each = nrow(d)))
save_month = function(paths, month, points, draws = samples(points)) {
  file = path_file(paths, 'prediction_point_month', month)
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  saveRDS(points, file)
  saveRDS(draws, path_file(paths, 'prediction_samples_month', month))
}
for (month in c('jan', 'jul', 'aug')) save_month(free, month, free_points)
save_month(snowy, 'jan', snowy_points)
weights = data.frame(x = 1:4, y = 50, month = 'jan', value = c(.25, .5, NA, NA), night = c(FALSE, TRUE, TRUE, FALSE))
mix = function(w = weights, m = 'jan') mix_snow_predictions(free$root, snowy$root, w, m)
equal = function(a, b) isTRUE(all.equal(a, b))
for (month in c('jul', 'aug')) {
  summer = mix(NULL, month)
  stopifnot(identical(summer$points, free_points), identical(summer$samples, samples(free_points)), length(summer$files) == 2)
}
for (w in 0:1) {
  source_points = list(free_points, snowy_points)[[w + 1]]
  endpoint = mix(transform(weights, value = w))
  stopifnot(identical(endpoint$points, source_points), identical(endpoint$samples, samples(source_points)))
}
result = mix()
expected = c(.325, .350, .50, .40, .70, .60)
stopifnot(equal(result$points$alb_mean, expected), equal(rowMeans(matrix(result$samples$value, ncol = 2)), expected))
save_month(snowy, 'jan', snowy_points, samples(snowy_points)[c(2:16, 1), ])
stopifnot(grepl('prediction rows differ', tryCatch({ mix(); '' }, error = conditionMessage)))

# Give the years very different numbers of valid subcells to distinguish the two means.
raster = terra::rast(nrows = 20, ncols = 20, xmin = 0, xmax = 1, ymin = 0, ymax = 1)
files = c('first.tif', 'second.tif', 'MOD10CM.A2001184.duplicate.tif')
terra::writeRaster(terra::setValues(raster, c(0, rep(211, 399))), file.path(fixture, files[1]))
terra::writeRaster(terra::setValues(raster, 100), file.path(fixture, files[2]))
write.csv(data.frame(file = files, start = c('2000-07-01', '2001-07-01', '2001-07-03')),
          file.path(fixture, 'manifest.csv'), row.names = FALSE)
aggregated = mod10cm_weights(fixture, data.frame(x = .5, y = .5))
stopifnot(aggregated$month == 'jul', aggregated$value == .5, aggregated$night)
cat('test_snow_mixing: all tests passed\n')
