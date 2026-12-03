# plot_snow_weights.R: modern monthly snow maps of the study cells from two sources, for
# Andria (Chris, 2026-12-03): MOD10CM snow cover, and the share of albedo retrievals that
# MCD43A2 flags snowy. Design: docs/cc/2026-12-02_snow_plans_reconciliation_codex_gpt6astra.md
# (step 1). A diagnostic, not a pipeline step; run by hand from the repository root:
#   Rscript tools/plotting/plot_snow_weights.R [--config <file>]
#
# WHAT COMES IN
#   data/albedo_modis_cells.csv   the 1-degree study cells (x, y = centres) and, per cell and
#       month, <version>_share_snowy: the share of qualifying retrieval days flagged snowy,
#       years weighted equally (tools/prepare_bluesky_albedo.R); version from config.R
#   data/mod10cm/061/             MOD10CM v6.1 monthly 0.05-degree granules, Mar 2000-Dec 2009,
#       and their manifest.csv
#   data/map-data/geographic/pbs_ll.RDS   map boundaries
#
# WHAT GOES OUT  figures/diagnostics/snow_cover_mod10cm, snow_share_retrievals and
#   snow_mod10cm_minus_retrievals, each .pdf and .png; the log prints per month the cells
#   with a value and the median of each source.
#
# MOD10CM recipe (approved by Chris, 2026-12-03): values 0-100 are snow-cover percent; every
# other code (night, lake ice, inland water, ocean, cloud, fill) is missing. For each cell,
# year and month the plain mean of the valid 0.05-degree sub-cells (20 x 20 per cell), then
# the equal mean over the years with a value, converted to a 0-1 share.

source('R/run_manifest.R')
source('R/map_helpers.R')
run   = run_begin('plot_snow_weights')
cfg   = run$cfg
paths = run$paths

library(terra)
library(ggplot2)
library(dplyr)

MOD10CM_DIR = 'data/mod10cm/061'
MONTHS = tolower(month.abb)
version = cfg$analysis$albedo$version
cells = read_input(run, path_file(paths, 'albedo_modis_cells'), read.csv)
retrieval = data.frame(x = cells$x, y = cells$y, month = cells$month,
                       value = cells[[paste0(version, '_share_snowy')]])
xy = unique(cells[, c('x', 'y')])

# --- MOD10CM: 0.05-degree granules to the 1-degree cells, then the mean over years ----------
granules = read.csv(file.path(MOD10CM_DIR, 'manifest.csv'))
# July 2001 has two granules over the same days; A2001184 is dropped and A2001182, the later
# processed one (production 2020084 against 2020063), is used.
granules = granules[!startsWith(granules$file, 'MOD10CM.A2001184.'), ]
# The 1-degree cell edges lie on whole degrees, as do the 0.05-degree grid's, so cropping to
# the cells' outer edges and aggregating by 20 puts each cell's 400 sub-cells in one block.
edges = ext(min(xy$x) - 0.5, max(xy$x) + 0.5, min(xy$y) - 0.5, max(xy$y) + 0.5)
cell_means = function(file) {
  snow = crop(rast(file.path(MOD10CM_DIR, file), subds = 'Snow_Cover_Monthly_CMG'), edges)
  snow[snow > 100] = NA
  aggregate(snow, fact = 20, fun = 'mean', na.rm = TRUE)
}
per_granule = rast(lapply(granules$file, cell_means))
cat('MOD10CM cell grid: extent', as.vector(ext(per_granule)), '| resolution', res(per_granule), '\n')
by_year = data.frame(xy[rep(seq_len(nrow(xy)), nrow(granules)), ],
                     month = rep(MONTHS[as.integer(substr(granules$start, 6, 7))], each = nrow(xy)),
                     percent = as.vector(as.matrix(extract(per_granule, as.matrix(xy)))))
mod10cm = by_year %>% group_by(x, y, month) %>%
  summarise(value = if (all(is.na(percent))) NA_real_ else mean(percent, na.rm = TRUE) / 100, .groups = 'drop')
mod10cm = left_join(retrieval[, c('x', 'y', 'month')], mod10cm, by = c('x', 'y', 'month'))

