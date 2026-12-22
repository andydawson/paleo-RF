source('R/config.R')
source('R/paths.R')
source('R/snow_mixing.R')

fixture = tempfile('snow_mixing_')
free = list(root = file.path(fixture, 'free'), tag = ALBEDO_TAG)
snowy = list(root = file.path(fixture, 'snowy'), tag = ALBEDO_TAG)
point = data.frame(x = rep(1:4, each = 2), y = 50, year = c(6000, 4500), elev = 100, ET = .2, OL = .3, ST = .5)
free_points = transform(point, alb_mean = c(.2, .3, .3, .2, .3, .2, .3, .2))
snowy_points = transform(point, alb_mean = c(.7, .5, .7, .6, .7, .6, .7, .6))
samples = function(d, offsets) {
  iter = rep(seq_along(offsets), each = nrow(d))
  transform(d[rep(seq_len(nrow(d)), length(offsets)), names(point)],
            iter = iter, value = rep(d$alb_mean, length(offsets)) + offsets[iter])
}
free_draws = samples(free_points, c(-.06, -.02, .08))
snowy_draws = samples(snowy_points, c(.12, -.04, -.08))
save_month = function(paths, month, points, draws) {
  file = path_file(paths, 'prediction_point_month', month)
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  saveRDS(points, file)
  saveRDS(draws, path_file(paths, 'prediction_samples_month', month))
}
for (month in c('jan', 'jul', 'aug')) save_month(free, month, free_points, free_draws)
save_month(snowy, 'jan', snowy_points, snowy_draws)
weights = data.frame(x = 1:4, y = 50, month = 'jan', value = c(.25, .5, NA, NA), night = c(FALSE, TRUE, TRUE, FALSE))
mix = function(w = weights, m = 'jan', ...) mix_snow_predictions(free$root, snowy$root, w, m, ...)
equal = function(a, b) isTRUE(all.equal(a, b))
for (month in c('jul', 'aug')) {
  summer = mix(NULL, month)
  stopifnot(identical(summer$points, free_points), identical(summer$samples, free_draws), length(summer$files) == 2)
}
for (w in 0:1) {
  source_points = list(free_points, snowy_points)[[w + 1]]
  source_draws = list(free_draws, snowy_draws)[[w + 1]]
  endpoint = mix(transform(weights, value = w))
  stopifnot(identical(endpoint$points, source_points), identical(endpoint$samples, source_draws))
}
result = mix()
expected = c(.325, .350, .50, .40, .70, .60)
mixed_draws = matrix(result$samples$value, ncol = 3)
stopifnot(equal(result$points$alb_mean, expected), equal(rowMeans(mixed_draws), expected))
# The first cell-slice mixes to .310, .300 and .365 in draw order.
stopifnot(equal(sd(mixed_draws[1, ]), .035),
          equal(quantile(mixed_draws[1, ], c(.025, .5, .975), names = FALSE), c(.3005, .31, .36225)))
# Scaling by 3 caps the 0.5 weight at 1, keeps the night cell at 1 and still drops the missing one.
stopifnot(identical(mix(snow_scale = 3), mix(transform(weights, value = c(.75, 1, 1, NA)))))
# Scaling below 1 leaves the night cell at 1: the night fill comes after the scaling.
stopifnot(identical(mix(snow_scale = .75), mix(transform(weights, value = c(.1875, .375, 1, NA)))))
save_month(snowy, 'jan', snowy_points, snowy_draws[rev(seq_len(nrow(snowy_draws))), ])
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
