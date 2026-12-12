# Build the monthly MOD10CM weights once, from the repository root.
# Rscript tools/prepare_snow_weights.R
source('R/snow_mixing.R')
directory = 'data/mod10cm/061'
cells_file = 'data/elev_land_mean_cells.csv'
out = 'data/snow_mod10cm_cells.csv'
weights = mod10cm_weights(directory, read.csv(cells_file))
write.csv(weights, out, row.names = FALSE)
writeLines(c(
  paste('cell table:', out, 'written', format(Sys.time(), tz = 'UTC', usetz = TRUE)),
  'source: Hall and Riggs (2021), MODIS/Terra Snow Cover Monthly L3 Global 0.05Deg CMG, Version 61, NSIDC DAAC. doi:10.5067/MODIS/MOD10CM.061',
  'subset: available March 2000 to December 2009 granules, excluding the duplicate A2001184',
  'recipe: mean of valid 0-100 sub-cell values, then equal mean of available years, scaled to 0-1; night flags any code 211 (user guide, Table 1)',
  paste('granule manifest MD5:', tools::md5sum(file.path(directory, 'manifest.csv'))),
  paste('study cells:', cells_file, 'MD5:', tools::md5sum(cells_file)),
  paste('aggregation code MD5:', tools::md5sum('R/snow_mixing.R'))),
  'data/snow_mod10cm_cells_provenance.txt')