# --- maps --------------------------------------------------------------------------------
window = cfg$presentation$map_windows$diagnostics
land = prepare_boundaries(read_input(run, path_file(paths, 'boundaries_ll')), window)
recipe = c(
  mod10cm   = 'MOD10CM v6.1 (Terra, 0.05 deg), Mar 2000-Dec 2009: snow-cover percent 0-100 kept, other codes (night, water, cloud, fill) missing; per 1-degree cell, year and month the mean of the valid 0.05-degree sub-cells, then the equal mean over the years with a value. July 2001: granule A2001182 only.',
  retrieval = sprintf("MCD43A2 snow flag: share of the qualifying '%s' albedo retrieval days of each land cell flagged snowy, each year's share weighted equally (tools/prepare_bluesky_albedo.R). Jan-Feb from 2001.", version),
  diff      = 'MOD10CM snow-cover share minus the share of albedo retrievals flagged snowy (MCD43A2), on cells where both have a value.')

snow_map = function(d, title, caption, fill_scale, missing_label) {
  n_missing = tapply(is.na(d$value), d$month, sum)
  d$panel = factor(d$month, MONTHS, sprintf('%s (%s: %d cells)', month.name, missing_label, n_missing[MONTHS]))
  ggplot(d) + geom_tile(aes(x, y, fill = value)) + facet_wrap(~panel, ncol = 4) +
    boundary_layers(land, window, colour = 'grey25', linewidth = 0.12) + fill_scale +
    labs(x = NULL, y = NULL, title = title, caption = paste0(caption, '\nGrey: ', missing_label, '.')) +
    theme_bw(base_size = 9) + theme(plot.caption = element_text(hjust = 0, size = 7))
}
save_map = function(figure, name)
  for (type in c('pdf', 'png')) ggsave(path_figure(paths, 'diagnostics', paste0(name, '.', type)), figure, width = 14, height = 8.5, dpi = 150)

share_scale = scale_fill_viridis_c(name = 'share', limits = c(0, 1), option = 'mako', direction = -1, na.value = 'grey75')
save_map(snow_map(mod10cm, 'Snow cover, MOD10CM, mean 2000-2009', recipe[['mod10cm']], share_scale, 'no valid value'),
         'snow_cover_mod10cm')
save_map(snow_map(retrieval, 'Share of albedo retrievals flagged snowy (MCD43A2), 2000-2009', recipe[['retrieval']], share_scale, 'no retrieval'),
         'snow_share_retrievals')
difference = transform(mod10cm, value = value - retrieval$value)
save_map(snow_map(difference, 'Snow cover (MOD10CM) minus share of albedo retrievals flagged snowy (MCD43A2), 2000-2009', recipe[['diff']],
                  scale_fill_distiller(name = 'difference', palette = 'RdBu', limits = c(-1, 1), na.value = 'grey75'), 'no common value'),
         'snow_mod10cm_minus_retrievals')

# --- checks for the log ---------------------------------------------------------------------
summary_table = function(d, name) d %>% group_by(month) %>%
  summarise('{name}_cells' := sum(!is.na(value)), '{name}_median' := round(median(value, na.rm = TRUE), 3), .groups = 'drop')
checks = Reduce(function(a, b) left_join(a, b, by = 'month'),
                list(summary_table(mod10cm, 'mod10cm'), summary_table(retrieval, 'retrieval'), summary_table(difference, 'diff')))
print(as.data.frame(checks[match(MONTHS, checks$month), ]), row.names = FALSE)
cat(sprintf('July, south of 50 N: MOD10CM median %.3f, max %.3f | January, north of 60 N: MOD10CM median %.3f, retrieval median %.3f\n',
            median(mod10cm$value[mod10cm$month == 'jul' & mod10cm$y < 50], na.rm = TRUE),
            max(mod10cm$value[mod10cm$month == 'jul' & mod10cm$y < 50], na.rm = TRUE),
            median(mod10cm$value[mod10cm$month == 'jan' & mod10cm$y > 60], na.rm = TRUE),
            median(retrieval$value[retrieval$month == 'jan' & retrieval$y > 60], na.rm = TRUE)))

run_finish(run)
