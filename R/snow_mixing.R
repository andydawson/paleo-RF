# Reduce the 0.05-degree MOD10CM granules to study cells and then average years.
mod10cm_weights = function(directory, cells) {
  granules = read.csv(file.path(directory, 'manifest.csv'))
  # July 2001 has two granules over the same days. A2001182 was processed later.
  granules = granules[!startsWith(granules$file, 'MOD10CM.A2001184.'), ]
  xy = unique(cells[, c('x', 'y')])
  # The grids share whole-degree edges, so each block of 20 x 20 is one study cell.
  edges = terra::ext(min(xy$x) - 0.5, max(xy$x) + 0.5, min(xy$y) - 0.5, max(xy$y) + 0.5)
  cell_values = function(file, month) {
    snow = terra::crop(terra::rast(file.path(directory, file), subds = 'Snow_Cover_Monthly_CMG'), edges)
    # Keep the night flag before masking codes outside snow-cover percent (guide, Table 1).
    night = terra::aggregate(snow == 211, fact = 20, fun = 'max', na.rm = TRUE)
    snow[snow > 100] = NA
    snow = terra::aggregate(snow, fact = 20, fun = 'mean', na.rm = TRUE)
    data.frame(xy, month, percent = terra::extract(snow, as.matrix(xy))[[1]],
               night = terra::extract(night, as.matrix(xy))[[1]] == 1)
  }
  months = tolower(month.abb)[as.integer(substr(granules$start, 6, 7))]
  by_year = dplyr::bind_rows(Map(cell_values, granules$file, months))
  by_month = dplyr::group_by(by_year, x, y, month)
  dplyr::summarise(by_month,
    value = if (all(is.na(percent))) NA_real_ else mean(percent, na.rm = TRUE) / 100,
    night = any(night, na.rm = TRUE), .groups = 'drop')
}

mix_snow_predictions = function(snow_free_run, snowy_run, weights, month, retrieval_column = NULL, snow_scale = 1) {
  read_month = function(directory) {
    files = lapply(c('prediction_point_month', 'prediction_samples_month'), function(id) {
      path = file.path(directory, path_file(list(tag = ALBEDO_TAG), id, month = month))
      list(path = path, md5 = unname(tools::md5sum(path)))
    })
    list(points = readRDS(files[[1]]$path), samples = readRDS(files[[2]]$path), files = files)
  }
  free = read_month(snow_free_run)
  if (month %in% c('jul', 'aug')) return(free)
  snowy = read_month(snowy_run)

  if (is.null(retrieval_column)) {
    cells = weights[weights$month == month, ]
    # A snow level other than today's (issue #32); scaled before the night fill, so polar night stays at 1.
    cells$value = pmin(1, snow_scale * cells$value)
    cells$value[is.na(cells$value) & cells$night %in% TRUE] = 1
  } else {
    cells = unique(weights[c('x', 'y')])
    cells$value = column_by_month(weights, cells, retrieval_column)[[month]]
  }

  # Saved draws must refer to the same cells, slices and iter in the same order.
  mix_product = function(free, snowy, response, keys) {
    if (!identical(free[keys], snowy[keys]))
      stop('Snow-free and snowy prediction rows differ for ', month, ' (', response, ')', call. = FALSE)
    w = cells$value[match(paste(free$x, free$y), paste(cells$x, cells$y))]
    keep = !is.na(w)
    free[[response]] = (1 - w) * free[[response]] + w * snowy[[response]]
    free[keep, ]
  }
  keys = c('year', 'x', 'y', 'elev', 'ET', 'OL', 'ST')
  list(points = mix_product(free$points, snowy$points, 'alb_mean', keys),
       samples = mix_product(free$samples, snowy$samples, 'value', c(keys, 'iter')),
       files = c(free$files, snowy$files))
}
